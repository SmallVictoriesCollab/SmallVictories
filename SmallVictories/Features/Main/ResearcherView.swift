//
//  ResearcherView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 11/10/26.
//

import SwiftUI

/// Panel oculto del investigador (mantener presionado el título en MainView).
/// Aquí se cambia la condición del estudio; el alumno no debe verlo.
struct ResearcherView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Modo del estudio", selection: $mode) {
                        ForEach(StudyMode.allCases) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Modo del estudio")
                } footer: {
                    Text("A: los ejercicios se desbloquean uno por uno y los temas al vencer al jefe anterior. B: todo está abierto. Al cambiar de modo, el tutorial se vuelve a mostrar para explicar las reglas nuevas.")
                }
            }
            .navigationTitle("Investigador")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { dismiss() }
                }
            }
            .onChange(of: mode) {
                hasSeenTutorial = false
            }
        }
    }
}

#Preview {
    ResearcherView()
}
