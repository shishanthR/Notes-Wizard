import SwiftUI

struct RootView: View {
    @EnvironmentObject private var app: AppState
    
    var body: some View {
        TabView(selection: $app.selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "mic.circle.fill") }
                .tag(AppState.Tab.home)
            
            MainView()
                .tabItem { Label("Main", systemImage: "list.bullet.rectangle") }
                .tag(AppState.Tab.main)
            
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(AppState.Tab.settings)
        }
        .tint(Theme.accent)
    }
}
