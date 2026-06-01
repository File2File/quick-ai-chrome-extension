import SwiftUI

struct TimerView: View {
    @EnvironmentObject private var store: FastingStore
    @State private var now = Date()
    @State private var showProtocolPicker = false
    @State private var showEditStart = false

    // Drives the live ticking timer once per second.
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var elapsed: TimeInterval { store.activeSession?.elapsed(asOf: now) ?? 0 }
    private var goal: TimeInterval { store.activeSession?.goalDuration ?? store.selectedProtocol.fastingDuration }
    private var progress: Double { store.activeSession?.progress(asOf: now) ?? 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    protocolBanner

                    RingProgressView(progress: progress,
                                     elapsed: elapsed,
                                     goal: goal,
                                     isFasting: store.isFasting)
                        .frame(height: 320)

                    if let session = store.activeSession {
                        windowSummary(for: session)
                        stageCard
                    }

                    actionButton
                }
                .padding()
            }
            .navigationTitle("Interval Fasting")
            .onReceive(ticker) { now = $0 }
            .sheet(isPresented: $showProtocolPicker) {
                ProtocolPickerView()
            }
            .sheet(isPresented: $showEditStart) {
                if let session = store.activeSession {
                    EditStartView(start: session.startDate) { newStart in
                        store.adjustStart(to: newStart)
                    }
                }
            }
        }
    }

    private var protocolBanner: some View {
        Button {
            showProtocolPicker = true
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.selectedProtocol.name)
                        .font(.headline)
                    Text(store.selectedProtocol.shortDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if !store.isFasting {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(store.isFasting)
    }

    private func windowSummary(for session: FastingSession) -> some View {
        HStack {
            labeledTime(title: "Started", date: session.startDate, icon: "play.circle")
            Spacer()
            Button {
                showEditStart = true
            } label: {
                Image(systemName: "pencil.circle")
                    .font(.title3)
                    .foregroundStyle(.orange)
            }
            Spacer()
            labeledTime(title: "Goal", date: session.goalDate, icon: "flag.checkered")
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func labeledTime(title: String, date: Date, icon: String) -> some View {
        VStack(spacing: 4) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(TimeFormatting.time.string(from: date))
                .font(.subheadline.weight(.semibold))
        }
    }

    private var stageCard: some View {
        let hours = elapsed / 3600
        let stages = FastingStage.current(forHours: hours)
        return VStack(alignment: .leading, spacing: 10) {
            Label(stages.current.title, systemImage: stages.current.symbol)
                .font(.headline)
                .foregroundStyle(.orange)
            Text(stages.current.detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if let next = stages.next {
                let hoursAway = max(0, next.startHour - hours)
                Text("Next: \(next.title) in \(TimeFormatting.compact(hoursAway * 3600))")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var actionButton: some View {
        Button {
            withAnimation {
                if store.isFasting {
                    store.endFast()
                } else {
                    store.startFast()
                }
            }
        } label: {
            Text(store.isFasting ? "End Fast" : "Start Fast")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .tint(store.isFasting ? .red : .orange)
    }
}
