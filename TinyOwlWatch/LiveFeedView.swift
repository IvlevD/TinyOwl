import SwiftUI
import CoreGraphics
import ImageIO

struct LiveFeedView: View {
    let camera: Camera
    @EnvironmentObject var watchSession: WatchSession

    private var frameImage: Image? {
        guard let data = watchSession.currentFrameData,
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        return Image(cgImage, scale: 1.0, orientation: .up, label: Text("Camera feed"))
    }

    var body: some View {
        VStack(spacing: 4) {
            if let image = frameImage {
                image
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 5))
            } else {
                RoundedRectangle(cornerRadius: 5)
                    .fill(.secondary.opacity(0.15))
                    .aspectRatio(4 / 3, contentMode: .fit)
                    .overlay {
                        VStack(spacing: 6) {
                            ProgressView()
                            Text("Connecting...")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                        }
                    }
            }

            if let updated = watchSession.lastUpdate {
                Text(updated, style: .time)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(camera.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { watchSession.selectCamera(camera) }
    }
}
