import Foundation
import Combine
import SwiftData

@MainActor
final class VisitsViewModel: ObservableObject {
    @Published private(set) var isRetrying = false
    @Published var errorMessage: String?
    private let syncService: any SyncService
    private var activeSyncs: Set<UUID> = []

    convenience init() { self.init(syncService: MockSyncService()) }
    init(syncService: any SyncService) { self.syncService = syncService }

    func save(shopName: String, outcome: String, note: String, context: ModelContext, online: Bool) -> Visit? {
        let cleanedName = shopName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedName.isEmpty else { return nil }
        let visit = Visit(shopName: cleanedName, outcome: outcome, note: note.trimmingCharacters(in: .whitespacesAndNewlines))
        context.insert(visit)
        do {
            try context.save()
        } catch {
            context.delete(visit)
            errorMessage = "Could not save this visit on the device. Please try again."
            return nil
        }
        if online { Task { await sync(visit, context: context) } }
        return visit
    }

    func retryUnsynced(_ visits: [Visit], context: ModelContext, online: Bool) async {
        guard online, !isRetrying else { return }
        isRetrying = true
        defer { isRetrying = false }
        for visit in visits where visit.syncStatus != .synced {
            guard !Task.isCancelled else { return }
            await sync(visit, context: context)
        }
    }

    private func sync(_ visit: Visit, context: ModelContext) async {
        guard !activeSyncs.contains(visit.id) else { return }
        activeSyncs.insert(visit.id)
        defer { activeSyncs.remove(visit.id) }
        let id = visit.id
        let succeeded = await syncService.sync(visitID: id)
        guard !Task.isCancelled else { return }
        visit.syncStatus = succeeded ? .synced : .failed
        do {
            try context.save()
        } catch {
            errorMessage = "The sync status could not be saved. Please retry later."
        }
    }
}
