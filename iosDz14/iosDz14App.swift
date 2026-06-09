//
//  iosDz14App.swift
//  iosDz14
//
//  Created by Артур on 09.06.2026.
//

import SwiftUI

@main
struct iosDz14App: App {
    @StateObject private var store = TodoStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
