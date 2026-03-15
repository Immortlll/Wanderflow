import Foundation
import CoreLocation
import Combine
import AMapSearchKit

struct CoordinateTransform {
    static func wgs84ToGcj02(_ coord: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        if outOfChina(coord) {
            return coord
        }
        let d = delta(coord)
        return CLLocationCoordinate2D(latitude: coord.latitude + d.latitude, longitude: coord.longitude + d.longitude)
    }
    
    static func gcj02ToWgs84(_ coord: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        if outOfChina(coord) {
            return coord
        }
        let d = delta(coord)
        let lat = coord.latitude * 2 - d.latitude
        let lon = coord.longitude * 2 - d.longitude
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
    
    static func gcj02ToBd09(_ coord: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        let x = coord.longitude
        let y = coord.latitude
        let z = sqrt(x * x + y * y) + 0.00002 * sin(y * Double.pi)
        let theta = atan2(y, x) + 0.000003 * cos(x * Double.pi)
        let bdLon = z * cos(theta) + 0.0065
        let bdLat = z * sin(theta) + 0.006
        return CLLocationCoordinate2D(latitude: bdLat, longitude: bdLon)
    }
    
    static func bd09ToGcj02(_ coord: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        let x = coord.longitude - 0.0065
        let y = coord.latitude - 0.006
        let z = sqrt(x * x + y * y) - 0.00002 * sin(y * Double.pi)
        let theta = atan2(y, x) - 0.000003 * cos(x * Double.pi)
        let ggLon = z * cos(theta)
        let ggLat = z * sin(theta)
        return CLLocationCoordinate2D(latitude: ggLat, longitude: ggLon)
    }
    
    static func wgs84ToBd09(_ coord: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        gcj02ToBd09(wgs84ToGcj02(coord))
    }
    
    static func bd09ToWgs84(_ coord: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        gcj02ToWgs84(bd09ToGcj02(coord))
    }
    
    private static func delta(_ coord: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        let a = 6378245.0
        let ee = 0.00669342162296594323
        let dLat = transformLat(coord.longitude - 105.0, coord.latitude - 35.0)
        let dLon = transformLon(coord.longitude - 105.0, coord.latitude - 35.0)
        let radLat = coord.latitude / 180.0 * Double.pi
        var magic = sin(radLat)
        magic = 1 - ee * magic * magic
        let sqrtMagic = sqrt(magic)
        let mgLat = coord.latitude + (dLat * 180.0) / ((a * (1 - ee)) / (magic * sqrtMagic) * Double.pi)
        let mgLon = coord.longitude + (dLon * 180.0) / (a / sqrtMagic * cos(radLat) * Double.pi)
        return CLLocationCoordinate2D(latitude: mgLat, longitude: mgLon)
    }
    
    private static func transformLat(_ x: Double, _ y: Double) -> Double {
        var ret = -100.0 + 2.0 * x + 3.0 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * sqrt(abs(x))
        ret += (20.0 * sin(6.0 * x * Double.pi) + 20.0 * sin(2.0 * x * Double.pi)) * 2.0 / 3.0
        ret += (20.0 * sin(y * Double.pi) + 40.0 * sin(y / 3.0 * Double.pi)) * 2.0 / 3.0
        ret += (160.0 * sin(y / 12.0 * Double.pi) + 320 * sin(y * Double.pi / 30.0)) * 2.0 / 3.0
        return ret
    }
    
    private static func transformLon(_ x: Double, _ y: Double) -> Double {
        var ret = 300.0 + x + 2.0 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * sqrt(abs(x))
        ret += (20.0 * sin(6.0 * x * Double.pi) + 20.0 * sin(2.0 * x * Double.pi)) * 2.0 / 3.0
        ret += (20.0 * sin(x * Double.pi) + 40.0 * sin(x / 3.0 * Double.pi)) * 2.0 / 3.0
        ret += (150.0 * sin(x / 12.0 * Double.pi) + 300.0 * sin(x / 30.0 * Double.pi)) * 2.0 / 3.0
        return ret
    }
    
    private static func outOfChina(_ coord: CLLocationCoordinate2D) -> Bool {
        coord.longitude < 72.004 || coord.longitude > 137.8347 || coord.latitude < 0.8293 || coord.latitude > 55.8271
    }
}

struct Itinerary: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    let title: String
    let days: [DayPlan]
    
    enum CodingKeys: String, CodingKey {
        case title, days
    }
}

struct DayPlan: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    let day: Int
    let activities: [Activity]
    
    enum CodingKeys: String, CodingKey {
        case day, activities
    }
}

struct Activity: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    let time: String
    let poiName: String
    let description: String
    let type: String // e.g., "Food", "Sightseeing", "Transport"
    let latitude: Double?
    let longitude: Double?
    let eta: String?
    let stayDurationMinutes: Int?
    let coordinateSystem: CoordinateSystem?
    
    enum CodingKeys: String, CodingKey {
        case time, poiName, description, type, latitude, longitude, eta, stayDurationMinutes, coordinateSystem
    }

    init(id: UUID = UUID(), time: String, poiName: String, description: String, type: String, latitude: Double? = nil, longitude: Double? = nil, eta: String? = nil, stayDurationMinutes: Int? = nil, coordinateSystem: CoordinateSystem? = nil) {
        self.id = id
        self.time = time
        self.poiName = poiName
        self.description = description
        self.type = type
        self.latitude = latitude
        self.longitude = longitude
        self.eta = eta
        self.stayDurationMinutes = stayDurationMinutes
        self.coordinateSystem = coordinateSystem
    }
}

enum CoordinateSystem: String, Codable, Equatable {
    case wgs84
    case gcj02
    case bd09
}

enum TravelMode: String, Codable {
    case driving
    case taxi
    case transit
    case walking
}

enum WaypointKind: String, Codable {
    case start
    case stop
    case end
}

