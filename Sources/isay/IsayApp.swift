import SwiftUI

@main
struct IsayApp: App {
    @StateObject private var model = IsayModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
        }
    }
}
