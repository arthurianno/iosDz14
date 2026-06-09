//
//  iosDz14App.swift
//  iosDz14
//
//  Created by Артур on 09.06.2026.
//

import SwiftUI
import CoreData

@main
struct iosDz14App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