struct Waypoint: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    let name: String
    let latitude: Double
    let longitude: Double
    let eta: String
    let stayDurationMinutes: Int
    let kind: WaypointKind
    let coordinateSystem: CoordinateSystem
    let isAutoCoordinateSystem: Bool
    
    var coordinate: CLLocationCoordinate2D {
        mapCoordinate
    }
    
    var rawCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var mapCoordinate: CLLocationCoordinate2D {
        switch coordinateSystem {
        case .wgs84:
            return CoordinateTransform.wgs84ToGcj02(rawCoordinate)
        case .gcj02:
            return rawCoordinate
        case .bd09:
            return CoordinateTransform.bd09ToGcj02(rawCoordinate)
        }
    }
    
    var amapCoordinate: CLLocationCoordinate2D {
        mapCoordinate
    }
    
    func withCoordinateSystem(_ system: CoordinateSystem, auto: Bool) -> Waypoint {
        Waypoint(
            id: id,
            name: name,
            latitude: latitude,
            longitude: longitude,
            eta: eta,
            stayDurationMinutes: stayDurationMinutes,
            kind: kind,
            coordinateSystem: system,
            isAutoCoordinateSystem: auto
        )
    }
    
    var stableKey: String {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return "\(normalizedName)|\(String(format: "%.6f", latitude))|\(String(format: "%.6f", longitude))"
    }
}

enum UserRouteEditAction: String, Codable {
    case add
    case remove
    case update
    case move
}

struct UserRouteEdit: Codable, Equatable, Identifiable {
    var id: UUID = UUID()
    let timestamp: Date
    let action: UserRouteEditAction
    let waypoint: Waypoint?
    let targetStableKey: String?
    let targetIndex: Int?
}

struct RoutePlanSnapshot: Codable, Equatable {
    let createdAt: Date
    let waypoints: [Waypoint]
    let transportMode: TransportMode
}

struct WaypointAdjustmentRecord: Codable, Equatable, Identifiable {
    var id: UUID = UUID()
    let timestamp: Date
    let latitude: Double
    let longitude: Double
}

struct WaypointAdjustment: Codable, Equatable {
    var offsetLatitude: Double
    var offsetLongitude: Double
    var isLocked: Bool
    var history: [WaypointAdjustmentRecord]
    var resolvedCoordinateSystem: CoordinateSystem?
}

struct DeviationWarning: Identifiable, Equatable {
    let id: UUID = UUID()
    let name: String
    let meters: Double
}

struct MapJumpTarget: Identifiable, Equatable {
    let id: UUID = UUID()
    let name: String
    let latitude: Double
    let longitude: Double
    let source: String
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct RouteCoordinate: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct OptimizedRoute: Codable, Equatable {
    let polyline: [RouteCoordinate]
    let totalDistanceMeters: Int
    let totalDurationSeconds: Int
    let congestionIndex: Double
    let trafficLightCount: Int
    
    // Detailed segments for turn-by-turn or list view
    var segments: [RouteSegment] = []
}

struct RouteSegment: Codable, Equatable, Identifiable {
    var id: String { instruction + "\(distanceMeters)" }
    let instruction: String
    let distanceMeters: Int
    let durationSeconds: Int
    let action: String? // e.g., "Turn Left", "Go Straight"
}

enum TransportMode: String, Codable, CaseIterable {
    case driving
    case walking
    case cycling
}

struct ChaoshanGeoScope {
    static let cities = ["汕头", "潮州", "揭阳"]
    private static let latitudeRange = 22.6...24.4
    private static let longitudeRange = 115.7...117.4

    static func canonicalCity(from raw: String?) -> String? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else { return nil }
        for city in cities where trimmed.contains(city) {
            return city
        }
        return nil
    }

    static func contains(_ coordinate: CLLocationCoordinate2D) -> Bool {
        latitudeRange.contains(coordinate.latitude) && longitudeRange.contains(coordinate.longitude)
    }
}

protocol RouteOptimizing {
    func optimizeRoute(waypoints: [Waypoint], mode: TransportMode) -> AnyPublisher<OptimizedRoute, Error>
}

extension Itinerary {
    func toWaypoints() -> [Waypoint] {
        let orderedActivities = days
            .sorted { $0.day < $1.day }
            .flatMap { $0.activities }
        guard !orderedActivities.isEmpty else { return [] }
        
        return orderedActivities.enumerated().compactMap { index, activity in
            guard let latitudeValue = activity.latitude, let longitudeValue = activity.longitude else {
                return nil
            }
            let normalized = normalizeCoordinate(latitude: latitudeValue, longitude: longitudeValue)
            let kind: WaypointKind
            if index == 0 {
                kind = .start
            } else if index == orderedActivities.count - 1 {
                kind = .end
            } else {
                kind = .stop
            }
            let coordinateSystem = activity.coordinateSystem ?? .wgs84
            let isAuto = activity.coordinateSystem == nil
            return Waypoint(
                name: activity.poiName,
                latitude: normalized.latitude,
                longitude: normalized.longitude,
                eta: activity.eta ?? activity.time,
                stayDurationMinutes: activity.stayDurationMinutes ?? 60,
                kind: kind,
                coordinateSystem: coordinateSystem,
                isAutoCoordinateSystem: isAuto
            )
        }
    }
    
    private func normalizeCoordinate(latitude: Double, longitude: Double) -> CLLocationCoordinate2D {
        if abs(latitude) > 90, abs(longitude) <= 90 {
            return CLLocationCoordinate2D(latitude: longitude.rounded(toPlaces: 6), longitude: latitude.rounded(toPlaces: 6))
        }
        return CLLocationCoordinate2D(latitude: latitude.rounded(toPlaces: 6), longitude: longitude.rounded(toPlaces: 6))
    }
}

final class RoutePlanStore: ObservableObject {
    @Published var waypoints: [Waypoint] = []
    @Published var optimizedRoute: OptimizedRoute?
    @Published var highlightWaypoints: [Waypoint] = []
    @Published var mapJumpTarget: MapJumpTarget?
    @Published var mapFocusToken: Int = 0
    @Published var mapTabJumpToken: Int = 0
    @Published var transportMode: TransportMode = .driving {
        didSet {
            optimizeRouteIfPossible()
        }
    }
    @Published var isOptimizing: Bool = false
    @Published var lastOptimizationError: String?
    @Published var deviationWarning: DeviationWarning?
    @Published private(set) var completedKeys: Set<String> = []
    @Published private(set) var travelMode: TravelMode = .driving
    @Published private(set) var careMode: String = "默认"
    @Published private(set) var adjustments: [String: WaypointAdjustment] = [:]
    
