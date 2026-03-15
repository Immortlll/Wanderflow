import SwiftUI
import Combine
import AMapSearchKit
import CoreLocation
import Foundation

class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var userInput: String = ""
    @Published var isLoading: Bool = false
    @Published var latestItinerary: Itinerary?
    
    private var cancellables = Set<AnyCancellable>()
    private let aiService = AIService.shared
    private let amapManager = AmapManager.shared
    private let itineraryKeywords = [
        "行程", "规划", "旅行计划", "旅游计划", "出行计划",
        "路线", "攻略", "安排", "几天", "玩几天",
        "itinerary", "trip plan", "travel plan", "plan a trip", "plan a travel"
    ]
    private let placeIntentKeywords = [
        "去", "到", "在哪", "在哪里", "定位", "导航", "地图", "怎么走", "怎么去",
        "where", "location", "navigate", "map", "go to"
    ]
    
    func sendMessage(using routeStore: RoutePlanStore, preferences: TripPreferenceContext) {
        let prompt = userInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { return }
        
        messages.append(Message(content: prompt, isUser: true, itinerary: nil))
        userInput = ""
        isLoading = true
        
        if shouldGenerateItinerary(for: prompt) {
            sendItineraryRequest(prompt: prompt, preferences: preferences)
            return
        }
        
        Task {
            if shouldTryPlaceLookup(for: prompt) {
                let regionHints = extractRegionHints(from: messages, prompt: prompt)
                let candidates = await resolvePlaceCandidates(
                    from: prompt,
                    regionHints: regionHints,
                    routeWaypoints: routeStore.waypoints
                )
                if !candidates.isEmpty {
                    await MainActor.run {
                        self.messages.append(
                            Message(
                                content: "找到以下候选地点，请选择加入路线：",
                                isUser: false,
                                itinerary: nil,
                                mapJumpTarget: nil,
                                placeCandidates: candidates
                            )
                        )
                        self.isLoading = false
                    }
                    return
                }
                if let target = await resolveMapJumpTarget(from: prompt) {
                    await MainActor.run {
                        self.messages.append(
                            Message(
                                content: "已识别地点：\(target.name)\n点击下方链接可跳转地图并查看气泡标注。",
                                isUser: false,
                                itinerary: nil,
                                mapJumpTarget: target
                            )
                        )
                        self.isLoading = false
                    }
                    return
                }
            }
            await MainActor.run {
                self.sendChatRequest(prompt: prompt)
            }
        }
    }
    
    private func sendItineraryRequest(prompt: String, preferences: TripPreferenceContext) {
        aiService.generateItinerary(prompt: prompt, context: preferences)
            .map { Message(content: "已生成行程，是否应用到地图？", isUser: false, itinerary: $0) }
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.messages.append(Message(content: "Error: \(error.localizedDescription)", isUser: false, itinerary: nil))
                }
            }, receiveValue: { [weak self] message in
                self?.messages.append(message)
                if let itinerary = message.itinerary {
                    self?.latestItinerary = itinerary
                }
            })
            .store(in: &cancellables)
    }
    
    private func sendChatRequest(prompt: String) {
        aiService.generateChat(prompt: prompt)
            .map { Message(content: $0, isUser: false, itinerary: nil) }
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.messages.append(Message(content: "Error: \(error.localizedDescription)", isUser: false, itinerary: nil))
                }
            }, receiveValue: { [weak self] message in
                self?.messages.append(message)
            })
            .store(in: &cancellables)
    }
    
    private func shouldGenerateItinerary(for input: String) -> Bool {
        let lowercased = input.lowercased()
        return itineraryKeywords.contains { keyword in
            lowercased.contains(keyword.lowercased())
        }
    }
    
    private func shouldTryPlaceLookup(for input: String) -> Bool {
        let lowercased = input.lowercased()
        let placeTerms = [
            "火锅", "牛肉", "餐厅", "饭店", "小吃", "店", "馆", "咖啡",
            "奶茶", "酒吧", "烧烤", "生蚝", "海鲜", "面馆", "粥", "夜宵"
        ]
        if placeIntentKeywords.contains(where: { lowercased.contains($0.lowercased()) }) {
            return true
        }
        return placeTerms.contains { lowercased.contains($0.lowercased()) }
    }
    
    private func resolveMapJumpTarget(from input: String) async -> MapJumpTarget? {
        let queries = candidatePlaceQueries(from: input)
        for query in queries {
            do {
                let pois = try await searchPOIs(keyword: query)
                if let best = selectBestPOI(from: pois, query: query) {
                    let name = best.name ?? query
                    return MapJumpTarget(
                        name: name,
                        latitude: Double(best.location.latitude),
                        longitude: Double(best.location.longitude),
                        source: "chat"
                    )
                }
            } catch {
                print("POI lookup error: query=\(query), error=\(error.localizedDescription)")
            }
        }
        return nil
    }

    private func searchPOIs(keyword: String) async throws -> [AMapPOI] {
        if let city = amapManager.preferredCity, !city.isEmpty {
            let limited = try await amapManager.searchPOIKeywords(keyword: keyword, city: city, cityLimit: true)
            if !limited.isEmpty { return limited }
            let relaxed = try await amapManager.searchPOIKeywords(keyword: keyword, city: city, cityLimit: false)
            if !relaxed.isEmpty { return relaxed }
        }
        return try await amapManager.searchPOIKeywords(keyword: keyword, city: nil, cityLimit: false)
    }
    
    private func candidatePlaceQueries(from input: String) -> [String] {
        var candidates: [String] = []
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            candidates.append(trimmed)
        }
        
        let patterns = ["去", "到", "在", "导航到", "定位到", "帮我找", "带我去"]
        for marker in patterns {
            if let range = trimmed.range(of: marker) {
                let tail = String(trimmed[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
                if tail.count >= 2 {
                    candidates.append(tail)
                }
            }
        }
        
        return Array(Set(candidates)).sorted { $0.count > $1.count }
    }
    
    private func selectBestPOI(from pois: [AMapPOI], query: String) -> AMapPOI? {
        guard !pois.isEmpty else { return nil }
        let normalized = query.lowercased()
        let exactNameMatch = pois.first { poi in
            (poi.name ?? "").lowercased().contains(normalized)
        }
        if let exactNameMatch {
            return exactNameMatch
        }
        return pois.first
    }

    private func extractRegionHints(from messages: [Message], prompt: String) -> [String] {
        let knownRegions = [
            "潮州", "汕头", "揭阳", "普宁", "潮安", "澄海", "南澳", "饶平",
            "广州", "深圳", "珠海", "佛山", "东莞", "北京", "上海", "杭州",
            "南京", "苏州", "武汉", "长沙", "成都", "重庆", "西安", "天津",
            "青岛", "大连", "厦门", "福州", "昆明", "海口", "三亚"
        ]
        let corpus = (messages.suffix(6).map { $0.content } + [prompt]).joined(separator: " ")
        let hits = knownRegions.filter { corpus.contains($0) }
        return Array(Set(hits))
    }

    private func resolvePlaceCandidates(from input: String, regionHints: [String], routeWaypoints: [Waypoint]) async -> [ChatPlaceCandidate] {
        let queries = candidatePlaceQueries(from: input)
        guard let query = queries.first else { return [] }
        let learning = loadLearningState()
        var pois: [AMapPOI] = []
        if let region = regionHints.first, !region.isEmpty {
            if let hit = try? await amapManager.searchPOIKeywords(keyword: query, city: region, cityLimit: true),
               !hit.isEmpty {
                pois = hit
            } else if let relaxed = try? await amapManager.searchPOIKeywords(keyword: query, city: region, cityLimit: false),
                      !relaxed.isEmpty {
                pois = relaxed
            }
        }
        if pois.isEmpty {
            if let hit = try? await searchPOIs(keyword: query) {
                pois = hit
            }
        }
        let candidates: [ChatPlaceCandidate] = pois.compactMap { poi -> ChatPlaceCandidate? in
            guard let location = poi.location else { return nil }
            let coordinate = CLLocationCoordinate2D(latitude: Double(location.latitude), longitude: Double(location.longitude))
            let address = poi.address ?? ""
            return buildCandidate(
                name: poi.name ?? query,
                address: address,
                coordinate: coordinate,
                query: query,
                regionHints: regionHints,
                learning: learning,
                routeWaypoints: routeWaypoints
            )
        }
        let ordered = candidates.sorted { $0.score > $1.score }
        return Array(ordered.prefix(5))
    }

    private func buildCandidate(
        name: String,
        address: String,
        coordinate: CLLocationCoordinate2D,
        query: String,
        regionHints: [String],
        learning: PlaceLearningState,
        routeWaypoints: [Waypoint]
    ) -> ChatPlaceCandidate {
        let normalizedName = normalizeText(name)
        let normalizedQuery = normalizeText(query)
        let nameScore = similarityScore(normalizedName, normalizedQuery)
        let regionHit = regionHints.first { address.contains($0) }
        let regionScore = regionHit == nil ? 0 : 1
        let distance = routeDistanceMeters(to: coordinate, waypoints: routeWaypoints)
        let routeScore = distance == nil ? 0 : 1 / (1 + (distance! / 1000))
        let historyNameCount = learning.nameCounts[normalizedName] ?? 0
        let historyRegionCount = regionHit == nil ? 0 : (learning.regionCounts[regionHit!] ?? 0)
        let historyScore = min(1, log1p(Double(historyNameCount + historyRegionCount)) / 3)
        let weights = learning.weights
        let total = (weights["name"] ?? 0.45) * nameScore
            + (weights["region"] ?? 0.2) * Double(regionScore)
            + (weights["route"] ?? 0.2) * routeScore
            + (weights["history"] ?? 0.15) * historyScore
        var reasons: [String] = []
        if nameScore >= 0.7 { reasons.append("名称匹配") }
        if let regionHit = regionHit { reasons.append("地址匹配\(regionHit)") }
        if let distance = distance {
            reasons.append("距路线约\(Int(distance))米")
        }
        if historyScore > 0.2 { reasons.append("偏好命中") }
        return ChatPlaceCandidate(
            id: "\(normalizedName)|\(coordinate.latitude)|\(coordinate.longitude)",
            name: name,
            address: address,
            coordinate: coordinate,
            score: total,
            distanceMeters: distance,
            reasons: reasons,
            normalizedName: normalizedName,
            regionHit: regionHit
        )
    }

    private func normalizeText(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func similarityScore(_ a: String, _ b: String) -> Double {
        guard !a.isEmpty, !b.isEmpty else { return 0 }
        if a.contains(b) || b.contains(a) { return 1 }
        let aSet = Set(a.map { $0 })
        let bSet = Set(b.map { $0 })
        let intersect = aSet.intersection(bSet).count
        let union = max(1, aSet.union(bSet).count)
        return Double(intersect) / Double(union)
    }

    private func routeDistanceMeters(to coordinate: CLLocationCoordinate2D, waypoints: [Waypoint]) -> Double? {
        guard !waypoints.isEmpty else { return nil }
        let target = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return waypoints
            .map { CLLocation(latitude: $0.latitude, longitude: $0.longitude) }
            .map { $0.distance(from: target) }
            .min()
    }

    func applyPlaceSelection(_ candidate: ChatPlaceCandidate) {
        var state = loadLearningState()
        let name = candidate.normalizedName
        state.nameCounts[name, default: 0] += 1
        if let regionHit = candidate.regionHit {
            state.regionCounts[regionHit, default: 0] += 1
        }
        let nameWeight = (state.weights["name"] ?? 0.45) + 0.02
        state.weights["name"] = min(0.8, nameWeight)
        if candidate.regionHit != nil {
            let regionWeight = (state.weights["region"] ?? 0.2) + 0.02
            state.weights["region"] = min(0.6, regionWeight)
        }
        if candidate.distanceMeters != nil {
            let routeWeight = (state.weights["route"] ?? 0.2) + 0.02
            state.weights["route"] = min(0.6, routeWeight)
        }
        let historyWeight = (state.weights["history"] ?? 0.15) + 0.01
        state.weights["history"] = min(0.5, historyWeight)
        saveLearningState(state)
        messages.append(Message(content: "已加入路线：\(candidate.name)", isUser: false, itinerary: nil))
    }

    private func loadLearningState() -> PlaceLearningState {
        let key = "chat_place_learning_v1"
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(PlaceLearningState.self, from: data) {
            return decoded
        }
        return PlaceLearningState(
            weights: ["name": 0.45, "region": 0.2, "route": 0.2, "history": 0.15],
            nameCounts: [:],
            regionCounts: [:]
        )
    }

    private func saveLearningState(_ state: PlaceLearningState) {
        let key = "chat_place_learning_v1"
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

struct Message: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let itinerary: Itinerary?
    let mapJumpTarget: MapJumpTarget?
    let placeCandidates: [ChatPlaceCandidate]?
    
    init(content: String, isUser: Bool, itinerary: Itinerary? = nil, mapJumpTarget: MapJumpTarget? = nil, placeCandidates: [ChatPlaceCandidate]? = nil) {
        self.content = content
        self.isUser = isUser
        self.itinerary = itinerary
        self.mapJumpTarget = mapJumpTarget
        self.placeCandidates = placeCandidates
    }
}

struct ChatPlaceCandidate: Identifiable {
    let id: String
    let name: String
    let address: String
    let coordinate: CLLocationCoordinate2D
    let score: Double
    let distanceMeters: Double?
    let reasons: [String]
    let normalizedName: String
    let regionHit: String?
}

private struct PlaceLearningState: Codable {
    var weights: [String: Double]
    var nameCounts: [String: Int]
    var regionCounts: [String: Int]
}

struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    @EnvironmentObject private var routeStore: RoutePlanStore
    @EnvironmentObject private var tripPreferenceStore: TripPreferenceStore
    
    var body: some View {
        VStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(viewModel.messages) { msg in
                        VStack(alignment: msg.isUser ? .trailing : .leading) {
                            HStack {
                                if msg.isUser { Spacer() }
                                Text(msg.content)
                                    .font(.body)
                                    .padding()
                                    .background(msg.isUser ? Color("BrandPrimary") : Color("GlassFill"))
                                    .foregroundColor(msg.isUser ? .white : .primary)
                                    .cornerRadius(16)
                                if !msg.isUser { Spacer() }
                            }
                            
                            if let target = msg.mapJumpTarget {
                                HStack {
                                    if msg.isUser { Spacer() }
                                    Button {
                                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                        routeStore.jumpToMapTarget(target)
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "map.fill")
                                                .font(.callout.weight(.semibold))
                                            Text("在地图查看：\(target.name)")
                                                .font(.callout.weight(.semibold))
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(
                                            LinearGradient(
                                                colors: [Color.blue.opacity(0.8), Color.cyan.opacity(0.8)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .clipShape(Capsule())
                                        .shadow(color: Color.blue.opacity(0.3), radius: 6, x: 0, y: 4)
                                    }
                                    .frame(minHeight: 44)
                                    .accessibilityLabel("在地图查看\(target.name)")
                                    if !msg.isUser { Spacer() }
                                }
                                .padding(.horizontal)
                                .padding(.top, 4)
                            }

                            if let candidates = msg.placeCandidates, !candidates.isEmpty {
                                VStack(alignment: .leading, spacing: 10) {
                                    ForEach(candidates) { item in
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(item.name)
                                                .font(.headline)
                                            if !item.address.isEmpty {
                                                Text(item.address)
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            if !item.reasons.isEmpty {
                                                Text(item.reasons.joined(separator: " · "))
                                                    .font(.caption2)
                                                    .foregroundColor(.secondary)
                                            }
                                            HStack {
                                                Button {
                                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                                    let waypoint = Waypoint(
                                                        name: item.name,
                                                        latitude: item.coordinate.latitude,
                                                        longitude: item.coordinate.longitude,
                                                        eta: "待定",
                                                        stayDurationMinutes: 60,
                                                        kind: .stop,
                                                        coordinateSystem: .gcj02,
                                                        isAutoCoordinateSystem: false
                                                    )
                                                    routeStore.addWaypointBeforeEnd(waypoint)
                                                    routeStore.jumpToMapTarget(
                                                        MapJumpTarget(
                                                            name: item.name,
                                                            latitude: item.coordinate.latitude,
                                                            longitude: item.coordinate.longitude,
                                                            source: "chat_select"
                                                        )
                                                    )
                                                    viewModel.applyPlaceSelection(item)
                                                } label: {
                                                    HStack(spacing: 6) {
                                                        Image(systemName: "plus.circle.fill")
                                                            .font(.callout.weight(.semibold))
                                                        Text("加入路线")
                                                            .font(.callout.weight(.semibold))
                                                    }
                                                    .foregroundColor(.white)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 8)
                                                    .background(
                                                        LinearGradient(
                                                            colors: [Color.green.opacity(0.8), Color.blue.opacity(0.8)],
                                                            startPoint: .leading,
                                                            endPoint: .trailing
                                                        )
                                                    )
                                                    .clipShape(Capsule())
                                                    .shadow(color: Color.green.opacity(0.3), radius: 6, x: 0, y: 4)
                                                }
                                                .frame(minHeight: 44)
                                                .accessibilityLabel("加入路线")
                                                Spacer()
                                            }
                                        }
                                        .padding(12)
                                        .background(Color("GlassFill"))
                                        .cornerRadius(12)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.top, 4)
                            }
                            
                            if let itinerary = msg.itinerary {
                                ItineraryCard(itinerary: itinerary)
                                    .padding(.horizontal)
                                    .padding(.top, 4)
                                
                                HStack {
                                    if msg.isUser { Spacer() }
                                    Button {
                                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                        applyRoutePreferencesToStore()
                                        routeStore.applyItineraryAndJump(itinerary)
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "map.fill")
                                                .font(.callout.weight(.semibold))
                                            Text("应用到地图")
                                                .font(.callout.weight(.semibold))
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(
                                            LinearGradient(
                                                colors: [Color.purple.opacity(0.8), Color.blue.opacity(0.8)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .clipShape(Capsule())
                                        .shadow(color: Color.purple.opacity(0.3), radius: 6, x: 0, y: 4)
                                    }
                                    .frame(minHeight: 44)
                                    .accessibilityLabel("应用行程到地图")
                                    if !msg.isUser { Spacer() }
                                }
                                .padding(.horizontal)
                                .padding(.top, 4)
                            }
                        }
                    }
                    if viewModel.isLoading {
                        HStack {
                            ProgressView()
                                .padding()
                            Spacer()
                        }
                    }
                }
                .padding()
            }
            
            HStack {
                TextField("Ask about Chaoshan travel...", text: $viewModel.userInput)
                    .textFieldStyle(.roundedBorder)
                    .padding()
                    .font(.body)
                    .accessibilityLabel("输入旅行问题")
                
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    viewModel.sendMessage(using: routeStore, preferences: tripPreferenceStore.context.scopedToChaoshan())
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.white)
                        .padding()
                        .background(Circle().fill(Color("BrandPrimary")))
                }
                .padding(.trailing)
                .frame(minHeight: 44)
                .accessibilityLabel("发送")
            }
            .background(.ultraThinMaterial)
        }
        .navigationTitle("AI 向导")
    }

    private func applyRoutePreferencesToStore() {
        switch tripPreferenceStore.travelMode {
        case "步行":
            routeStore.setTravelMode(.walking)
        case "公交":
            routeStore.setTravelMode(.transit)
        case "打车":
            routeStore.setTravelMode(.taxi)
        default:
            routeStore.setTravelMode(.driving)
        }
        routeStore.setCareMode(tripPreferenceStore.careMode)
    }
}
