import AVFoundation
import UIKit
import CoreImage

class RTSPFrameCapture {
    var onFrame: ((Data) -> Void)?

    private var player: AVPlayer?
    private var videoOutput: AVPlayerItemVideoOutput?
    private var timer: Timer?
    private let ciContext = CIContext()

    func start(url: URL) {
        stop()
        let output = AVPlayerItemVideoOutput(pixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ])
        let item = AVPlayerItem(url: url)
        item.add(output)
        videoOutput = output
        player = AVPlayer(playerItem: item)
        player?.play()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.grabFrame()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        player?.pause()
        player = nil
        videoOutput = nil
    }

    private func grabFrame() {
        guard let output = videoOutput else { return }
        let time = output.itemTime(forHostTime: CACurrentMediaTime())
        guard output.hasNewPixelBuffer(forItemTime: time),
              let buffer = output.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil) else { return }

        let ciImage = CIImage(cvPixelBuffer: buffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }

        // Scale to fit watch screen (4:3, ~200px wide keeps JPEG small)
        let targetSize = CGSize(width: 208, height: 156)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let scaled = renderer.image { _ in
            UIImage(cgImage: cgImage).draw(in: CGRect(origin: .zero, size: targetSize))
        }

        guard let jpeg = scaled.jpegData(compressionQuality: 0.65) else { return }
        onFrame?(jpeg)
    }
}