    private var cancellables = Set<AnyCancellable>()
    private let routeOptimizer: RouteOptimizing
    private let adjustmentsKey = "route_waypoint_adjustments_v1"
    private let completedKey = "route_completed_v1"
    private var coordinateCache: [String: CoordinateCacheEntry] = [:]
    private var routeOptimizationCancellable: AnyCancellable?
    private var geocodeTask: Task<Void, Never>?
    private var geocodeCache: [String: GeocodeResolution] = [:]
    private let fallbackCenter = CLLocationCoordinate2D(latitude: 23.657, longitude: 116.621)
    private let geocodeCacheKey = "route_geocode_cache_v1"
    private var geocodeDiskCache: [String: GeocodeCacheEntry] = [:]
    private var planSnapshot: RoutePlanSnapshot?
    private var userEdits: [UserRouteEdit] = []
    
    private struct ResolvedWaypointInput {
        let activity: Activity
        let coordinate: CLLocationCoordinate2D
        let coordinateSystem: CoordinateSystem
        let isAutoCoordinateSystem: Bool
    }
    
    private struct GeocodeResolution {
        let coordinate: CLLocationCoordinate2D
        let usedGlobalFallback: Bool
    }
    
    init(routeOptimizer: RouteOptimizing = AIService.shared) {
        self.routeOptimizer = routeOptimizer
        loadAdjustments()
        loadCompleted()
        loadGeocodeCache()
    }
    
    func updateFromItinerary(_ itinerary: Itinerary) {
        geocodeTask?.cancel()
        optimizedRoute = nil
        lastOptimizationError = nil
        waypoints = []
        coordinateCache.removeAll()
        geocodeCache.removeAll()
        planSnapshot = nil
        userEdits = []
        geocodeTask = Task { [weak self] in
            await self?.resolveWaypoints(from: itinerary)
        }
    }
    
