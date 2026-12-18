import Foundation

actor MockSyncService: SyncService {
    private var attempts: [UUID: Int] = [:]

    func sync(visitID: UUID) async -> Bool {
        let attempt = (attempts[visitID] ?? 0) + 1
        attempts[visitID] = attempt
        do {
            try await Task.sleep(for: .milliseconds(700))
        } catch {
            return false
        }
        // Some visits fail once so the retry flow can be demonstrated.
        let lastDigit = visitID.uuidString.last.flatMap { Int(String($0), radix: 16) } ?? 0
        return attempt > 1 || lastDigit % 5 != 0
    }
}
