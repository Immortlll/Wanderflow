import XCTest
@testable import WanderFlow

final class TravelPromptBuilderTests: XCTestCase {
    private let builder = TravelPromptBuilder()

    func testFoodieOnlyEnforcesHardForbiddenDomains() {
        let profile = UserProfile(
            id: UUID(),
            name: "A",
            preferences: ["Foodie"],
            budgetRange: 0...1000,
            visitedPOIs: [],
            mbti: nil,
            personaTags: []
        )

        let prompt = builder.buildSystemPrompt(task: .itinerary, userPrompt: "帮我规划两天行程", profile: profile)

        XCTAssertTrue(prompt.contains("ALLOWED_DOMAINS: Food"))
        XCTAssertTrue(prompt.contains("HARD_FORBIDDEN_DOMAINS: History,Nature"))
        XCTAssertTrue(prompt.contains("TEMP_OVERRIDE_DOMAINS: none"))
        XCTAssertTrue(prompt.contains("ACTIVE_FORBIDDEN_DOMAINS: History,Nature"))
        XCTAssertTrue(prompt.contains("REGION HARD LIMIT"))
    }

    func testFoodieAndHistoryOnlyBlocksNature() {
        let profile = UserProfile(
            id: UUID(),
            name: "B",
            preferences: ["Foodie", "History"],
            budgetRange: 0...1000,
            visitedPOIs: [],
            mbti: nil,
            personaTags: []
        )

        let prompt = builder.buildSystemPrompt(task: .chat, userPrompt: "推荐一下潮州两日游", profile: profile)

        XCTAssertTrue(prompt.contains("ALLOWED_DOMAINS: Food,History"))
        XCTAssertTrue(prompt.contains("HARD_FORBIDDEN_DOMAINS: Nature"))
        XCTAssertTrue(prompt.contains("ACTIVE_FORBIDDEN_DOMAINS: Nature"))
    }

    func testStrongIntentTemporarilyOverridesForbiddenHistoryDomain() {
        let profile = UserProfile(
            id: UUID(),
            name: "C",
            preferences: ["Foodie"],
            budgetRange: 0...1000,
            visitedPOIs: [],
            mbti: nil,
            personaTags: []
        )

        let prompt = builder.buildSystemPrompt(task: .chat, userPrompt: "我就想逛古城，帮我安排", profile: profile)

        XCTAssertTrue(prompt.contains("TEMP_OVERRIDE_DOMAINS: History"))
        XCTAssertTrue(prompt.contains("ACTIVE_FORBIDDEN_DOMAINS: Nature"))
    }

    func testTripContextIsInjectedIntoPrompt() {
        let context = TripPreferenceContext(
            city: "潮州",
            days: 2,
            budgetMax: 1500,
            travelMode: "步行",
            careMode: "携老携幼",
            tags: ["美食", "景点"]
        )
        let prompt = builder.buildSystemPrompt(
            task: .itinerary,
            userPrompt: "帮我安排两日游",
            profile: nil,
            tripContext: context
        )

        XCTAssertTrue(prompt.contains("CITY: 潮州"))
        XCTAssertTrue(prompt.contains("DAYS: 2"))
        XCTAssertTrue(prompt.contains("TRAVEL_MODE: 步行"))
        XCTAssertTrue(prompt.contains("CARE_MODE: 携老携幼"))
        XCTAssertTrue(prompt.contains("TAGS: 美食,景点"))
    }
}
