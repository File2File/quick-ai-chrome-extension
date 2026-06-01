import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: FastingStore

    var body: some View {
        NavigationStack {
            Group {
                if store.history.isEmpty {
                    ContentUnavailableView(
                        "No fasts yet",
                        systemImage: "calendar.badge.clock",
                        description: Text("Your completed fasts will appear here.")
                    )
                } else {
                    List {
                        ForEach(store.history) { session in
                            HistoryRow(session: session)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                if !store.history.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("Clear All", role: .destructive) {
                                store.clearHistory()
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        offsets.map { store.history[$0] }.forEach(store.deleteHistory)
    }
}

private struct HistoryRow: View {
    let session: FastingSession

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: session.reachedGoal() ? "checkmark.seal.fill" : "xmark.seal")
                .font(.title2)
                .foregroundStyle(session.reachedGoal() ? .green : .secondary)

            VStack(alignment: .leading, spacing: 3) {
                Text(TimeFormatting.compact(session.elapsed()))
                    .font(.headline)
                Text("\(session.protocolName) • \(TimeFormatting.dateTime.string(from: session.startDate))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(Int(session.progress() * 100))%")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(session.reachedGoal() ? .green : .orange)
        }
        .padding(.vertical, 4)
    }
}
