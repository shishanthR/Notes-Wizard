import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var app: AppState
    @StateObject private var speech = SpeechService()
    @StateObject private var audio  = AudioRecorderService()
    
    @State private var isEnhancing = false
    @State private var stageText   = ""
    @State private var isPaused    = false   // UI hint for the bottom bar
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                SectionCard(title: "Recorder") {
                    VStack(spacing: 12) {
                        
                        // RECORD — only starts; never toggles off on second tap
                        PulsingRecordButton(isRecording: audio.isRecording || speech.isRecording || speech.isPaused) {
                            startRecordingIfNeeded()
                        }
                        .disabled(audio.isRecording || speech.isRecording || speech.isPaused) // prevent double starts
                        .accessibilityHint("Starts recording and live transcription")
                        
                        // Live transcript
                        SectionCard(title: "Live Transcript") {
                            Text(app.transcript.isEmpty ? "—" : app.transcript)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .frame(minHeight: 110, alignment: .topLeading)
                                .textSelection(.enabled)
                        }
                    }
                }
            }
            .padding()
        }
        
        // Bottom controls
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                
                // Pause / Resume available only while recording or paused
                Button { Task { await resumeOrPauseTapped() } } label: {
                    Label(speech.isPaused ? "Resume" : "Pause",
                          systemImage: speech.isPaused ? "play.circle" : "pause.circle")
                }
                .buttonStyle(CoffeeSecondaryButton())
                .disabled(!(speech.isRecording || speech.isPaused))
                
                // Stop enabled while recording or paused
                Button { stopTapped() } label: {
                    Label("Stop", systemImage: "stop.circle")
                }
                .buttonStyle(CoffeeSecondaryButton())
                .disabled(!(speech.isRecording || speech.isPaused))
                
                // Generate enabled if we have any text
                Button { Task { await generate() } } label: {
                    Label("Generate", systemImage: "sparkles")
                }
                .buttonStyle(CoffeePrimaryButton())
                .disabled(app.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.bar)
        }
        
        // Reflect live transcript into AppState (iOS 17 two-parameter form)
        .onChange(of: speech.transcript) { _, newValue in
            app.transcript = newValue
        }
        
        // Ask permissions once when view appears (non-blocking)
        .task {
            _ = await audio.requestMicrophonePermission()
            _ = await speech.requestSpeechPermission()
        }
        
        .overlay {
            if isEnhancing {
                LoadingOverlay(title: stageText.isEmpty ? "Working…" : stageText)
            }
        }
        .navigationTitle("Notes Wizard")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Control handlers
    
    /// Record button at the top should only start a **new** session
    /// (never toggles, and always resets the transcript).
    private func startRecordingIfNeeded() {
        Task { @MainActor in
            // Only allow when fully stopped (not recording or paused)
            guard !audio.isRecording && !speech.isRecording && !speech.isPaused else { return }
            
            let micOK = await audio.requestMicrophonePermission()
            let spOK  = await speech.requestSpeechPermission()
            guard micOK && spOK else { return }
            
            do {
                try audio.start()
                try await speech.start(resetTranscript: true)    // ⬅️ clear, then start
            } catch {
                print("Start error:", error)
            }
        }
    }
    
    /// Pause or resume without clearing the transcript.
    private func resumeOrPauseTapped() async {
        if speech.isPaused {
            // RESUME (keep text)
            let micOK = await audio.requestMicrophonePermission()
            let spOK  = await speech.requestSpeechPermission()
            guard micOK && spOK else { return }
            do {
                try audio.resume()
                try speech.resume()    // non-async; no await
            } catch {
                print("Resume error:", error)
            }
        } else {
            // PAUSE (keep text)
            audio.pause()
            speech.pause()
        }
    }
    
    /// STOP should **not** wipe the text.
    /// After Stop, only Record (new session) or Generate should be available.
    private func stopTapped() {
        audio.stop()
        speech.stop(clear: false)      // <-- keep transcript so the user can Generate
    }
    // MARK: - Enhance with Gemini
    
    private func generate() async {
        let text = app.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        isEnhancing = true
        stageText = "Contacting Gemini…"
        
        do {
            // Ask the Worker to extract ALL sections; UI decides what to show.
            let r = try await AppEnhancer.shared.enhance(
                transcript: text,
                customKeys: app.allCustomOptions
            )
            app.result = r
            app.selectedTab = .main
            Haptics.success()
        } catch {
            stageText = "Error: \(error.localizedDescription)"
            Haptics.error()
        }
        
        isEnhancing = false
    }
}
