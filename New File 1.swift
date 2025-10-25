// ServicesAdapter.swift
import Foundation

/// Facade used by the UI.
@MainActor
final class AppEnhancer {
    static let shared = AppEnhancer()
    private init() {}
    
    enum AppEnhancerError: LocalizedError {
        case emptyTranscript
        var errorDescription: String? {
            switch self {
            case .emptyTranscript: return "Transcript is empty."
            }
        }
    }
    
    /// Main entry point the UI calls.
    /// `customKeys` is the list of toggles the user turned on in Settings.
    func enhance(transcript: String, customKeys: [String]) async throws -> EnhanceResponse {
        let t = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { throw AppEnhancerError.emptyTranscript }
        
        // 🔔 Call your Worker client
        let r = try await RemoteEnhancer.shared.enhance(
            transcript: t,
            customKeys: customKeys
        )
        var normalizedCustom = r.custom ?? [:]
        
        // Ensure every requested key exists, even if server omitted it
        for key in customKeys {
            if normalizedCustom[key] == nil { normalizedCustom[key] = [] }}
        // Map server model → UI model with safe defaults
        return EnhanceResponse(
            executiveSummary: r.executiveSummary,               // String (non-optional)
            enhancedBullets:  r.enhancedBullets,                // [String] (non-optional)
            highlights:       r.highlights ?? [],               // [String]? → default []
            actionItems:      r.actionItems,                    // [String] (non-optional)
            reminders:        r.reminders ?? [],                // [String]? → default []
            custom: normalizedCustom,             // [String:[String]]? → default [:]
            kpis:             r.kpis                            // KPIs object (non-optional)
        )
    }
}
