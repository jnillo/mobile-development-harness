import SwiftUI

@main
struct SpikeApp: App {
    @StateObject private var model = SpikeModel()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
                .onOpenURL { model.remote.handle(url: $0) }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in model.remote.appBecameActive() }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in model.remote.appWillResignActive() }
        }
    }
}
