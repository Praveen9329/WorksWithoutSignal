import XCTest
import SwiftData
@testable import WorksWithoutSignal

private actor StubSyncService: SyncService {
    private var results: [Bool]
    private(set) var calls = 0

    init(results: [Bool]) { self.results = results }

    func sync(visitID: UUID) async -> Bool {
        calls += 1
        try? await Task.sleep(for: .milliseconds(30))
        return results.isEmpty ? true : results.removeFirst()
    }
}

final class SyncServiceTests: XCTestCase {
    func testMockCanRecoverAfterFailure() async {
        let service = MockSyncService()
        let id = UUID(uuidString: "00000000-0000-0000-0000-000000000005")!
        let first = await service.sync(visitID: id)
        let retry = await service.sync(visitID: id)
        XCTAssertFalse(first)
        XCTAssertTrue(retry)
    }

    @MainActor
    func testOfflineSaveAndRetryPreserveOneVisit() async throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let service = StubSyncService(results: [false, true])
        let model = VisitsViewModel(syncService: service)
        let visit = try XCTUnwrap(model.save(shopName: " Krishna Stores ", outcome: "Interested", note: "Bulk purchase", context: context, online: false))
        XCTAssertEqual(visit.shopName, "Krishna Stores")
        XCTAssertEqual(visit.syncStatus, .pending)
        let initialCalls = await service.calls
        XCTAssertEqual(initialCalls, 0)

        await model.retryUnsynced([visit], context: context, online: true)
        XCTAssertEqual(visit.syncStatus, .failed)
        await model.retryUnsynced([visit], context: context, online: true)
        XCTAssertEqual(visit.syncStatus, .synced)
        let stored = try context.fetch(FetchDescriptor<Visit>())
        XCTAssertEqual(stored.count, 1)
        XCTAssertEqual(stored.first?.id, visit.id)
    }

    @MainActor
    func testConcurrentRetriesDoNotDuplicateRequests() async throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let service = StubSyncService(results: [true])
        let model = VisitsViewModel(syncService: service)
        let visit = try XCTUnwrap(model.save(shopName: "Shop", outcome: "Interested", note: "", context: context, online: false))
        let first = Task { await model.retryUnsynced([visit], context: context, online: true) }
        let second = Task { await model.retryUnsynced([visit], context: context, online: true) }
        await first.value
        await second.value
        let calls = await service.calls
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(visit.syncStatus, .synced)
    }

    @MainActor
    func testBlankNameIsNotSaved() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let model = VisitsViewModel(syncService: StubSyncService(results: []))
        XCTAssertNil(model.save(shopName: "  \n ", outcome: "Interested", note: "", context: container.mainContext, online: false))
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<Visit>()), 0)
    }
}
