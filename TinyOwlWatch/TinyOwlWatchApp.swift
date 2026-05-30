import SwiftUI

@main
struct TinyOwlWatchApp: App {
    @StateObject private var watchSession = WatchSession()

    var body: some Scene {
        WindowGroup {
            CameraListView()
                .environmentObject(watchSession)
        }
    }
}
