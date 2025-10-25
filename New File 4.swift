import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var app: AppState
    
    var body: some View {
        Form {
            // MARK: - Note Organization Options
            Section(header: Text("Organize more from notes")) {
                ForEach(app.allCustomOptions, id: \.self) { key in
                    Toggle(isOn: Binding(
                        get: { app.enabledCustomKeys.contains(key) },
                        set: { isOn in
                            if isOn {
                                app.enabledCustomKeys.insert(key)
                            } else {
                                app.enabledCustomKeys.remove(key)
                            }
                        }
                    )) {
                        Text(key)
                    }
                }
                
                Text("Selections appear as extra sections on Main and are sent to Gemini when you tap Generate.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            
            // MARK: - Account / Misc
            Section(header: Text("Account")) {
                Button("Sign in with Apple ID") {}
                Button("Sign in with Google") {}
                Button("Use phone number") {}
            }
            
            Section(header: Text("About")) {
                Text("Version 1.0 • Notes Wizard")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(SandBackground())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}
