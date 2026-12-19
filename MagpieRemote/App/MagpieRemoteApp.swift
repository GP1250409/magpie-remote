import SwiftUI

@main
struct MagpieRemoteApp: App {
    @StateObject private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appModel)
                .environmentObject(ConnectionStore.shared)
        }
    }
}