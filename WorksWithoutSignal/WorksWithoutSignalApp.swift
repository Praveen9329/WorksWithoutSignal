//
//  WorksWithoutSignalApp.swift
//  WorksWithoutSignal
//
//  Created by Praveen Sindigeri on 18/12/26.
//

import SwiftUI
import SwiftData

@main
struct WorksWithoutSignalApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Visit.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            TodayVisitsView()
        }
        .modelContainer(sharedModelContainer)
    }
}
