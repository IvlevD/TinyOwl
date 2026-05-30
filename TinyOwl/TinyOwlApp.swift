import SwiftUI

@main
struct TinyOwlApp: App {
    @StateObject private var coordinator = StreamCoordinator()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(coordinator)
        }
    }
}
