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

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [PlayerState.self, ExcerciseModels.self, TopicBoost.self])
    }
}
