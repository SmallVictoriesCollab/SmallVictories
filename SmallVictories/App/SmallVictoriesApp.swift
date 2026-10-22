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
                .task {
                    // Los tests de UI no suben nada para no ensuciar la base de datos.
                    guard !isUITesting else { return }
                    await UserSync.register()
                }
        }
        .modelContainer(for: [PlayerState.self, TopicBoost.self, SavedExercise.self, PendingAttempt.self], inMemory: isUITesting)
    }
}
