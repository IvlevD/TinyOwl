import SwiftUI

struct ContentView: View {
    @EnvironmentObject var coordinator: StreamCoordinator
    @State private var showingAdd = false
    @State private var editingCamera: Camera?

    var body: some View {
        NavigationStack {
            List {
                ForEach(coordinator.cameras) { camera in
                    CameraRow(camera: camera, isActive: coordinator.activeCamera?.id == camera.id)
                        .contentShape(Rectangle())
                        .onTapGesture { coordinator.selectCamera(camera) }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                coordinator.cameras.removeAll { $0.id == camera.id }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                editingCamera = camera
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.orange)
                        }
                }
            }
            .navigationTitle("TinyOwl")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                }
                ToolbarItem(placement: .topBarLeading) {
                    WatchStatusBadge(reachable: coordinator.watchReachable)
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddCameraView { camera in coordinator.cameras.append(camera) }
            }
            .sheet(item: $editingCamera) { camera in
                AddCameraView(existing: camera) { updated in
                    if let i = coordinator.cameras.firstIndex(where: { $0.id == updated.id }) {
                        coordinator.cameras[i] = updated
                    }
                }
            }
        }
    }
}

struct CameraRow: View {
    let camera: Camera
    let isActive: Bool

    var body: some View {
        HStack {
            Image(systemName: isActive ? "video.fill" : "video")
                .foregroundStyle(isActive ? .green : .secondary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(camera.name).font(.headline)
                Text(camera.rtspURL).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            if isActive {
                Text("Streaming").font(.caption2).foregroundStyle(.green)
            }
        }
    }
}

struct WatchStatusBadge: View {
    let reachable: Bool

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(reachable ? Color.green : Color.secondary.opacity(0.4))
                .frame(width: 8, height: 8)
            Text(reachable ? "Watch" : "No Watch")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
