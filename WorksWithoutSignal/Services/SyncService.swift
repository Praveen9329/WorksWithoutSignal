import Foundation

protocol SyncService: Sendable {
    func sync(visitID: UUID) async -> Bool
}
