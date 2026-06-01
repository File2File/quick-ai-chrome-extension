import SwiftUI

struct ProtocolPickerView: View {
    @EnvironmentObject private var store: FastingStore
    @Environment(\.dismiss) private var dismiss
    @State private var customHours: Double = 16

    var body: some View {
        NavigationStack {
            List {
                Section("Presets") {
                    ForEach(FastingProtocol.presets) { item in
                        row(for: item)
                    }
                }

                Section("Custom") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Fasting window")
                            Spacer()
                            Text("\(Int(customHours))h")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $customHours, in: 12...23, step: 1)
                            .tint(.orange)
                        Button("Use custom \(Int(customHours)):\(24 - Int(customHours))") {
                            store.selectedProtocol = .custom(hours: customHours)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Choose a Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func row(for item: FastingProtocol) -> some View {
        Button {
            store.selectedProtocol = item
            dismiss()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name).font(.headline)
                    Text(item.shortDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if item.name == store.selectedProtocol.name {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.orange)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
