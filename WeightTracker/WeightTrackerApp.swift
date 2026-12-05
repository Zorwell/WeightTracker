//
//  WeightTrackerApp.swift
//  WeightTracker
//
//  Created by Coby Herba on 12/2/26.
//

import SwiftUI
import SwiftData

@main
struct WeightTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: WeightEntry.self)
    }
}
