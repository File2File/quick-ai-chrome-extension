import SwiftUI

/// Sheet that lets the user correct the start time of an in-progress fast.
struct EditStartView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date: Date
    let onSave: (Date) -> Void

    init(start: Date, onSave: @escaping (Date) -> Void) {
        _date = State(initialValue: start)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Fast started",
                           selection: $date,
                           in: ...Date(),
                           displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.graphical)
                    .tint(.orange)
            }
            .navigationTitle("Edit Start Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(date)
                        dismiss()
                    }
                }
            }
        }
    }
}
