import Foundation
import Combine
import CoreLocation
import AMapNaviKit

// MARK: - AI Service Implementation
class AIService: ObservableObject, RouteOptimizing {
    static let shared = AIService()
    private let apiKey: String
    private let baseURL = "https://www.sophnet.com/api/open-apis/v1/chat/completions"
    private let amapBaseURL = "https://restapi.amap.com/v5/direction/driving"
    private let amapKey: String
    private let amapTimeout: TimeInterval = 1.5
    private let promptBuilder = TravelPromptBuilder()
    
    init() {
        self.apiKey = "_kW447xggdQ0dxGN_z6CU96NMii6HqsLOhoy0fDxcyle7klodI8_Ug-qrG9uRzfyImLU0ONyaz78mwGyRATt7w"
        self.amapKey = ProcessInfo.processInfo.environment["AMAP_API_KEY"]
            ?? (Bundle.main.object(forInfoDictionaryKey: "AMAP_API_KEY") as? String ?? "")
    }

    struct APIError: LocalizedError, Sendable {
        let statusCode: Int
        let body: String?
        let underlying: Error?
        
        var errorDescription: String? {
            var parts: [String] = ["HTTP \(statusCode)"]
            if let body, !body.isEmpty {
                parts.append(body)
            }
            if let underlying {
                parts.append(underlying.localizedDescription)
            }
            return parts.joined(separator: " | ")
        }
    }

    private struct HomeRecommendationsPayload: Codable {
        let recommendations: [Itinerary]
    }
    
