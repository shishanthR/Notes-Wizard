import Foundation
import AVFoundation

@MainActor
final class AudioRecorderService: ObservableObject {
    @Published private(set) var isRecording = false
    
    private let session = AVAudioSession.sharedInstance()
    
    // MARK: - Permission
    func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { cont in
            if #available(iOS 17.0, *) {
                AVAudioApplication.requestRecordPermission { ok in
                    cont.resume(returning: ok)
                }
            } else {
                session.requestRecordPermission { ok in
                    cont.resume(returning: ok)
                }
            }
        }
    }
    
    // MARK: - Start (no AVAudioEngine here)
    func start() throws {
        // Configure session to allow SpeechService’s engine to run
        try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
        try session.setActive(true)
        isRecording = true
    }
    
    // MARK: - Pause (flag + keep session active so resume is instant)
    func pause() {
        guard isRecording else { return }
        isRecording = false
        // Do not deactivate session here — SpeechService pauses its engine
    }
    
    // MARK: - Resume (flag only; SpeechService restarts its engine)
    func resume() throws {
        guard !isRecording else { return }
        // session is still active; nothing else to do
        isRecording = true
    }
    
    // MARK: - Stop (release session but KEEP user text)
    func stop() {
        isRecording = false
        // Deactivate the session; SpeechService.stop(clear:) will stop its engine
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
    }
}
