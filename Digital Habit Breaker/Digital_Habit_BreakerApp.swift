//
//  Digital_Habit_BreakerApp.swift
//  Digital Habit Breaker
//

import SwiftUI
import CoreData

@main
struct Digital_Habit_BreakerApp: App {
    @StateObject private var dataManager = DataManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, dataManager.viewContext)
        }
    }
}
