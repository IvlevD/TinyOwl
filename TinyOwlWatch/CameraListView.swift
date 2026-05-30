import SwiftUI

struct CameraListView: View {
    @EnvironmentObject var watchSession: WatchSession

    var body: some View {
        NavigationStack {
            Group {
                if watchSession.cameras.isEmpty {
                    Text("No cameras.\nAdd cameras in the iPhone app.")
                        .multilineTextAlignment(.center)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .padding()
                } else {
                    List(watchSession.cameras) { camera in
                        NavigationLink {
                            LiveFeedView(camera: camera)
                                .environmentObject(watchSession)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: watchSession.selectedCameraId == camera.id ? "video.fill" : "video")
                                    .foregroundStyle(watchSession.selectedCameraId == camera.id ? .green : .primary)
                                    .frame(width: 18)
                                Text(camera.name)
                                    .font(.system(size: 14))
                            }
                        }
                    }
                }
            }
            .navigationTitle("TinyOwl")
        }
    }
}
