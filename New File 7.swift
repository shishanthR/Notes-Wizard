// RemoteEnhancer.swift
import Foundation

// This mirrors (loosely) the JSON your Worker returns.
// Make optionals where the server might omit sections.
struct RemoteEnhanced: Codable {
    let enhancedBullets: [String]
    let actionItems: [String]
    let risks: [String]
    let kpis: [String: [String]]
    let executiveSummary: String
    let highlights: [String]?
    let reminders: [String]?
    let custom: [String: [String]]?
}

@MainActor
final class RemoteEnhancer {
    static let shared = RemoteEnhancer()
    private init() {}
    
    // 🔗 Your Worker endpoint + header secret
    private let endpoint = URL(string: "https://throbbing-lab-1d10.shishanthr9524.workers.dev/enhance")!
    private let apiKey   = "i_can_do"
    
    /// Call Cloudflare Worker (Gemini) and return the raw server model.
    func enhance(transcript: String, customKeys: [String]) async throws -> RemoteEnhanced {
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.addValue("application/json", forHTTPHeaderField: "Content-Type")
        req.addValue(apiKey,                  forHTTPHeaderField: "X-API-KEY")
        
        // Body the Worker expects
        let body: [String: Any] = [
            "transcript": transcript,
            "bullets": [],           // let the Worker/Gemini do 100%
            "kpis": [:],             // same here
            "customKeys": customKeys // toggles from Settings
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard (200..<300).contains(http.statusCode) else {
            let errText = String(data: data, encoding: .utf8) ?? ""
            throw NSError(
                domain: "RemoteEnhancer",
                code: http.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(errText)"]
            )
        }
        
        // Decode loosely; missing keys are fine due to optionals.
        let decoded = try JSONDecoder().decode(RemoteEnhanced.self, from: data)
        return decoded
    }
}
