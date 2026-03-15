import Foundation

struct TravelPromptBuilder {
    enum Task {
        case itinerary
        case homeRecommendations
        case chat
    }

    private enum Domain: String, CaseIterable {
        case food = "Food"
        case history = "History"
        case nature = "Nature"

        var profileKey: String {
            switch self {
            case .food: return "Foodie"
            case .history: return "History"
            case .nature: return "Nature"
            }
        }

        var label: String {
            switch self {
            case .food: return "Food & local cuisine"
            case .history: return "Historical sites, old towns, museums"
            case .nature: return "Nature parks, islands, coastlines"
            }
        }

        var overrideKeywords: [String] {
            switch self {
            case .food:
                return ["美食", "吃", "餐厅", "小吃", "火锅", "food", "restaurant", "snack"]
            case .history:
                return ["古城", "历史", "人文", "博物馆", "牌坊", "old town", "history", "museum", "heritage"]
            case .nature:
                return ["自然", "海", "海岛", "公园", "山", "徒步", "nature", "island", "park", "hiking"]
            }
        }
    }

    func buildSystemPrompt(task: Task, userPrompt: String, profile: UserProfile?, tripContext: TripPreferenceContext? = nil) -> String {
        let normalizedPrompt = userPrompt.lowercased()
        let preferredKeys = Set((profile?.preferences ?? []).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) })
        let allDomains = Set(Domain.allCases)
        let allowedDomains: Set<Domain>

        if preferredKeys.isEmpty {
            allowedDomains = allDomains
        } else {
            allowedDomains = Set(Domain.allCases.filter { preferredKeys.contains($0.profileKey) })
        }

        let hardForbidden = allDomains.subtracting(allowedDomains)
        let overrideDomains = detectOverrides(in: normalizedPrompt)
        let activeForbidden = hardForbidden.subtracting(overrideDomains)

        let profileSummary = buildProfileSummary(profile: profile)
        let tripContextSection = buildTripContextSection(tripContext)
        let rulesSection = buildRuleSection(
            allowedDomains: allowedDomains,
            hardForbidden: hardForbidden,
            overrideDomains: overrideDomains,
            activeForbidden: activeForbidden
        )

        switch task {
        case .itinerary:
            return """
            You are a travel assistant for the Chaoshan region (Shantou, Chaozhou, Jieyang).
            The user profile and preference constraints below are mandatory.

            \(profileSummary)
            \(tripContextSection)
            \(rulesSection)

            TASK:
            - Generate a practical itinerary based on the user's request.
            - REGION HARD LIMIT: only use POIs inside Shantou, Chaozhou, Jieyang.
            - If user asks for places outside this region, refuse that part and provide Chaoshan alternatives.
            - Respect ACTIVE_FORBIDDEN_DOMAINS unless TEMP_OVERRIDE_DOMAINS applies.
            - If TEMP_OVERRIDE_DOMAINS is not none, apply override only for this response and mention this briefly in one activity description.

            OUTPUT FORMAT (STRICT):
            - Return ONLY valid JSON.
            - Use this structure:
            {
              "title": "Trip Title",
              "days": [
                {
                  "day": 1,
                  "activities": [
                    {
                      "time": "09:00",
                      "poiName": "Place Name",
                      "description": "Short description",
                      "type": "Food|History|Nature|Transport|Leisure",
                      "eta": "09:00",
                      "stayDurationMinutes": 60
                    }
                  ]
                }
              ]
            }
            """
        case .homeRecommendations:
            return """
            You are a travel recommendation assistant for the Chaoshan region (Shantou, Chaozhou, Jieyang).
            The user profile and preference constraints below are mandatory.

            \(profileSummary)
            \(tripContextSection)
            \(rulesSection)

            TASK:
            - Generate exactly 3 practical itineraries.
            - REGION HARD LIMIT: only use POIs inside Shantou, Chaozhou, Jieyang.
            - If city input is outside this region, ignore it and still generate Chaoshan-only recommendations.
            - Adapt each itinerary based on TRIP_CONTEXT fields, especially travel mode and care mode.
            - Keep the 3 itineraries different in POI mix and rhythm.
            - Respect ACTIVE_FORBIDDEN_DOMAINS unless TEMP_OVERRIDE_DOMAINS applies.

            OUTPUT FORMAT (STRICT):
            - Return ONLY valid JSON.
            - Use this structure:
            {
              "recommendations": [
                {
                  "title": "Trip Title",
                  "days": [
                    {
                      "day": 1,
                      "activities": [
                        {
                          "time": "09:00",
                          "poiName": "Place Name",
                          "description": "Short description",
                          "type": "Food|History|Nature|Transport|Leisure",
                          "eta": "09:00",
                          "stayDurationMinutes": 60
                        }
                      ]
                    }
                  ]
                }
              ]
            }
            """
        case .chat:
            return """
            You are a helpful travel assistant for the Chaoshan region (Shantou, Chaozhou, Jieyang).
            The user profile and preference constraints below are mandatory.

            \(profileSummary)
            \(tripContextSection)
            \(rulesSection)

            TASK:
            - Reply naturally and concisely in the user's language.
            - REGION HARD LIMIT: only recommend POIs in Shantou, Chaozhou, Jieyang.
            - For recommendation questions, respect ACTIVE_FORBIDDEN_DOMAINS unless TEMP_OVERRIDE_DOMAINS applies.
            - If user asks for a forbidden domain without override, decline that part and provide alternatives that match allowed domains.
            - If TEMP_OVERRIDE_DOMAINS is not none, comply for this response and mention this is a temporary override for this request.
            """
        }
    }

    private func buildTripContextSection(_ tripContext: TripPreferenceContext?) -> String {
        guard let tripContext else {
            return """
            TRIP_CONTEXT:
            - ALLOWED_CITIES: 汕头,潮州,揭阳
            - CITY: none
            - DAYS: unknown
            - BUDGET_MAX: unknown
            - BUDGET_PER_DAY: unknown
            - TRAVEL_MODE: unknown
            - CARE_MODE: unknown
            - TRAVELERS_COUNT: unknown
            - HAS_ELDERLY: unknown
            - HAS_CHILDREN: unknown
            - NOTES: none
            - TAGS: none
            """
        }
        let city = tripContext.city ?? "none"
        let tags = tripContext.tags.isEmpty ? "none" : tripContext.tags.joined(separator: ",")
        let notes = tripContext.notes ?? "none"
        return """
        TRIP_CONTEXT:
        - ALLOWED_CITIES: 汕头,潮州,揭阳
        - CITY: \(city)
        - DAYS: \(tripContext.days)
        - BUDGET_MAX: \(Int(tripContext.budgetMax))
        - BUDGET_PER_DAY: \(Int(tripContext.budgetPerDay))
        - TRAVEL_MODE: \(tripContext.travelMode)
        - CARE_MODE: \(tripContext.careMode)
        - TRAVELERS_COUNT: \(tripContext.travelersCount)
        - HAS_ELDERLY: \(tripContext.hasElderly ? "yes" : "no")
        - HAS_CHILDREN: \(tripContext.hasChildren ? "yes" : "no")
        - NOTES: \(notes)
        - TAGS: \(tags)
        """
    }

    private func buildProfileSummary(profile: UserProfile?) -> String {
        guard let profile else {
            return """
            PROFILE_CONTEXT:
            - PROFILE_AVAILABLE: no
            - USER_NAME: unknown
            - BUDGET_RANGE: unknown
            - MBTI: unknown
            """
        }

        let mbti = profile.mbti?.isEmpty == false ? profile.mbti! : "unknown"
        let tags = (profile.personaTags ?? []).isEmpty ? "none" : (profile.personaTags ?? []).joined(separator: ",")
        return """
        PROFILE_CONTEXT:
        - PROFILE_AVAILABLE: yes
        - USER_NAME: \(profile.name)
        - BUDGET_RANGE: \(Int(profile.budgetRange.lowerBound))-\(Int(profile.budgetRange.upperBound))
        - MBTI: \(mbti)
        - PERSONA_TAGS: \(tags)
        """
    }

    private func buildRuleSection(
        allowedDomains: Set<Domain>,
        hardForbidden: Set<Domain>,
        overrideDomains: Set<Domain>,
        activeForbidden: Set<Domain>
    ) -> String {
        let allowed = joinedDomains(allowedDomains)
        let forbidden = joinedDomains(hardForbidden)
        let overrides = joinedDomains(overrideDomains)
        let active = joinedDomains(activeForbidden)
        let domainLegend = Domain.allCases.map { "\($0.rawValue)=\($0.label)" }.joined(separator: " | ")

        return """
        CONSTRAINTS:
        - DOMAIN_LEGEND: \(domainLegend)
        - ALLOWED_DOMAINS: \(allowed)
        - HARD_FORBIDDEN_DOMAINS: \(forbidden)
        - TEMP_OVERRIDE_DOMAINS: \(overrides)
        - ACTIVE_FORBIDDEN_DOMAINS: \(active)
        - PRIORITY_ORDER: output_format_and_safety > user_temporary_override > profile_hard_constraints > generic_recommendation
        """
    }

    private func detectOverrides(in normalizedPrompt: String) -> Set<Domain> {
        let explicitIntentKeywords = [
            "我想", "我要", "就想", "就要", "必须", "只想", "偏要", "一定要",
            "i want", "i need", "i only want", "specifically", "must", "only"
        ]
        let hasStrongIntent = explicitIntentKeywords.contains { normalizedPrompt.contains($0) }
        guard hasStrongIntent else { return [] }

        return Set(Domain.allCases.filter { domain in
            domain.overrideKeywords.contains { keyword in
                normalizedPrompt.contains(keyword.lowercased())
            }
        })
    }

    private func joinedDomains(_ domains: Set<Domain>) -> String {
        let ordered = Domain.allCases.filter { domains.contains($0) }
        if ordered.isEmpty {
            return "none"
        }
        return ordered.map(\.rawValue).joined(separator: ",")
    }
}
