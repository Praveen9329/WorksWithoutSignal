<<<<<<< HEAD
# WorksWithoutSignal
WorksWithoutSignal
=======
# Works Without Signal

An offline-first iOS field visit tracker for agents visiting small shops. Agents can record each visit locally and see whether it is awaiting synchronization, synced, or needs a retry.

## Problem

Field agents often work in locations with unreliable connectivity. Visit records must be captured immediately and remain available even when the device is offline or the app is restarted.

## Features

- Today's visit list with shop, outcome, note, time, and sync status.
- Visit form with required shop name and three outcomes.
- Local persistence before any sync attempt.
- Mock synchronization, manual retry, and retry when connectivity returns.
- Online/offline indicator and light/dark appearance support.

## Technology and architecture

- Swift, SwiftUI, SwiftData (iOS 17+), Network, XCTest.
- MVVM: SwiftUI views present state; `VisitsViewModel` validates and coordinates save/sync behavior; `Visit` is the persisted model; `SyncService` abstracts delivery and `MockSyncService` simulates it.
- SwiftData stores visits on device. The UI queries local data on launch, so visits remain usable offline and survive restarts.
- A visit is inserted and saved before sync. The mock returns success or failure after a short delay. Successful visits become Synced; failures remain stored as Failed. Network path changes trigger retries for unsynced visits, and the Retry button does the same manually. In-flight IDs prevent duplicate requests for a visit.

## Structure

```text
WorksWithoutSignal/
├── WorksWithoutSignalApp.swift  # App entry point
├── Models/              # SwiftData Visit and sync status
├── Views/               # Today, add visit, and visit row
├── ViewModels/           # Visit save and synchronization logic
├── Services/            # Sync abstraction, mock, network monitor
└── Tests/               # XCTest coverage
```

## Run

Prerequisites: macOS with Xcode supporting iOS 17 SDK or later.

1. Open `WorksWithoutSignal.xcodeproj` in Xcode.
2. Select an iOS 17+ simulator or device and run the `WorksWithoutSignal` scheme.
3. To run the included tests, select the `WorksWithoutSignal` scheme and an iOS simulator, then choose Product → Test (⌘U).

## Limitations

The sync service is a deterministic local mock; it does not contact a backend or transmit visit data. The mock uses UUID-derived outcomes to fail some first attempts; subsequent attempts in the same app session succeed. Sync state is stored with the visit. Network availability is based on `NWPathMonitor` and does not guarantee a real endpoint is reachable.

## Next steps

Replace the mock with an authenticated API, add idempotency keys and server conflict handling, provide configurable backoff, and add integration/UI tests with an injectable connectivity source.
>>>>>>> 819a1f9 (Initial commit - Works Without Signal)
