import SwiftUI

@main
struct IntervalFastingApp: App {
    @StateObject private var store = FastingStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: FastingStore

    var body: some View {
        TabView {
            TimerView()
                .tabItem { Label("Timer", systemImage: "timer") }

            HistoryView()
                .tabItem { Label("History", systemImage: "calendar") }

            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
        }
        .tint(.orange)
        .task {
            await NotificationManager().requestAuthorization()
        }
    }
}
