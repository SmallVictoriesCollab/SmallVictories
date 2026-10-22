//
//  ContentView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 02/09/26.
//

import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        RootView()
            .fontDesign(.rounded)
            // Al abrir la app o volver a ella se sube lo que quedó pendiente (p. ej. por falta de red).
            .onChange(of: scenePhase, initial: true) { _, phase in
                guard phase == .active else { return }
                Task { await AttemptSync.upload(in: context) }
            }
    }
}


#Preview {
    ContentView()
}
