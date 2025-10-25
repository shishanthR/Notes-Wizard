import SwiftUI

@main
struct MinutesAIApp: App {
    @StateObject private var app = AppState()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
        }
    }
}
