//
//  EOS_Swift_TesterApp.swift
//  EOS-Swift Tester
//
//  Created by Erik Hatfield on 9/24/25.
//

import SwiftUI
import SwiftData

@main
struct EOS_Swift_TesterApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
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
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
