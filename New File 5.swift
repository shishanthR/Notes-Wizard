import AVFoundation
import Speech
import SwiftUI

@MainActor
final class SpeechService: ObservableObject {
    @Published private(set) var transcript: String = ""
    @Published private(set) var isRecording = false
    @Published private(set) var isPaused = false
    
    private let audioEngine = AVAudioEngine()
    private let recognizer  = SFSpeechRecognizer()
    // ADD
    private var recognitionTask: SFSpeechRecognitionTask?
    private var request     = SFSpeechAudioBufferRecognitionRequest()
    private var task: SFSpeechRecognitionTask?
    
    // Permission
    func requestSpeechPermission() async -> Bool {
        await withCheckedContinuation { cont in
            SFSpeechRecognizer.requestAuthorization { status in
                cont.resume(returning: status == .authorized)
            }
        }
    }
    
    // Start recognition. Only reset when explicitly requested.
    func start(resetTranscript: Bool) async throws {
        if resetTranscript { transcript = "" }
        
        // CANCEL any leftover recognition before starting fresh
        recognitionTask?.cancel()
        recognitionTask = nil
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        isPaused = false
        
        let inputNode = audioEngine.inputNode
        let format    = inputNode.outputFormat(forBus: 0)
        
        request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, _ in
            self?.request.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        isRecording = true
        
        task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let t = result?.bestTranscription.formattedString {
                // Append intelligently; don’t clear here
                self.transcript = t
            }
            if error != nil || (result?.isFinal ?? false) {
                // end of task
            }
        }
    }
    
    // Pause: stop engine but keep the session alive and keep text.
    func pause() {
        guard isRecording else { return }
        audioEngine.pause()
        isRecording = false
        isPaused = true
    }
    
    // Resume: restart engine, keep text.
    func resume() throws {
        guard isPaused else { return }
        try audioEngine.start()
        isRecording = true
        isPaused = false
    }
    
    // Stop capture. Clear text only if caller asks.
    @MainActor
    func stop(clear: Bool = false) {
        // CANCEL current recognition
        recognitionTask?.cancel()        // KEEP / ADD
        recognitionTask = nil            // KEEP / ADD
        
        // Stop the engine and remove tap
        if audioEngine.isRunning {       // KEEP / ADD
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        
        isRecording = false
        isPaused = false
        
        if clear {                       // ← ONLY clear when explicitly asked
            transcript = ""
        }
    }
}
