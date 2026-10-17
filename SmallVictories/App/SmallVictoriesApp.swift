//
//  SmallVictoriesApp.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 02/09/26.
//

import SwiftUI
import SwiftData

@main
struct SmallVictoriesApp: App {
    /// Los tests de UI arrancan con `-uiTesting` para usar datos en memoria y empezar sin progreso.
    private let isUITesting = ProcessInfo.processInfo.arguments.contains("-uiTesting")

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [PlayerState.self, TopicBoost.self, SavedExercise.self], inMemory: isUITesting)
    }
}
