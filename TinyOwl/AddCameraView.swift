import SwiftUI

struct AddCameraView: View {
    let existing: Camera?
    let onSave: (Camera) -> Void

    @State private var name: String
    @State private var rtspURL: String
    @Environment(\.dismiss) private var dismiss

    init(existing: Camera? = nil, onSave: @escaping (Camera) -> Void) {
        self.existing = existing
        self.onSave = onSave
        _name = State(initialValue: existing?.name ?? "")
        _rtspURL = State(initialValue: existing?.rtspURL ?? "rtsp://")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Camera Details") {
                    TextField("Name", text: $name)
                    TextField("RTSP URL", text: $rtspURL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                }
                Section {
                    Text("Example: rtsp://192.168.1.100/live")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(existing == nil ? "Add Camera" : "Edit Camera")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(Camera(id: existing?.id ?? UUID(), name: name, rtspURL: rtspURL))
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || rtspURL.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
