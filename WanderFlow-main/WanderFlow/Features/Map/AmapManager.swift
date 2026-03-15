import Foundation
import Combine
import CoreLocation
import AMapFoundationKit
import AMapLocationKit
import AMapSearchKit
import AMapNaviKit
import AMapNaviKit.MAMapKit

class AmapManager: NSObject, ObservableObject {
    static let shared = AmapManager()
    
    // SDK Managers
    private lazy var locationManager = AMapLocationManager()
    private lazy var searchAPI: AMapSearchAPI? = AMapSearchAPI()
    private lazy var naviManager = AMapNaviDriveManager.sharedInstance()
    private lazy var walkManager = AMapNaviWalkManager.sharedInstance()
    private lazy var rideManager = AMapNaviRideManager.sharedInstance()
    
    // Published properties for UI updates
    @Published var currentLocation: CLLocation?
    @Published var locationError: Error?
    @Published var searchResults: [AMapGeocode] = []
    @Published var poiSearchResults: [AMapPOI] = []
    @Published var naviRoute: AMapNaviRoute?
    @Published var naviError: Error?
    
    // Continuations for async tasks
    private var geocodeContinuation: CheckedContinuation<[AMapGeocode], Error>?
    private var poiContinuation: CheckedContinuation<[AMapPOI], Error>?
    private var routeContinuation: CheckedContinuation<AMapNaviRoute, Error>?
    private var hasApiKey = false
    private let preferredCityKey = "wf.preferred.city"
    private let bundledFallbackApiKey = "0776cd5c1cb8cb2be7574382d39068f4"
    
    override private init() {
        super.init()
        configurePrivacy()
        setupSDK()
        setupLocationManager()
        setupSearchAPI()
        setupNaviManager()
    }

    var preferredCity: String? {
        get {
            let value = UserDefaults.standard.string(forKey: preferredCityKey)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return (value?.isEmpty ?? true) ? nil : value
        }
        set {
            let trimmed = newValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if trimmed.isEmpty {
                UserDefaults.standard.removeObject(forKey: preferredCityKey)
            } else {
                UserDefaults.standard.set(trimmed, forKey: preferredCityKey)
            }
        }
    }
    
    func setPreferredCity(_ city: String?) {
        preferredCity = TripPreferenceContext.canonicalChaoshanCity(from: city)
    }
    
    func scopedName(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let city = preferredCity, !city.isEmpty else { return trimmed }
        if trimmed.contains(city) { return trimmed }
        return "\(city) \(trimmed)"
    }
    
    private func configurePrivacy() {
        AMapLocationManager.updatePrivacyShow(.didShow, privacyInfo: .didContain)
        AMapLocationManager.updatePrivacyAgree(.didAgree)
        AMapSearchAPI.updatePrivacyShow(.didShow, privacyInfo: .didContain)
        AMapSearchAPI.updatePrivacyAgree(.didAgree)
        MAMapView.updatePrivacyShow(.didShow, privacyInfo: .didContain)
        MAMapView.updatePrivacyAgree(.didAgree)
        let naviConfig = AMapNaviManagerConfig.shared()
        naviConfig.updatePrivacyShow(.didShow, privacyInfo: .didContain)
        naviConfig.updatePrivacyAgree(.didAgree)
        print("AMap Privacy updated: location/search/map/navi = didShow+didContain+didAgree")
    }
    
    private func setupSDK() {
        let envKey = ProcessInfo.processInfo.environment["AMAP_API_KEY"] ?? ""
        let plistKey = Bundle.main.object(forInfoDictionaryKey: "AMAP_API_KEY") as? String ?? ""
        let key: String
        let source: String
        if !envKey.isEmpty {
            key = envKey
            source = "ENV"
        } else if !plistKey.isEmpty {
            key = plistKey
            source = "PLIST"
        } else {
            key = bundledFallbackApiKey
            source = "FALLBACK"
        }
        if key.isEmpty {
            hasApiKey = false
            AMapServices.shared().enableHTTPS = true
            publishSDKError("未配置高德 API Key，地图服务不可用")
            print("AMap API Key Source: NONE, Length: 0")
            return
        }

        AMapServices.shared().apiKey = key
        hasApiKey = true
        AMapServices.shared().enableHTTPS = true
        print("AMap API Key Source: \(source), Length: \(key.count)")
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.locationTimeout = 5
        locationManager.reGeocodeTimeout = 5
    }
    
    private func setupSearchAPI() {
        if searchAPI == nil {
            searchAPI = AMapSearchAPI()
        }
        searchAPI?.delegate = self
        if searchAPI == nil {
            publishSDKError("高德搜索服务初始化失败")
        }
    }
    
