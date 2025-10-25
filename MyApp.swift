import SwiftUI

@MainActor
final class AppState: ObservableObject {
    // MARK: - Shared State
    @Published var transcript: String = ""            // ← fixes 'no dynamic member transcript'
    @Published var result: EnhanceResponse? = nil     // ← fixes 'no dynamic member result'
    
    // MARK: - Tab Navigation
    enum Tab { case home, main, settings }
    @Published var selectedTab: Tab = .home
    
    // MARK: - Settings
    /// All possible extractable sections Gemini can generate.
    let allCustomOptions: [String] = [
        "Deadlines", "Owners", "Risks", "Decisions",
        "Dependencies", "Blockers", "Followups", "Open Questions"
    ]
    
    /// User-selected sections to show on Main page.
    @Published var enabledCustomKeys: Set<String> = [
        "Deadlines", "Owners", "Risks"
    ]
}
