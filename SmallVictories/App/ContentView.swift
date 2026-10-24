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
    @AppStorage(ConsentContent.versionKey) private var consentVersion = 0

    var body: some View {
        RootView()
            .fontDesign(.rounded)
            // Nada sale del teléfono antes del consentimiento: la cuenta se crea al aceptarlo
            // (y se reintenta en cada arranque; si ya existe, Supabase lo ignora).
            .task(id: consentVersion) {
                guard consentVersion >= ConsentContent.version else { return }
                await UserSync.register()
            }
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