    private func setupNaviManager() {
        naviManager.delegate = self
        walkManager.delegate = self
        rideManager.delegate = self
    }
    
    // MARK: - Public Methods
    
    func requestLocation() {
        locationManager.requestLocation(withReGeocode: true) { [weak self] (location, regeocode, error) in
            DispatchQueue.main.async {
                if let error = error {
                    if self?.isTimeoutError(error) == true {
                        return
                    }
                    self?.locationError = error
                    return
                }
                self?.locationError = nil
                self?.currentLocation = location
            }
        }
    }
    
    func searchGeocode(address: String, city: String? = nil) async throws -> [AMapGeocode] {
        if !hasApiKey {
            throw NSError(domain: "AmapManager", code: -3, userInfo: [NSLocalizedDescriptionKey: "未配置高德 API Key"])
        }
        return try await withCheckedThrowingContinuation { continuation in
            // Cancel previous if any (simple implementation)
            if self.geocodeContinuation != nil {
                self.geocodeContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Cancelled"]))
            }
            self.geocodeContinuation = continuation
            
            let request = AMapGeocodeSearchRequest()
            request.address = address
            request.city = city
            self.searchAPI?.aMapGeocodeSearch(request)
        }
    }
    
    func searchPOIKeywords(keyword: String, city: String? = nil, cityLimit: Bool = false) async throws -> [AMapPOI] {
        if !hasApiKey {
            throw NSError(domain: "AmapManager", code: -3, userInfo: [NSLocalizedDescriptionKey: "未配置高德 API Key"])
        }
        return try await withCheckedThrowingContinuation { continuation in
            if self.poiContinuation != nil {
                self.poiContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Cancelled"]))
            }
            self.poiContinuation = continuation
            
            let request = AMapPOIKeywordsSearchRequest()
            request.keywords = keyword
            request.city = city
            request.cityLimit = cityLimit
            request.offset = 20
            request.page = 1
            request.showFieldsType = .none
            self.searchAPI?.aMapPOIKeywordsSearch(request)
        }
    }
    
    func calculateDriveRoute(start: CLLocationCoordinate2D, end: CLLocationCoordinate2D, waypoints: [CLLocationCoordinate2D] = []) async throws -> AMapNaviRoute {
        return try await withCheckedThrowingContinuation { continuation in
            if self.routeContinuation != nil {
                self.routeContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Cancelled"]))
            }
            self.routeContinuation = continuation
            
            let startPoint = AMapNaviPoint.location(withLatitude: CGFloat(start.latitude), longitude: CGFloat(start.longitude))
            let endPoint = AMapNaviPoint.location(withLatitude: CGFloat(end.latitude), longitude: CGFloat(end.longitude))
            let wayPoints = waypoints.compactMap { AMapNaviPoint.location(withLatitude: CGFloat($0.latitude), longitude: CGFloat($0.longitude)) }
            
            self.naviManager.calculateDriveRoute(withStart: [startPoint!], end: [endPoint!], wayPoints: wayPoints, drivingStrategy: .drivingStrategySingleDefault)
        }
    }

    func calculateWalkRoute(start: CLLocationCoordinate2D, end: CLLocationCoordinate2D) async throws -> AMapNaviRoute {
        return try await withCheckedThrowingContinuation { continuation in
            if self.routeContinuation != nil {
                self.routeContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Cancelled"]))
            }
            self.routeContinuation = continuation
            
            let startPoint = AMapNaviPoint.location(withLatitude: CGFloat(start.latitude), longitude: CGFloat(start.longitude))
            let endPoint = AMapNaviPoint.location(withLatitude: CGFloat(end.latitude), longitude: CGFloat(end.longitude))
            
            self.walkManager.calculateWalkRoute(withStart: [startPoint!], end: [endPoint!])
        }
    }
    
    func calculateRideRoute(start: CLLocationCoordinate2D, end: CLLocationCoordinate2D) async throws -> AMapNaviRoute {
        return try await withCheckedThrowingContinuation { continuation in
            if self.routeContinuation != nil {
                self.routeContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Cancelled"]))
            }
            self.routeContinuation = continuation
            
            let startPoint = AMapNaviPoint.location(withLatitude: CGFloat(start.latitude), longitude: CGFloat(start.longitude))
            let endPoint = AMapNaviPoint.location(withLatitude: CGFloat(end.latitude), longitude: CGFloat(end.longitude))
            
            self.rideManager.calculateRideRoute(withStart: startPoint!, end: endPoint!)
        }
    }
}

