import SwiftUI
import Combine

struct TripPlanScenarioView: View {
    @EnvironmentObject private var routeStore: RoutePlanStore
    @EnvironmentObject private var tripPreferenceStore: TripPreferenceStore
    @Environment(\.dismiss) private var dismiss

    @State private var destination: String = ""
    @State private var travelersCount: Int = 1
    @State private var budgetPerDay: Double = 2000
    @State private var budgetText: String = "2000"
    @State private var hasElderly: Bool = false
    @State private var hasChildren: Bool = false
    @State private var notes: String = ""

    @State private var isGenerating: Bool = false
    @State private var errorMessage: String?
    @State private var recommendations: [Itinerary] = []
    @State private var recommendationCancellable: AnyCancellable?

    private var canGenerate: Bool {
        !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                scenarioFormSection
                generateActionSection
                recommendationSection
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom, 28)
        }
        .navigationTitle("旅程方案")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: budgetPerDay) { _, newValue in
            let normalized = String(Int(newValue.rounded()))
            if budgetText != normalized {
                budgetText = normalized
            }
        }
        .onChange(of: budgetText) { _, newValue in
            syncBudget(from: newValue)
        }
        .onDisappear {
            recommendationCancellable?.cancel()
        }
    }

    private var scenarioFormSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("调整可变方案")
                .font(.headline)
                .foregroundStyle(.primary)

            VStack(alignment: .leading, spacing: 8) {
                Text("出行目的地")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                TextField("请输入目的地", text: $destination)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.done)
                if !canGenerate {
                    Text("请先填写出行目的地")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("出行人数")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                Picker("出行人数", selection: $travelersCount) {
                    ForEach(1...5, id: \.self) { count in
                        Text("\(count)人").tag(count)
                    }
                }
                .pickerStyle(.segmented)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("出行预算（0-10000/天）")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                HStack(spacing: 10) {
                    Text("¥")
                        .foregroundStyle(.secondary)
                    TextField("0", text: $budgetText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    Text("/天")
                        .foregroundStyle(.secondary)
                }
                Slider(value: $budgetPerDay, in: 0...10_000, step: 100)
                HStack {
                    Text("0")
                    Spacer()
                    Text("10000")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("其他情况")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                Toggle("有老人", isOn: $hasElderly)
                Toggle("有小孩", isOn: $hasChildren)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("备注")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $notes)
                        .frame(minHeight: 96)
                    if notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("例如：偏好看海、少走路、想多安排休息点")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                            .padding(.leading, 5)
                            .allowsHitTesting(false)
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color("GlassFill"))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color("GlassStroke"), lineWidth: 1)
                )
            }
        }
        .padding()
        .background(glassBackground(cornerRadius: 20))
    }

    private var generateActionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                generateRecommendations()
            } label: {
                HStack(spacing: 8) {
                    if isGenerating {
                        ProgressView()
                            .tint(.primary)
                    }
                    Text(isGenerating ? "生成中..." : "生成推荐")
                        .font(.headline)
                }
                .foregroundStyle(.primary)
                .padding(.vertical, 10)
                .frame(minHeight: 44)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color("GlassFill"))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color("GlassStroke"), lineWidth: 1)
                )
            }
            .disabled(!canGenerate || isGenerating)

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    @ViewBuilder
    private var recommendationSection: some View {
        if !recommendations.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("推荐路径（3 选 1）")
                    .font(.headline)
                    .foregroundStyle(.primary)

                ForEach(Array(recommendations.enumerated()), id: \.offset) { index, itinerary in
                    RecommendationCard(
                        index: index + 1,
                        itinerary: itinerary,
                        onApply: {
                            apply(itinerary: itinerary)
                        }
                    )
                }
            }
        }
    }

    private func syncBudget(from rawText: String) {
        let digits = rawText.filter { $0.isNumber }
        if digits != rawText {
            budgetText = digits
            return
        }

        guard !digits.isEmpty else {
            budgetPerDay = 0
            return
        }

        let inputValue = Int(digits) ?? 0
        let clamped = min(10_000, max(0, inputValue))
        let normalized = String(clamped)
        if normalized != digits {
            budgetText = normalized
        }

        let value = Double(clamped)
        if abs(budgetPerDay - value) > 0.001 {
            budgetPerDay = value
        }
    }

    private func generateRecommendations() {
        guard canGenerate, !isGenerating else { return }
        recommendationCancellable?.cancel()
        isGenerating = true
        errorMessage = nil
        recommendations = []

        let city = destination.trimmingCharacters(in: .whitespacesAndNewlines)
        let careMode = hasElderly || hasChildren ? "携老携幼" : "默认"
        AmapManager.shared.setPreferredCity(city)

        let context = TripPreferenceContext(
            city: city,
            days: 1,
            budgetMax: budgetPerDay,
            travelMode: tripPreferenceStore.travelMode,
            careMode: careMode,
            tags: tripPreferenceStore.tags,
            travelersCount: travelersCount,
            budgetPerDay: budgetPerDay,
            hasElderly: hasElderly,
            hasChildren: hasChildren,
            notes: notes
        )

        recommendationCancellable = AIService.shared.generateHomeRecommendations(context: context)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                isGenerating = false
                if case let .failure(error) = completion {
                    errorMessage = error.localizedDescription
                }
            } receiveValue: { items in
                let candidates = Array(items.prefix(3))
                if candidates.isEmpty {
                    errorMessage = "暂无可用推荐，请稍后重试。"
                } else {
                    recommendations = candidates
                }
            }
    }

    private func apply(itinerary: Itinerary) {
        applyRoutePreferencesToStore()
        routeStore.applyItineraryAndJump(itinerary)
        dismiss()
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

        if hasElderly || hasChildren {
            routeStore.setCareMode("携老携幼")
        } else {
            routeStore.setCareMode("默认")
        }
    }

    private func glassBackground(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color("GlassFill"))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color("GlassStroke"), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)
    }
}

private struct RecommendationCard: View {
    let index: Int
    let itinerary: Itinerary
    let onApply: () -> Void

    private var highlights: [String] {
        itinerary.days
            .sorted { $0.day < $1.day }
            .flatMap { $0.activities }
            .prefix(3)
            .map { $0.poiName }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("方案 \(index)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color("BrandPrimary"))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color("BrandPrimary").opacity(0.2))
                    )
                Spacer()
                Text("\(itinerary.days.count) 天")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(itinerary.title)
                .font(.headline)
                .foregroundStyle(.primary)

            if !highlights.isEmpty {
                Text(highlights.joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Button("应用到地图") {
                onApply()
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(.primary)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color("GlassFill"))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color("GlassStroke"), lineWidth: 1)
            )
            .frame(minHeight: 44)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("GlassFill"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color("GlassStroke"), lineWidth: 1)
        )
    }
}
