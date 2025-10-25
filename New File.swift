// EnhanceResponse.swift (or at the top of ServicesAdapter.swift)
import Foundation

public struct EnhanceResponse: Codable, Sendable {
    public let executiveSummary: String
    public let enhancedBullets: [String]
    public let highlights: [String]
    public let actionItems: [String]
    public let reminders: [String]
    public let custom: [String: [String]]
    public let kpis: [String: [String]]
}
