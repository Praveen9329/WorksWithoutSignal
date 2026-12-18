import Foundation
import SwiftData

enum SyncStatus: String, Codable, CaseIterable {
    case pending, synced, failed
}

@Model
final class Visit {
    @Attribute(.unique) var id: UUID
    var shopName: String
    var outcome: String
    var note: String
    var createdAt: Date
    var syncStatus: SyncStatus

    init(id: UUID = UUID(), shopName: String, outcome: String, note: String = "", createdAt: Date = .now, syncStatus: SyncStatus = .pending) {
        self.id = id
        self.shopName = shopName
        self.outcome = outcome
        self.note = note
        self.createdAt = createdAt
        self.syncStatus = syncStatus
    }
}
