import SwiftUI

struct ItineraryCard: View {
    let itinerary: Itinerary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundColor(.yellow.opacity(0.9))
                Text(itinerary.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 14)
            .padding(.bottom, 10)
            
            VStack(alignment: .leading, spacing: 16) {
                ForEach(itinerary.days) { day in
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Day \(day.day)")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                            .padding(.bottom, 4)
                        
                        ForEach(day.activities) { activity in
                            HStack(alignment: .top, spacing: 12) {
                                Text(activity.time)
                                    .font(.caption)
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                                    .frame(width: 40, alignment: .leading)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(activity.poiName)
                                        .font(.callout)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.primary)
                                    Text(activity.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: icon(for: activity.type))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .padding(.bottom, 8)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color("GlassFill"))
            )
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color("GlassStroke"), lineWidth: 1)
        )
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("GlassFill"))
        )
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
    }
    
    func icon(for type: String) -> String {
        switch type.lowercased() {
        case "food": return "fork.knife"
        case "history": return "building.columns.fill"
        case "nature": return "leaf.fill"
        case "transport": return "tram.fill"
        default: return "mappin.circle.fill"
        }
    }
}