    private func requestData(parameters: [String: Any]) -> AnyPublisher<Data, Error> {
        guard let url = URL(string: baseURL) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: parameters, options: [])
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { output in
                guard let response = output.response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                guard (200..<300).contains(response.statusCode) else {
                    let body = String(data: output.data, encoding: .utf8)
                    throw APIError(statusCode: response.statusCode, body: body, underlying: nil)
                }
                return output.data
            }
            .eraseToAnyPublisher()
    }
    
    func generateItinerary(prompt: String, context: TripPreferenceContext? = nil) -> AnyPublisher<Itinerary, Error> {
        // If no API Key, return mock immediately (for demo purposes)
        /*
        if apiKey.isEmpty || true { // Force Mock for now as Alamofire is missing in CLI env
            print("⚠️ No API Key found or Alamofire missing. Returning mock data.")
            return Just(Self.mockItinerary)
                .setFailureType(to: Error.self)
                .delay(for: .seconds(2), scheduler: RunLoop.main)
                .eraseToAnyPublisher()
        }
        */
        
        let profile = UserRepository.shared.load()
        let scopedContext = context?.scopedToChaoshan()
        let systemPrompt = promptBuilder.buildSystemPrompt(task: .itinerary, userPrompt: prompt, profile: profile, tripContext: scopedContext)
        
        let parameters: [String: Any] = [
            "model": "gemini-3-pro-preview", // or gpt-4o
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]
        
        return requestData(parameters: parameters)
            .tryMap { data in
                do {
                    return try JSONDecoder().decode(OpenAIResponse.self, from: data)
                } catch {
                    let body = String(data: data, encoding: .utf8)
                    throw APIError(statusCode: 200, body: body, underlying: error)
                }
            }
            .tryMap { response in
                guard let content = response.choices.first?.message.content else {
                    throw URLError(.badServerResponse)
                }
                let cleanJSON = self.cleanJSONContent(content)
                
                guard let data = cleanJSON.data(using: .utf8) else {
                    throw URLError(.cannotDecodeContentData)
                }
                
                let itinerary = try JSONDecoder().decode(Itinerary.self, from: data)
                return self.sanitizeItineraryToChaoshan(itinerary)
            }
            .eraseToAnyPublisher()
        
        // return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
    }

    func generateHomeRecommendations(context: TripPreferenceContext) -> AnyPublisher<[Itinerary], Error> {
        let profile = UserRepository.shared.load()
        let scopedContext = context.scopedToChaoshan()
        let tags = scopedContext.tags.isEmpty ? "无" : scopedContext.tags.joined(separator: "、")
        let city = scopedContext.city ?? "潮汕"
        let notes = scopedContext.notes ?? "无"
        let prompt = """
        请生成 3 条可直接应用到地图的出行推荐。
        城市偏好：\(city)
        出行天数：\(scopedContext.days) 天
        预算上限：\(Int(scopedContext.budgetMax)) 元
        单日预算：\(Int(scopedContext.budgetPerDay)) 元/天
        出行人数：\(scopedContext.travelersCount) 人
        是否有老人：\(scopedContext.hasElderly ? "是" : "否")
        是否有小孩：\(scopedContext.hasChildren ? "是" : "否")
        备注：\(notes)
        出行方式：\(scopedContext.travelMode)
        人文关怀：\(scopedContext.careMode)
        偏好标签：\(tags)
        """
        let systemPrompt = promptBuilder.buildSystemPrompt(
            task: .homeRecommendations,
            userPrompt: prompt,
            profile: profile,
            tripContext: scopedContext
        )
        let parameters: [String: Any] = [
            "model": "gemini-3-pro-preview",
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]
        return requestData(parameters: parameters)
            .tryMap { data in
                do {
                    return try JSONDecoder().decode(OpenAIResponse.self, from: data)
                } catch {
                    let body = String(data: data, encoding: .utf8)
                    throw APIError(statusCode: 200, body: body, underlying: error)
                }
            }
            .tryMap { response in
                guard let content = response.choices.first?.message.content else {
                    throw URLError(.badServerResponse)
                }
                let cleanJSON = self.cleanJSONContent(content)
                guard let data = cleanJSON.data(using: .utf8) else {
                    throw URLError(.cannotDecodeContentData)
                }
                if let payload = try? JSONDecoder().decode(HomeRecommendationsPayload.self, from: data) {
                    let candidates = payload.recommendations
                        .map(self.sanitizeItineraryToChaoshan(_:))
                        .filter { !$0.days.isEmpty }
                    guard !candidates.isEmpty else {
                        throw URLError(.cannotDecodeContentData)
                    }
                    return Array(candidates.prefix(3))
                }
                if let direct = try? JSONDecoder().decode([Itinerary].self, from: data) {
                    let candidates = direct
                        .map(self.sanitizeItineraryToChaoshan(_:))
                        .filter { !$0.days.isEmpty }
                    guard !candidates.isEmpty else {
                        throw URLError(.cannotDecodeContentData)
                    }
                    return Array(candidates.prefix(3))
                }
                throw URLError(.cannotDecodeContentData)
            }
            .eraseToAnyPublisher()
    }
    
    func generateChat(prompt: String) -> AnyPublisher<String, Error> {
        let profile = UserRepository.shared.load()
        let systemPrompt = promptBuilder.buildSystemPrompt(task: .chat, userPrompt: prompt, profile: profile)
        
        let parameters: [String: Any] = [
            "model": "gemini-3-pro-preview",
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]
        
        return requestData(parameters: parameters)
            .tryMap { data in
                do {
                    return try JSONDecoder().decode(OpenAIResponse.self, from: data)
                } catch {
                    let body = String(data: data, encoding: .utf8)
                    throw APIError(statusCode: 200, body: body, underlying: error)
                }
            }
            .tryMap { response in
                guard let content = response.choices.first?.message.content else {
                    throw URLError(.badServerResponse)
                }
                return content
            }
            .eraseToAnyPublisher()
    }
    
    struct AMapServiceError: LocalizedError, Sendable {
        let info: String?
        let infocode: String?
        
        var errorDescription: String? {
            var parts: [String] = []
            if let info { parts.append(info) }
            if let infocode { parts.append(infocode) }
            return parts.isEmpty ? "AMap Error" : parts.joined(separator: " | ")
        }
    }
    
    func optimizeRoute(waypoints: [Waypoint], mode: TransportMode = .driving) -> AnyPublisher<OptimizedRoute, Error> {
        guard waypoints.count >= 2 else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        let start = waypoints.first!.amapCoordinate
        let end = waypoints.last!.amapCoordinate
        let via = waypoints.dropFirst().dropLast().map { $0.amapCoordinate }
        
        return Future<OptimizedRoute, Error> { promise in
            Task {
                do {
                    let naviRoute: AMapNaviRoute
                    switch mode {
                    case .driving:
                        naviRoute = try await AmapManager.shared.calculateDriveRoute(start: start, end: end, waypoints: via)
                    case .walking:
                        // Walking usually doesn't support waypoints in basic API, using Start/End
                        naviRoute = try await AmapManager.shared.calculateWalkRoute(start: start, end: end)
                    case .cycling:
                        // Cycling usually doesn't support waypoints in basic API, using Start/End
                        naviRoute = try await AmapManager.shared.calculateRideRoute(start: start, end: end)
                    }
                    
                    let optimized = self.convertNaviRouteToOptimized(naviRoute)
                    print("Route optimize success: mode=\(mode.rawValue), waypoints=\(waypoints.count), polyline=\(optimized.polyline.count), distance=\(optimized.totalDistanceMeters)")
                    promise(.success(optimized))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func convertNaviRouteToOptimized(_ route: AMapNaviRoute) -> OptimizedRoute {
        let coords = route.routeCoordinates.compactMap { point -> RouteCoordinate? in
            return RouteCoordinate(latitude: Double(point.latitude), longitude: Double(point.longitude))
        }
        
        var segments: [RouteSegment] = []
        // Note: AMapNaviRoute structure varies by SDK version and type (Drive/Walk/Ride).
        // Standard AMapNaviRoute often uses 'routeSegments' or 'routePaths' but properties differ.
        // For MVP, we skip detailed step extraction or would need to parse 'routeSegments' if available.
        // If we need turn-by-turn text, we should use AMapSearchAPI (AMapDrivingRouteSearch) instead.
        /*
        if let steps = route.routeSteps {
            for step in steps {
                let segment = RouteSegment(
                    instruction: step.iconType.description,
                    distanceMeters: step.length,
                    durationSeconds: step.time,
                    action: nil
                )
                segments.append(segment)
            }
        }
        */
        
        var optimized = OptimizedRoute(
            polyline: coords,
            totalDistanceMeters: route.routeLength,
            totalDurationSeconds: route.routeTime,
            congestionIndex: 0,
            trafficLightCount: route.routeTrafficLightCount
        )
        optimized.segments = segments
        return optimized
    }
    
    // MARK: - Mock Data
    static var mockItinerary: Itinerary {
        Itinerary(
            title: "Taste of Chaoshan: 2-Day Food Trip",
            days: [
                DayPlan(day: 1, activities: [
                    Activity(time: "09:00", poiName: "Small Park (Old Town)", description: "Explore the colonial architecture.", type: "Sightseeing", eta: "09:00", stayDurationMinutes: 60),
                    Activity(time: "12:00", poiName: "Fuhe Cheng Beef Hotpot", description: "Authentic Chaoshan beef hotpot.", type: "Food", eta: "12:00", stayDurationMinutes: 90),
                    Activity(time: "15:00", poiName: "Queshi Scenic Area", description: "Nature walk with sea views.", type: "Nature", eta: "15:00", stayDurationMinutes: 90)
                ]),
                DayPlan(day: 2, activities: [
                    Activity(time: "10:00", poiName: "Guangji Bridge", description: "Ancient pontoon bridge.", type: "History", eta: "10:00", stayDurationMinutes: 60),
                    Activity(time: "13:00", poiName: "Paifang Street", description: "Street food and local snacks.", type: "Food", eta: "13:00", stayDurationMinutes: 90)
                ])
            ]
        )
    }

    private func cleanJSONContent(_ content: String) -> String {
        content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func sanitizeItineraryToChaoshan(_ itinerary: Itinerary) -> Itinerary {
        let sanitizedDays = itinerary.days.map { day in
            let sanitizedActivities = day.activities.map { sanitizeActivityToChaoshan($0) }
            return DayPlan(id: day.id, day: day.day, activities: sanitizedActivities)
        }
        return Itinerary(id: itinerary.id, title: itinerary.title, days: sanitizedDays)
    }

    private func sanitizeActivityToChaoshan(_ activity: Activity) -> Activity {
        guard let latitude = activity.latitude, let longitude = activity.longitude else {
            return activity
        }
        let normalized = normalizedCoordinate(latitude: latitude, longitude: longitude)
        if !ChaoshanGeoScope.contains(normalized) {
            return Activity(
                id: activity.id,
                time: activity.time,
                poiName: activity.poiName,
                description: activity.description,
                type: activity.type,
                latitude: nil,
                longitude: nil,
                eta: activity.eta,
                stayDurationMinutes: activity.stayDurationMinutes,
                coordinateSystem: nil
            )
        }
        return activity
    }

    private func normalizedCoordinate(latitude: Double, longitude: Double) -> CLLocationCoordinate2D {
        if abs(latitude) > 90, abs(longitude) <= 90 {
            return CLLocationCoordinate2D(latitude: longitude, longitude: latitude)
        }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
