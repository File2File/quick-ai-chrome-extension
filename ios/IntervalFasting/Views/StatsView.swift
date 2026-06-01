import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: FastingStore

    private var columns: [GridItem] {
        [GridItem(.flexible()), GridItem(.flexible())]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    StatCard(title: "Current Streak",
                             value: "\(store.currentStreak)",
                             unit: store.currentStreak == 1 ? "day" : "days",
                             icon: "flame.fill",
                             tint: .orange)
                    StatCard(title: "Completed Fasts",
                             value: "\(store.totalCompletedFasts)",
                             unit: "goals hit",
                             icon: "checkmark.seal.fill",
                             tint: .green)
                    StatCard(title: "Longest Fast",
                             value: TimeFormatting.compact(store.longestFast),
                             unit: "",
                             icon: "trophy.fill",
                             tint: .yellow)
                    StatCard(title: "Average Fast",
                             value: TimeFormatting.compact(store.averageFastDuration),
                             unit: "",
                             icon: "chart.line.uptrend.xyaxis",
                             tint: .blue)
                }
                .padding()

                if store.history.isEmpty {
                    ContentUnavailableView(
                        "Track your first fast",
                        systemImage: "chart.bar.fill",
                        description: Text("Stats build up as you complete fasts.")
                    )
                    .padding(.top, 40)
                }
            }
            .navigationTitle("Stats")
        }
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
            if !unit.isEmpty {
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
    }
}