    func optimizeRouteIfPossible() {
        guard waypoints.count >= 2 else {
            optimizedRoute = nil
            isOptimizing = false
            return
        }
        let direct = directRoute(for: waypoints)
        optimizedRoute = direct
        resolveCoordinateSystemIfNeeded(using: direct)
        lastOptimizationError = nil
        isOptimizing = true
        routeOptimizationCancellable?.cancel()
        routeOptimizationCancellable = routeOptimizer.optimizeRoute(waypoints: waypoints, mode: transportMode)
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isOptimizing = false
                if case .failure(let error) = completion {
                    self?.lastOptimizationError = error.localizedDescription
                }
            }, receiveValue: { [weak self] optimized in
                self?.optimizedRoute = optimized
                self?.resolveCoordinateSystemIfNeeded(using: optimized)
            })
    }

    private func directRoute(for waypoints: [Waypoint]) -> OptimizedRoute {
        let coords = waypoints.map { displayCoordinate(for: $0) }
        let routeCoords = coords.map { RouteCoordinate(latitude: $0.latitude, longitude: $0.longitude) }
        let distance: CLLocationDistance
        if let start = coords.first, let end = coords.last {
            distance = CLLocation(latitude: start.latitude, longitude: start.longitude)
                .distance(from: CLLocation(latitude: end.latitude, longitude: end.longitude))
        } else {
            distance = 0
        }
        return OptimizedRoute(
            polyline: routeCoords,
            totalDistanceMeters: Int(distance),
            totalDurationSeconds: 0,
            congestionIndex: 0,
            trafficLightCount: 0
        )
    }

    private func resolveWaypoints(from itinerary: Itinerary) async {
        let orderedActivities = itinerary.days
            .sorted { $0.day < $1.day }
            .flatMap { $0.activities }
        print("Resolve waypoints start: activities=\(orderedActivities.count)")
        guard !orderedActivities.isEmpty else {
            await MainActor.run {
                self.waypoints = []
                self.optimizedRoute = nil
            }
            return
        }
        var resolved: [ResolvedWaypointInput] = []
        var failedCount = 0
        var globalFallbackCount = 0
        var usedFallback = false
        for (index, activity) in orderedActivities.enumerated() {
            if Task.isCancelled { return }
            if let latitude = activity.latitude, let longitude = activity.longitude {
                let normalized = normalizeCoordinate(latitude: latitude, longitude: longitude)
                let mapReady: CLLocationCoordinate2D
                let sourceSystem = activity.coordinateSystem ?? .wgs84
                switch sourceSystem {
                case .wgs84:
                    mapReady = CoordinateTransform.wgs84ToGcj02(normalized)
                case .gcj02:
                    mapReady = normalized
                case .bd09:
                    mapReady = CoordinateTransform.bd09ToGcj02(normalized)
                }
                if ChaoshanGeoScope.contains(mapReady) {
                    let system = activity.coordinateSystem ?? .wgs84
                    let isAuto = activity.coordinateSystem == nil
                    resolved.append(
                        ResolvedWaypointInput(
                            activity: activity,
                            coordinate: normalized,
                            coordinateSystem: system,
                            isAutoCoordinateSystem: isAuto
                        )
                    )
                    continue
                }
                print("Activity coordinate out of Chaoshan, fallback geocode: \(activity.poiName)")
            }
            
            let cityHints = preferredCityHints(for: activity, itineraryTitle: itinerary.title)
            if let geocode = await geocodeCoordinate(for: activity.poiName, cityHints: cityHints) {
                if geocode.usedGlobalFallback {
                    globalFallbackCount += 1
                }
                let coordinate = geocode.coordinate
                print("Geocode success: \(activity.poiName) -> \(coordinate.latitude),\(coordinate.longitude), globalFallback=\(geocode.usedGlobalFallback)")
                resolved.append(
                    ResolvedWaypointInput(
                        activity: activity,
                        coordinate: coordinate,
                        coordinateSystem: .gcj02,
                        isAutoCoordinateSystem: false
                    )
                )
                continue
            }
            
            print("Geocode failed: \(activity.poiName)")
            failedCount += 1
            usedFallback = true
            resolved.append(
                ResolvedWaypointInput(
                    activity: activity,
                    coordinate: fallbackCoordinate(for: index),
                    coordinateSystem: .gcj02,
                    isAutoCoordinateSystem: false
                )
            )
        }
        let builtWaypoints = buildWaypoints(from: resolved)
        await MainActor.run {
            self.waypoints = self.applyPreferenceOrdering(to: builtWaypoints)
            self.planSnapshot = RoutePlanSnapshot(createdAt: Date(), waypoints: self.waypoints, transportMode: self.transportMode)
            self.userEdits = []
            self.coordinateCache.removeAll()
            print("Resolve waypoints done: success=\(builtWaypoints.count), failed=\(failedCount)")
            self.pruneCompletedForCurrentWaypoints()
            self.optimizeRouteIfPossible()
            if failedCount > 0, globalFallbackCount > 0 {
                self.lastOptimizationError = "部分地点无法定位，已用默认位置展示；另有\(globalFallbackCount)个地点使用全局兜底，可能不在目标城市"
            } else if failedCount > 0 {
                self.lastOptimizationError = usedFallback ? "部分地点无法定位，已用默认位置展示" : "部分地点无法定位"
            } else if globalFallbackCount > 0 {
                self.lastOptimizationError = "已为\(globalFallbackCount)个地点启用全局兜底，可能不在目标城市"
            } else {
                self.lastOptimizationError = nil
            }
        }
    }

    private func buildWaypoints(from resolved: [ResolvedWaypointInput]) -> [Waypoint] {
        guard !resolved.isEmpty else { return [] }
        return resolved.enumerated().map { index, item in
            let kind: WaypointKind
            if index == 0 {
                kind = .start
            } else if index == resolved.count - 1 {
                kind = .end
            } else {
                kind = .stop
            }
            let activity = item.activity
            let coordinate = item.coordinate
            return Waypoint(
                name: activity.poiName,
                latitude: coordinate.latitude.rounded(toPlaces: 6),
                longitude: coordinate.longitude.rounded(toPlaces: 6),
                eta: activity.eta ?? activity.time,
                stayDurationMinutes: activity.stayDurationMinutes ?? 60,
                kind: kind,
                coordinateSystem: item.coordinateSystem,
                isAutoCoordinateSystem: item.isAutoCoordinateSystem
            )
        }
    }
    
    private func fallbackCoordinate(for index: Int) -> CLLocationCoordinate2D {
        let offset = Double(index) * 0.004
        return CLLocationCoordinate2D(latitude: fallbackCenter.latitude + offset, longitude: fallbackCenter.longitude + offset * 0.6)
    }

    private func geocodeCoordinate(for name: String, cityHints: [String]) async -> GeocodeResolution? {
        let scopedCities = uniqueOrdered(cityHints)
        let key = normalizedGeocodeKey(name, scopeCity: scopedCities.first)
        if let cached = geocodeCache[key] {
            if ChaoshanGeoScope.contains(cached.coordinate) {
                print("Geocode cache hit: \(name), scope=\(scopedCities.first ?? "global"), globalFallback=\(cached.usedGlobalFallback)")
                return cached
            } else {
                geocodeCache.removeValue(forKey: key)
                geocodeDiskCache.removeValue(forKey: key)
                saveGeocodeCache()
                print("Geocode cache out of Chaoshan dropped: \(name)")
            }
        }
        if let cached = geocodeDiskCache[key] {
            let resolution = GeocodeResolution(
                coordinate: CLLocationCoordinate2D(latitude: cached.latitude, longitude: cached.longitude),
                usedGlobalFallback: cached.usedGlobalFallback
            )
            if ChaoshanGeoScope.contains(resolution.coordinate) {
                geocodeCache[key] = resolution
                print("Geocode disk cache hit: \(name), scope=\(scopedCities.first ?? "global"), globalFallback=\(cached.usedGlobalFallback)")
                return resolution
            } else {
                geocodeDiskCache.removeValue(forKey: key)
                saveGeocodeCache()
                print("Geocode disk cache out of Chaoshan dropped: \(name)")
            }
        }
        let candidates = scopedCities.filter { ChaoshanGeoScope.cities.contains($0) }
        let fallbackCities = candidates.isEmpty ? ChaoshanGeoScope.cities : candidates
        let attempts = 2
        for city in fallbackCities {
            if let coordinate = await resolveCoordinateInCity(name: name, city: city, attempts: attempts) {
                let resolution = GeocodeResolution(coordinate: coordinate, usedGlobalFallback: false)
                geocodeCache[key] = resolution
                geocodeDiskCache[key] = GeocodeCacheEntry(
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    updatedAt: Date(),
                    usedGlobalFallback: false
                )
                saveGeocodeCache()
                return resolution
            }
        }
        
        if let coordinate = await resolveCoordinateGlobally(name: name, attempts: attempts) {
            let resolution = GeocodeResolution(coordinate: coordinate, usedGlobalFallback: true)
            geocodeCache[key] = resolution
            geocodeDiskCache[key] = GeocodeCacheEntry(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                updatedAt: Date(),
                usedGlobalFallback: true
            )
            saveGeocodeCache()
            return resolution
        }
        return nil
    }
    
    private func resolveCoordinateInCity(name: String, city: String, attempts: Int) async -> CLLocationCoordinate2D? {
        let scopedQueries = cityScopedQueries(name: name, city: city)
        for attempt in 0..<attempts {
            if Task.isCancelled { return nil }
            for query in scopedQueries {
                do {
                    let pois = try await AmapManager.shared.searchPOIKeywords(keyword: query, city: city, cityLimit: true)
                    if let coordinate = firstPOICoordinate(from: pois) {
                        if ChaoshanGeoScope.contains(coordinate) {
                            return coordinate
                        }
                        print("POI out of Chaoshan ignored: \(query), city=\(city)")
                    }
                } catch {
                    print("POI geocode error: \(query), city=\(city), attempt=\(attempt + 1)")
                }
            }
            for query in scopedQueries {
                do {
                    let geocodes = try await AmapManager.shared.searchGeocode(address: query, city: city)
                    if let coordinate = firstGeocodeCoordinate(from: geocodes) {
                        if ChaoshanGeoScope.contains(coordinate) {
                            return coordinate
                        }
                        print("Geocode out of Chaoshan ignored: \(query), city=\(city)")
                    }
                } catch {
                    print("Geocode error: \(query), city=\(city), attempt=\(attempt + 1)")
                }
            }
            if attempt < attempts - 1 {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
        }
        return nil
    }
    
    private func resolveCoordinateGlobally(name: String, attempts: Int) async -> CLLocationCoordinate2D? {
        for attempt in 0..<attempts {
            if Task.isCancelled { return nil }
            do {
                let pois = try await AmapManager.shared.searchPOIKeywords(keyword: name, city: nil, cityLimit: false)
                if let coordinate = firstPOICoordinate(from: pois) {
                    return coordinate
                }
            } catch {
                print("POI global geocode error: \(name), attempt=\(attempt + 1)")
            }
            do {
                let geocodes = try await AmapManager.shared.searchGeocode(address: name, city: nil)
                if let coordinate = firstGeocodeCoordinate(from: geocodes) {
                    return coordinate
                }
            } catch {
                print("Geocode global error: \(name), attempt=\(attempt + 1)")
            }
            if attempt < attempts - 1 {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
        }
        return nil
    }
    
    private func cityScopedQueries(name: String, city: String) -> [String] {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return [] }
        if trimmedCity.isEmpty || trimmedName.contains(trimmedCity) {
            return [trimmedName]
        }
        return uniqueOrdered([trimmedName, "\(trimmedCity) \(trimmedName)", "\(trimmedCity)\(trimmedName)"])
    }
    
    private func firstPOICoordinate(from pois: [AMapPOI]) -> CLLocationCoordinate2D? {
        guard let location = pois.compactMap(\.location).first else { return nil }
        return CLLocationCoordinate2D(
            latitude: Double(location.latitude).rounded(toPlaces: 6),
            longitude: Double(location.longitude).rounded(toPlaces: 6)
        )
    }
    
    private func firstGeocodeCoordinate(from geocodes: [AMapGeocode]) -> CLLocationCoordinate2D? {
        guard let first = geocodes.first else { return nil }
        return CLLocationCoordinate2D(
            latitude: Double(first.location.latitude).rounded(toPlaces: 6),
            longitude: Double(first.location.longitude).rounded(toPlaces: 6)
        )
    }

    private func normalizedGeocodeKey(_ name: String, scopeCity: String?) -> String {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedCity = scopeCity?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? "__global__"
        return "\(normalizedCity)|\(normalizedName)"
    }
    
    private func preferredCityHints(for activity: Activity, itineraryTitle: String) -> [String] {
        let corpus = "\(activity.poiName) \(activity.description) \(itineraryTitle)"
        var hints: [String] = []
        if let preferred = ChaoshanGeoScope.canonicalCity(from: AmapManager.shared.preferredCity) {
            hints.append(preferred)
        }
        let fromCorpus = ChaoshanGeoScope.cities.filter { corpus.contains($0) }
        let merged = uniqueOrdered(hints + fromCorpus)
        return merged.isEmpty ? ChaoshanGeoScope.cities : merged
    }
    
    private func uniqueOrdered(_ values: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for value in values {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let key = trimmed.lowercased()
            if seen.insert(key).inserted {
                result.append(trimmed)
            }
        }
        return result
    }
    
    private func normalizeCoordinate(latitude: Double, longitude: Double) -> CLLocationCoordinate2D {
        if abs(latitude) > 90, abs(longitude) <= 90 {
            return CLLocationCoordinate2D(
                latitude: longitude.rounded(toPlaces: 6),
                longitude: latitude.rounded(toPlaces: 6)
            )
        }
        return CLLocationCoordinate2D(
            latitude: latitude.rounded(toPlaces: 6),
            longitude: longitude.rounded(toPlaces: 6)
        )
    }
    
    private func resolveCoordinateSystemIfNeeded(using route: OptimizedRoute) {
        guard waypoints.contains(where: { $0.isAutoCoordinateSystem }) else { return }
        let routeCoords = route.polyline.map { $0.coordinate }
        guard !routeCoords.isEmpty else { return }
        let rawDistances = distancesFromWaypoints(waypoints: waypoints, transform: { $0.rawCoordinate }, routeCoords: routeCoords)
        let convertedDistances = distancesFromWaypoints(waypoints: waypoints, transform: { CoordinateTransform.wgs84ToGcj02($0.rawCoordinate) }, routeCoords: routeCoords)
        let rawMedian = median(rawDistances)
        let convertedMedian = median(convertedDistances)
        let resolved: CoordinateSystem = convertedMedian + 20 < rawMedian ? .wgs84 : .gcj02
        let autoKeys = waypoints.filter { $0.isAutoCoordinateSystem }.map { $0.stableKey }
        setResolvedCoordinateSystem(for: autoKeys, system: resolved)
    }
    
    private func distancesFromWaypoints(waypoints: [Waypoint], transform: (Waypoint) -> CLLocationCoordinate2D, routeCoords: [CLLocationCoordinate2D]) -> [CLLocationDistance] {
        let sampledRoute = stride(from: 0, to: routeCoords.count, by: 4).map { routeCoords[$0] }
        return waypoints.map { waypoint in
            let point = transform(waypoint)
            var minDistance = CLLocationDistance.greatestFiniteMagnitude
            for routePoint in sampledRoute {
                let distance = CLLocation(latitude: point.latitude, longitude: point.longitude)
                    .distance(from: CLLocation(latitude: routePoint.latitude, longitude: routePoint.longitude))
                if distance < minDistance {
                    minDistance = distance
                }
            }
            return minDistance
        }
    }
    
    private func median(_ values: [CLLocationDistance]) -> CLLocationDistance {
        let sorted = values.sorted()
        guard !sorted.isEmpty else { return 0 }
        let mid = sorted.count / 2
        if sorted.count % 2 == 0 {
            return (sorted[mid - 1] + sorted[mid]) / 2
        }
        return sorted[mid]
    }
    
    func displayCoordinate(for waypoint: Waypoint) -> CLLocationCoordinate2D {
        let key = waypoint.stableKey
        let system = resolvedCoordinateSystem(for: waypoint)
        let base = mapCoordinate(for: waypoint.rawCoordinate, system: system)
        let adjustment = adjustments[key]
        let offsetLat = adjustment?.offsetLatitude ?? 0
        let offsetLon = adjustment?.offsetLongitude ?? 0
        if let cached = coordinateCache[key],
           cached.baseLatitude == base.latitude,
           cached.baseLongitude == base.longitude,
           cached.offsetLatitude == offsetLat,
           cached.offsetLongitude == offsetLon {
            return cached.adjusted
        }
        let adjusted = CLLocationCoordinate2D(latitude: base.latitude + offsetLat, longitude: base.longitude + offsetLon)
        coordinateCache[key] = CoordinateCacheEntry(
            baseLatitude: base.latitude,
            baseLongitude: base.longitude,
            offsetLatitude: offsetLat,
            offsetLongitude: offsetLon,
            adjusted: adjusted
        )
        updateDeviationWarning(name: waypoint.name, base: base, adjusted: adjusted)
        return CLLocationCoordinate2D(latitude: adjusted.latitude.rounded(toPlaces: 6), longitude: adjusted.longitude.rounded(toPlaces: 6))
    }
    
    func addWaypoint(_ waypoint: Waypoint) {
        appendUserEdit(
            UserRouteEdit(
                timestamp: Date(),
                action: .add,
                waypoint: waypoint,
                targetStableKey: nil,
                targetIndex: waypoints.count
            )
        )
    }

    func addWaypointBeforeEnd(_ waypoint: Waypoint) {
        appendUserEdit(
            UserRouteEdit(
                timestamp: Date(),
                action: .add,
                waypoint: waypoint,
                targetStableKey: nil,
                targetIndex: nil
            )
        )
    }
    
    func removeWaypoint(id: UUID) {
        guard let target = waypoints.first(where: { $0.id == id }) else { return }
        appendUserEdit(
            UserRouteEdit(
                timestamp: Date(),
                action: .remove,
                waypoint: nil,
                targetStableKey: target.stableKey,
                targetIndex: nil
            )
        )
    }
    
    func removeWaypoint(stableKey: String) {
        appendUserEdit(
            UserRouteEdit(
                timestamp: Date(),
                action: .remove,
                waypoint: nil,
                targetStableKey: stableKey,
                targetIndex: nil
            )
        )
    }
    
    func replaceWaypoints(_ newWaypoints: [Waypoint]) {
        waypoints = newWaypoints
        planSnapshot = RoutePlanSnapshot(createdAt: Date(), waypoints: newWaypoints, transportMode: transportMode)
        userEdits = []
        optimizeRouteIfPossible()
    }
    
    func clearWaypoints() {
        waypoints = []
        optimizedRoute = nil
        planSnapshot = nil
        userEdits = []
    }

    func applyItineraryAndJump(_ itinerary: Itinerary) {
        updateFromItinerary(itinerary)
        mapTabJumpToken += 1
    }
    
    func jumpToMapTarget(_ target: MapJumpTarget) {
        mapJumpTarget = target
        highlightWaypoints = [
            Waypoint(
                name: target.name,
                latitude: target.latitude,
                longitude: target.longitude,
                eta: "定位结果",
                stayDurationMinutes: 30,
                kind: .stop,
                coordinateSystem: .gcj02,
                isAutoCoordinateSystem: false
            )
        ]
        mapFocusToken += 1
        mapTabJumpToken += 1
    }

    private func appendUserEdit(_ edit: UserRouteEdit) {
        if planSnapshot == nil {
            planSnapshot = RoutePlanSnapshot(createdAt: Date(), waypoints: waypoints, transportMode: transportMode)
        }
        userEdits.append(edit)
        applyEditsAndRefresh()
    }

    private func applyEditsAndRefresh() {
        guard let snapshot = planSnapshot else { return }
        waypoints = applyEdits(to: snapshot.waypoints, edits: userEdits)
        coordinateCache.removeAll()
        pruneCompletedForCurrentWaypoints()
        optimizeRouteIfPossible()
    }

    private func applyEdits(to base: [Waypoint], edits: [UserRouteEdit]) -> [Waypoint] {
        var result = base
        for edit in edits {
            switch edit.action {
            case .add:
                guard let waypoint = edit.waypoint else { continue }
                insertWaypoint(waypoint, into: &result, targetIndex: edit.targetIndex)
            case .remove:
                guard let key = edit.targetStableKey else { continue }
                result.removeAll { $0.stableKey == key }
            case .update:
                guard let key = edit.targetStableKey, let waypoint = edit.waypoint else { continue }
                if let index = result.firstIndex(where: { $0.stableKey == key }) {
                    result[index] = preservingEdgeKind(existing: result[index], updated: waypoint)
                }
            case .move:
                guard let key = edit.targetStableKey, let targetIndex = edit.targetIndex else { continue }
                guard let index = result.firstIndex(where: { $0.stableKey == key }) else { continue }
                let item = result.remove(at: index)
                if item.kind == .start || item.kind == .end {
                    result.insert(item, at: index)
                    continue
                }
                let bounded = max(0, min(targetIndex, result.count))
                result.insert(item, at: bounded)
            }
        }
        return result
    }

    private func insertWaypoint(_ waypoint: Waypoint, into list: inout [Waypoint], targetIndex: Int?) {
        if let targetIndex {
            let bounded = max(0, min(targetIndex, list.count))
            list.insert(waypoint, at: bounded)
            return
        }
        if let endIndex = list.lastIndex(where: { $0.kind == .end }) {
            list.insert(waypoint, at: endIndex)
        } else {
            list.append(waypoint)
        }
    }

    private func preservingEdgeKind(existing: Waypoint, updated: Waypoint) -> Waypoint {
        if existing.kind == .start || existing.kind == .end {
            return Waypoint(
                id: existing.id,
                name: updated.name,
                latitude: updated.latitude,
                longitude: updated.longitude,
                eta: updated.eta,
                stayDurationMinutes: updated.stayDurationMinutes,
                kind: existing.kind,
                coordinateSystem: updated.coordinateSystem,
                isAutoCoordinateSystem: updated.isAutoCoordinateSystem
            )
        }
        return updated
    }
    
    func applyManualAdjustment(for waypoint: Waypoint, targetCoordinate: CLLocationCoordinate2D) {
        applyAdjustment(for: waypoint, targetCoordinate: targetCoordinate, recordHistory: true)
    }
    
    func applyKnownCoordinate(for waypoint: Waypoint, coordinate: CLLocationCoordinate2D, system: CoordinateSystem) {
        let target = mapCoordinate(for: coordinate, system: system)
        applyAdjustment(for: waypoint, targetCoordinate: target, recordHistory: true)
    }
    
    func applyKnownCoordinate(for waypoint: Waypoint, coordinate: CLLocationCoordinate2D, system: CoordinateSystem, shouldLock: Bool) {
        let target = mapCoordinate(for: coordinate, system: system)
        applyAdjustment(for: waypoint, targetCoordinate: target, recordHistory: true)
        if shouldLock {
            var adjustment = adjustments[waypoint.stableKey] ?? WaypointAdjustment(offsetLatitude: 0, offsetLongitude: 0, isLocked: false, history: [], resolvedCoordinateSystem: nil)
            adjustment.isLocked = true
            adjustments[waypoint.stableKey] = adjustment
            saveAdjustments()
        }
    }
    
    func toggleLock(for waypoint: Waypoint) {
        let key = waypoint.stableKey
        var adjustment = adjustments[key] ?? WaypointAdjustment(offsetLatitude: 0, offsetLongitude: 0, isLocked: false, history: [], resolvedCoordinateSystem: nil)
        adjustment.isLocked.toggle()
        adjustments[key] = adjustment
        saveAdjustments()
    }
    
    func isLocked(waypoint: Waypoint) -> Bool {
        adjustments[waypoint.stableKey]?.isLocked ?? false
    }
    
    func history(for waypoint: Waypoint) -> [WaypointAdjustmentRecord] {
        adjustments[waypoint.stableKey]?.history ?? []
    }
    
    func restoreHistory(for waypoint: Waypoint, recordId: UUID) {
        let key = waypoint.stableKey
        guard let record = adjustments[key]?.history.first(where: { $0.id == recordId }) else { return }
        let target = CLLocationCoordinate2D(latitude: record.latitude, longitude: record.longitude)
        applyAdjustment(for: waypoint, targetCoordinate: target, recordHistory: false)
    }
    
    private func applyAdjustment(for waypoint: Waypoint, targetCoordinate: CLLocationCoordinate2D, recordHistory: Bool) {
        let key = waypoint.stableKey
        let system = resolvedCoordinateSystem(for: waypoint)
        let base = mapCoordinate(for: waypoint.rawCoordinate, system: system)
        let offsetLat = targetCoordinate.latitude - base.latitude
        let offsetLon = targetCoordinate.longitude - base.longitude
        var adjustment = adjustments[key] ?? WaypointAdjustment(offsetLatitude: 0, offsetLongitude: 0, isLocked: false, history: [], resolvedCoordinateSystem: nil)
        adjustment.offsetLatitude = offsetLat
        adjustment.offsetLongitude = offsetLon
        if recordHistory {
            let record = WaypointAdjustmentRecord(timestamp: Date(), latitude: targetCoordinate.latitude, longitude: targetCoordinate.longitude)
            adjustment.history = Array((adjustment.history + [record]).suffix(20))
        }
        adjustments[key] = adjustment
        coordinateCache.removeValue(forKey: key)
        updateDeviationWarning(name: waypoint.name, base: base, adjusted: targetCoordinate)
        saveAdjustments()
    }
    
    private func resolvedCoordinateSystem(for waypoint: Waypoint) -> CoordinateSystem {
        if let resolved = adjustments[waypoint.stableKey]?.resolvedCoordinateSystem {
            return resolved
        }
        return waypoint.coordinateSystem
    }
    
    private func setResolvedCoordinateSystem(for keys: [String], system: CoordinateSystem) {
        var didChange = false
        for key in keys {
            var adjustment = adjustments[key] ?? WaypointAdjustment(offsetLatitude: 0, offsetLongitude: 0, isLocked: false, history: [], resolvedCoordinateSystem: nil)
            if adjustment.resolvedCoordinateSystem != system {
                adjustment.resolvedCoordinateSystem = system
                adjustments[key] = adjustment
                didChange = true
            }
        }
        if didChange {
            coordinateCache.removeAll()
            saveAdjustments()
        }
    }
    
    private func mapCoordinate(for coordinate: CLLocationCoordinate2D, system: CoordinateSystem) -> CLLocationCoordinate2D {
        switch system {
        case .wgs84:
            return CoordinateTransform.wgs84ToGcj02(coordinate)
        case .gcj02:
            return coordinate
        case .bd09:
            return CoordinateTransform.bd09ToGcj02(coordinate)
        }
    }
    
    private func updateDeviationWarning(name: String, base: CLLocationCoordinate2D, adjusted: CLLocationCoordinate2D) {
        let distance = CLLocation(latitude: base.latitude, longitude: base.longitude)
            .distance(from: CLLocation(latitude: adjusted.latitude, longitude: adjusted.longitude))
        if distance > 5 {
            deviationWarning = DeviationWarning(name: name, meters: distance)
        } else if deviationWarning != nil {
            deviationWarning = nil
        }
    }
    
    private func loadAdjustments() {
        guard let data = UserDefaults.standard.data(forKey: adjustmentsKey) else { return }
        let decoder = JSONDecoder()
        if let saved = try? decoder.decode([String: WaypointAdjustment].self, from: data) {
            adjustments = saved
        }
    }
    
    private func saveAdjustments() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(adjustments) {
            UserDefaults.standard.set(data, forKey: adjustmentsKey)
        }
    }
    
    func setTravelMode(_ mode: TravelMode) {
        guard travelMode != mode else { return }
        travelMode = mode
        reorderCurrentWaypointsAndOptimize()
    }

    func setCareMode(_ mode: String) {
        guard careMode != mode else { return }
        careMode = mode
        reorderCurrentWaypointsAndOptimize()
    }

    private func reorderCurrentWaypointsAndOptimize() {
        guard !waypoints.isEmpty else {
            optimizeRouteIfPossible()
            return
        }
        if !userEdits.isEmpty {
            optimizeRouteIfPossible()
            return
        }
        waypoints = applyPreferenceOrdering(to: waypoints)
        optimizeRouteIfPossible()
    }

    private func applyPreferenceOrdering(to original: [Waypoint]) -> [Waypoint] {
        guard original.count > 2 else { return original }
        let start = original.first!
        let end = original.last!
        let stops = Array(original.dropFirst().dropLast())
        if shouldKeepTransitOrder {
            return [start] + stops + [end]
        }
        var orderedStops = nearestNeighborOrder(stops: stops, from: start)
        if shouldApplyTwoOpt {
            orderedStops = twoOptImprove(stops: orderedStops, start: start, end: end)
        }
        return [start] + orderedStops + [end]
    }

    private var shouldKeepTransitOrder: Bool {
        travelMode == .transit && !isAggressiveCareMode
    }

    private var shouldApplyTwoOpt: Bool {
        if careMode == "携老携幼" {
            return false
        }
        if travelMode == .transit {
            return isAggressiveCareMode
        }
        if travelMode == .driving || travelMode == .taxi {
            return true
        }
        return isAggressiveCareMode
    }

    private var isAggressiveCareMode: Bool {
        careMode == "个人快节奏" || careMode == "特种兵" || careMode == "出差"
    }

    private func nearestNeighborOrder(stops: [Waypoint], from start: Waypoint) -> [Waypoint] {
        guard !stops.isEmpty else { return [] }
        var remain = stops
        var ordered: [Waypoint] = []
        var current = start
        while !remain.isEmpty {
            var bestIndex = 0
            var bestDistance = CLLocationDistance.greatestFiniteMagnitude
            for (idx, candidate) in remain.enumerated() {
                let distance = distanceBetween(current, candidate)
                if distance < bestDistance {
                    bestDistance = distance
                    bestIndex = idx
                }
            }
            current = remain.remove(at: bestIndex)
            ordered.append(current)
        }
        return ordered
    }

    private func twoOptImprove(stops: [Waypoint], start: Waypoint, end: Waypoint) -> [Waypoint] {
        guard stops.count >= 3 else { return stops }
        var best = stops
        var improved = true
        while improved {
            improved = false
            let currentDistance = pathDistance(start: start, stops: best, end: end)
            var bestDistance = currentDistance
            for i in 0..<(best.count - 1) {
                for k in (i + 1)..<best.count {
                    let candidate = twoOptSwap(best, i, k)
                    let candidateDistance = pathDistance(start: start, stops: candidate, end: end)
                    if candidateDistance + 1 < bestDistance {
                        best = candidate
                        bestDistance = candidateDistance
                        improved = true
                    }
                }
            }
        }
        return best
    }

    private func twoOptSwap(_ route: [Waypoint], _ i: Int, _ k: Int) -> [Waypoint] {
        let prefix = Array(route[0..<i])
        let middle = Array(route[i...k].reversed())
        let suffixStart = route.index(after: k)
        let suffix = suffixStart < route.endIndex ? Array(route[suffixStart...]) : []
        return prefix + middle + suffix
    }

    private func pathDistance(start: Waypoint, stops: [Waypoint], end: Waypoint) -> CLLocationDistance {
        let points = [start] + stops + [end]
        guard points.count >= 2 else { return 0 }
        var total: CLLocationDistance = 0
        for idx in 0..<(points.count - 1) {
            total += distanceBetween(points[idx], points[idx + 1])
        }
        return total
    }

    private func distanceBetween(_ lhs: Waypoint, _ rhs: Waypoint) -> CLLocationDistance {
        CLLocation(latitude: lhs.latitude, longitude: lhs.longitude)
            .distance(from: CLLocation(latitude: rhs.latitude, longitude: rhs.longitude))
    }
    
    // MARK: - Completion State
    func markCompleted(_ waypoint: Waypoint) {
        completedKeys.insert(waypoint.stableKey)
        saveCompleted()
    }
    
    func unmarkCompleted(_ waypoint: Waypoint) {
        completedKeys.remove(waypoint.stableKey)
        saveCompleted()
    }
    
    func isCompleted(_ waypoint: Waypoint) -> Bool {
        completedKeys.contains(waypoint.stableKey)
    }
    
    func nextUncompletedIndex() -> Int? {
        for (i, w) in waypoints.enumerated() {
            if !isCompleted(w) { return i }
        }
        return nil
    }
    
    private func loadCompleted() {
        if let data = UserDefaults.standard.data(forKey: completedKey),
           let set = try? JSONDecoder().decode(Set<String>.self, from: data) {
            completedKeys = set
        }
    }
    
    private func saveCompleted() {
        if let data = try? JSONEncoder().encode(completedKeys) {
            UserDefaults.standard.set(data, forKey: completedKey)
        }
    }
    
    private func pruneCompletedForCurrentWaypoints() {
        let valid = Set(waypoints.map { $0.stableKey })
        let filtered = completedKeys.intersection(valid)
        if filtered != completedKeys {
            completedKeys = filtered
            saveCompleted()
        }
    }
    
    private func loadGeocodeCache() {
        guard let data = UserDefaults.standard.data(forKey: geocodeCacheKey) else { return }
        let decoder = JSONDecoder()
        if let saved = try? decoder.decode([String: GeocodeCacheEntry].self, from: data) {
            geocodeDiskCache = saved
        }
    }
    
    private func saveGeocodeCache() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(geocodeDiskCache) {
            UserDefaults.standard.set(data, forKey: geocodeCacheKey)
        }
    }
    
    private struct CoordinateCacheEntry {
        let baseLatitude: Double
        let baseLongitude: Double
        let offsetLatitude: Double
        let offsetLongitude: Double
        let adjusted: CLLocationCoordinate2D
    }
}

private struct GeocodeCacheEntry: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    let updatedAt: Date
    let usedGlobalFallback: Bool
    
    init(latitude: Double, longitude: Double, updatedAt: Date, usedGlobalFallback: Bool = false) {
        self.latitude = latitude
        self.longitude = longitude
        self.updatedAt = updatedAt
        self.usedGlobalFallback = usedGlobalFallback
    }
    
    enum CodingKeys: String, CodingKey {
        case latitude, longitude, updatedAt, usedGlobalFallback
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        latitude = try container.decode(Double.self, forKey: .latitude)
        longitude = try container.decode(Double.self, forKey: .longitude)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        usedGlobalFallback = try container.decodeIfPresent(Bool.self, forKey: .usedGlobalFallback) ?? false
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        guard places >= 0 else { return self }
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
