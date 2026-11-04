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

    init() {
        // Como recién instalada: los tests que no pasan `-consentVersion 1` empiezan en el consentimiento.
        if isUITesting { ConsentContent.reset() }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                // Qwen3.5 (ejercicios): se descarga la primera vez y se carga ya, no al pedir el primer ejercicio.
                .task { if !isUITesting { await QuestionModel.prepare() } }
        }
        .modelContainer(for: [PlayerState.self, TopicBoost.self, SavedExercise.self, PendingAttempt.self], inMemory: isUITesting)
    }
}
