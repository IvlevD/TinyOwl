import Combine
import Foundation
import WatchConnectivity

class StreamCoordinator: NSObject, ObservableObject {
    @Published var cameras: [Camera] = [] {
        didSet { saveCameras(); pushCameraList() }
    }
    @Published var activeCamera: Camera?
    @Published var watchReachable = false

    private let capture = RTSPFrameCapture()
    private let session = WCSession.default

    override init() {
        super.init()
        loadCameras()
        if WCSession.isSupported() {
            session.delegate = self
            session.activate()
        }
        capture.onFrame = { [weak self] data in
            self?.sendFrame(data)
        }
    }

    func selectCamera(_ camera: Camera) {
        activeCamera = camera
        guard let url = URL(string: camera.rtspURL) else { return }
        capture.start(url: url)
    }

    func stopCapture() {
        capture.stop()
        activeCamera = nil
    }

    // MARK: - Persistence

    private func loadCameras() {
        guard let data = UserDefaults.standard.data(forKey: "cameras"),
              let decoded = try? JSONDecoder().decode([Camera].self, from: data) else { return }
        cameras = decoded
    }

    private func saveCameras() {
        guard let data = try? JSONEncoder().encode(cameras) else { return }
        UserDefaults.standard.set(data, forKey: "cameras")
    }

    // MARK: - WatchConnectivity

    private func pushCameraList() {
        guard session.activationState == .activated else { return }
        guard let data = try? JSONEncoder().encode(cameras) else { return }
        try? session.updateApplicationContext(["cameras": data])
    }

    private func sendFrame(_ jpeg: Data) {
        guard session.isReachable else { return }
        session.sendMessage(["frame": jpeg], replyHandler: nil, errorHandler: nil)
    }
}

extension StreamCoordinator: WCSessionDelegate {
    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let idString = message["selectCamera"] as? String,
           let id = UUID(uuidString: idString),
           let camera = cameras.first(where: { $0.id == id }) {
            DispatchQueue.main.async { self.selectCamera(camera) }
        }
    }

    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.watchReachable = session.isReachable
            if state == .activated { self.pushCameraList() }
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async { self.watchReachable = session.isReachable }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
}
