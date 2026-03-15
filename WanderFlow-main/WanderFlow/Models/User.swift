import Foundation
import Combine

struct UserProfile: Codable, Identifiable {
    var id: UUID
    var name: String
    var preferences: [String] // e.g., "Foodie", "History", "Nature"
    var budgetRange: ClosedRange<Double>
    var visitedPOIs: [UUID]
    var mbti: String?
    var personaTags: [String]?
    
    static let defaultProfile = UserProfile(
        id: UUID(),
        name: "Traveler",
        preferences: [],
        budgetRange: 0...1000,
        visitedPOIs: [],
        mbti: nil,
        personaTags: []
    )
}

struct TripPreferenceContext: Codable, Equatable {
    let city: String?
    let days: Int
    let budgetMax: Double
    let travelMode: String
    let careMode: String
    let tags: [String]
    let travelersCount: Int
    let budgetPerDay: Double
    let hasElderly: Bool
    let hasChildren: Bool
    let notes: String?

    init(
        city: String?,
        days: Int,
        budgetMax: Double,
        travelMode: String,
        careMode: String,
        tags: [String],
        travelersCount: Int = 1,
        budgetPerDay: Double = 0,
        hasElderly: Bool = false,
        hasChildren: Bool = false,
        notes: String? = nil
    ) {
        self.city = city
        self.days = days
        self.budgetMax = budgetMax
        self.travelMode = travelMode
        self.careMode = careMode
        self.tags = tags
        self.travelersCount = max(1, min(5, travelersCount))
        self.budgetPerDay = max(0, min(10_000, budgetPerDay))
        self.hasElderly = hasElderly
        self.hasChildren = hasChildren
        let trimmedNotes = notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.notes = trimmedNotes?.isEmpty == true ? nil : trimmedNotes
    }

    private static let chaoshanCities = ["汕头", "潮州", "揭阳"]

    static func canonicalChaoshanCity(from raw: String?) -> String? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else { return nil }
        for city in chaoshanCities where trimmed.contains(city) {
            return city
        }
        return nil
    }

    func scopedToChaoshan() -> TripPreferenceContext {
        TripPreferenceContext(
            city: Self.canonicalChaoshanCity(from: city),
            days: days,
            budgetMax: budgetMax,
            travelMode: travelMode,
            careMode: careMode,
            tags: tags,
            travelersCount: travelersCount,
            budgetPerDay: budgetPerDay,
            hasElderly: hasElderly,
            hasChildren: hasChildren,
            notes: notes
        )
    }
}

final class TripPreferenceStore: ObservableObject {
    @Published var city: String = ""
    @Published var days: Int = 2
    @Published var budgetMax: Double = 2000
    @Published var travelMode: String = "自驾"
    @Published var careMode: String = "默认"
    @Published var tags: [String] = []

    var context: TripPreferenceContext {
        let normalizedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let cityValue = normalizedCity.isEmpty ? nil : normalizedCity
        let safeDays = max(1, days)
        let safeBudgetMax = max(0, budgetMax)
        return TripPreferenceContext(
            city: cityValue,
            days: safeDays,
            budgetMax: safeBudgetMax,
            travelMode: travelMode,
            careMode: careMode,
            tags: tags,
            travelersCount: 1,
            budgetPerDay: safeBudgetMax / Double(safeDays),
            hasElderly: false,
            hasChildren: false,
            notes: nil
        )
    }
}
