import Combine
import Foundation
import WatchConnectivity

class WatchSession: NSObject, ObservableObject, WCSessionDelegate {
    @Published var cameras: [Camera] = []
    @Published var currentFrameData: Data?
    @Published var lastUpdate: Date?
    @Published var selectedCameraId: UUID?

    private let session = WCSession.default

    override init() {
        super.init()
        session.delegate = self
        session.activate()
    }

    func selectCamera(_ camera: Camera) {
        selectedCameraId = camera.id
        currentFrameData = nil
        lastUpdate = nil
        session.sendMessage(["selectCamera": camera.id.uuidString], replyHandler: nil, errorHandler: nil)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let data = message["cameras"] as? Data,
           let decoded = try? JSONDecoder().decode([Camera].self, from: data) {
            DispatchQueue.main.async { self.cameras = decoded }
        }
        if let jpeg = message["frame"] as? Data {
            DispatchQueue.main.async {
                self.currentFrameData = jpeg
                self.lastUpdate = Date()
            }
        }
    }

    func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
        if let data = context["cameras"] as? Data,
           let decoded = try? JSONDecoder().decode([Camera].self, from: data) {
            DispatchQueue.main.async { self.cameras = decoded }
        }
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
}