// MARK: - AMapLocationManagerDelegate
extension AmapManager: AMapLocationManagerDelegate {
    func amapLocationManager(_ manager: AMapLocationManager!, didFailWithError error: Error!) {
        DispatchQueue.main.async {
            if self.isTimeoutError(error) {
                return
            }
            self.locationError = error
        }
    }
    
    func amapLocationManager(_ manager: AMapLocationManager!, didUpdate location: CLLocation!, reGeocode: AMapLocationReGeocode!) {
        // Real-time updates
    }
}

private extension AmapManager {
    func publishSDKError(_ message: String) {
        let error = NSError(domain: "AmapManager", code: -100, userInfo: [NSLocalizedDescriptionKey: message])
        DispatchQueue.main.async {
            self.locationError = error
        }
    }

    func isTimeoutError(_ error: Error) -> Bool {
        let message = error.localizedDescription.lowercased()
        return message.contains("timeout") || message.contains("超时")
    }
}

// MARK: - AMapSearchDelegate
extension AmapManager: AMapSearchDelegate {
    func onPOISearchDone(_ request: AMapPOISearchBaseRequest!, response: AMapPOISearchResponse!) {
        let pois = response.pois ?? []
        poiContinuation?.resume(returning: pois)
        poiContinuation = nil
        DispatchQueue.main.async {
            self.poiSearchResults = pois
        }
    }
    
    func onGeocodeSearchDone(_ request: AMapGeocodeSearchRequest!, response: AMapGeocodeSearchResponse!) {
        if let geocodes = response.geocodes {
            geocodeContinuation?.resume(returning: geocodes)
            geocodeContinuation = nil
            DispatchQueue.main.async {
                self.searchResults = geocodes
            }
        } else {
            geocodeContinuation?.resume(returning: [])
            geocodeContinuation = nil
        }
    }
    
    func aMapSearchRequest(_ request: Any!, didFailWithError error: Error!) {
        if request is AMapGeocodeSearchRequest {
            geocodeContinuation?.resume(throwing: error)
            geocodeContinuation = nil
            return
        }
        if request is AMapPOISearchBaseRequest {
            poiContinuation?.resume(throwing: error)
            poiContinuation = nil
            return
        }
    }
}

// MARK: - AMapNaviDriveManagerDelegate
extension AmapManager: AMapNaviDriveManagerDelegate {
    func driveManager(_ driveManager: AMapNaviDriveManager, onCalculateRouteSuccessWith type: AMapNaviRoutePlanType) {
        // naviRoute is available in driveManager.naviRoute
        if let route = driveManager.naviRoute {
            routeContinuation?.resume(returning: route)
            routeContinuation = nil
            DispatchQueue.main.async {
                self.naviRoute = route
            }
        } else {
            routeContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "No route found"]))
            routeContinuation = nil
        }
    }
    
    func driveManager(_ driveManager: AMapNaviDriveManager, onCalculateRouteFailure error: Error) {
        routeContinuation?.resume(throwing: error)
        routeContinuation = nil
        DispatchQueue.main.async {
            self.naviError = error
        }
    }
}

// MARK: - AMapNaviWalkManagerDelegate
extension AmapManager: AMapNaviWalkManagerDelegate {
    func walkManager(_ walkManager: AMapNaviWalkManager, onCalculateRouteSuccessWith type: AMapNaviRoutePlanType) {
        if let route = walkManager.naviRoute {
            routeContinuation?.resume(returning: route)
            routeContinuation = nil
            DispatchQueue.main.async {
                self.naviRoute = route
            }
        } else {
            routeContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "No walk route found"]))
            routeContinuation = nil
        }
    }
    
    func walkManager(_ walkManager: AMapNaviWalkManager, onCalculateRouteFailure error: Error) {
        routeContinuation?.resume(throwing: error)
        routeContinuation = nil
        DispatchQueue.main.async {
            self.naviError = error
        }
    }
}

// MARK: - AMapNaviRideManagerDelegate
extension AmapManager: AMapNaviRideManagerDelegate {
    func rideManager(_ rideManager: AMapNaviRideManager, onCalculateRouteSuccessWith type: AMapNaviRoutePlanType) {
        if let route = rideManager.naviRoute {
            routeContinuation?.resume(returning: route)
            routeContinuation = nil
            DispatchQueue.main.async {
                self.naviRoute = route
            }
        } else {
            routeContinuation?.resume(throwing: NSError(domain: "AmapManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "No ride route found"]))
            routeContinuation = nil
        }
    }
    
    func rideManager(_ rideManager: AMapNaviRideManager, onCalculateRouteFailure error: Error) {
        routeContinuation?.resume(throwing: error)
        routeContinuation = nil
        DispatchQueue.main.async {
            self.naviError = error
        }
    }
}
