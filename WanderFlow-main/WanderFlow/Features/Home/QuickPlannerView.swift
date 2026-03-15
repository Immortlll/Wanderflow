import SwiftUI

struct QuickPlannerView: View {
    @Binding var city: String
    @Binding var days: Int
    @Binding var budgetMax: Double
    @Binding var travelMode: String
    @Binding var careMode: String
    @Binding var selectedTags: [String]
    var onGenerate: () -> Void
    
    private let tags = ["美食", "商场", "景点", "住宿"]
    private let modes = ["自驾", "打车", "公交", "步行"]
    private let careModes = ["默认", "携老携幼", "个人快节奏", "出差", "时差适应", "特种兵"]
    
    var body: some View {
        VStack(spacing: 12) {
            Picker(selection: travelModeIndexBinding, label: Text("出行")) {
                ForEach(0..<modes.count, id: \.self) { i in
                    Text(modes[i]).tag(i)
                }
            }
            .pickerStyle(.segmented)
            
            Picker(selection: careModeIndexBinding, label: Text("人文关怀")) {
                ForEach(0..<careModes.count, id: \.self) { i in
                    Text(careModes[i]).tag(i)
                }
            }
            .pickerStyle(.segmented)
            
            HStack(spacing: 8) {
                ForEach(tags, id: \.self) { t in
                    TagChip(title: t, isOn: selectedTags.contains(t)) {
                        toggleTag(t)
                    }
                }
            }
            
            HStack(spacing: 12) {
                TextField("目的地（可留空）", text: $city)
                    .textFieldStyle(.roundedBorder)
                Stepper("\(days) 天", value: $days, in: 1...10)
                    .labelsHidden()
            }
            
            VStack {
                HStack {
                    Text("预算上限")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.9))
                    Spacer()
                    Text("¥\(Int(budgetMax))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                }
                Slider(value: $budgetMax, in: 200...10000, step: 100)
            }
            
            ProgressView(value: progressValue)
                .tint(.white)
            
            Button {
                onGenerate()
            } label: {
                Text("生成推荐")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.liquidBlue.opacity(0.85))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.white.opacity(0.25), lineWidth: 1)
                    )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.2), radius: 14, x: 0, y: 8)
    }
    
    private var progressValue: Double {
        var v = 0.0
        if !city.isEmpty { v += 0.2 }
        if days > 0 { v += 0.2 }
        if !selectedTags.isEmpty { v += 0.4 }
        v += 0.2
        return min(v, 1.0)
    }

    private var travelModeIndexBinding: Binding<Int> {
        Binding(
            get: { modes.firstIndex(of: travelMode) ?? 0 },
            set: { idx in
                guard modes.indices.contains(idx) else { return }
                travelMode = modes[idx]
            }
        )
    }

    private var careModeIndexBinding: Binding<Int> {
        Binding(
            get: { careModes.firstIndex(of: careMode) ?? 0 },
            set: { idx in
                guard careModes.indices.contains(idx) else { return }
                careMode = careModes[idx]
            }
        )
    }

    private func toggleTag(_ tag: String) {
        var set = Set(selectedTags)
        if set.contains(tag) {
            set.remove(tag)
        } else {
            set.insert(tag)
        }
        selectedTags = tags.filter { set.contains($0) }
    }
}

private struct TagChip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(isOn ? .black : .white.opacity(0.9))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isOn ? Color.white.opacity(0.9) : Color.white.opacity(0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(isOn ? 0.18 : 0.12), lineWidth: 1)
                )
        }
    }
}
