//
//  ResearcherView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 11/10/26.
//

import SwiftData
import SwiftUI

/// Panel oculto del investigador (mantener presionado el título en MainView).
/// Muestra la build y el ID del participante, cambia la condición del estudio y restablece
/// el progreso; el alumno no debe verlo.
struct ResearcherView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false
    @Query(filter: #Predicate<PendingAttempt> { $0.uploadedAt == nil }) private var pendingAttempts: [PendingAttempt]
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Base de datos") {
                        Text(StudyConfig.usesDatabase ? "Activada" : "Desactivada (build pública)")
                    }
                    LabeledContent("ID") {
                        Text(ParticipantID.current.uuidString)
                            .font(.caption.monospaced())
                            .textSelection(.enabled)
                            .accessibilityIdentifier("researcher.id")
                    }
                    LabeledContent("Intentos sin subir", value: "\(pendingAttempts.count)")
                } header: {
                    Text("Participante")
                } footer: {
                    Text("El ID es el de su cuenta en Supabase (User). Si alguien pide retirarse, búscalo aquí y borra sus filas. Antes de cerrar una fase, revisa que no queden intentos sin subir.")
                }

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
                    VStack(alignment: .leading, spacing: 8) {
                        Text("A: los ejercicios se desbloquean uno por uno y los temas al vencer al jefe anterior. B: todo está abierto. Al cambiar de modo, el tutorial se vuelve a mostrar para explicar las reglas nuevas.")
                        if let start = StudyConfig.phaseBStartDate {
                            Text("Esta build pasa sola a B el \(start.formatted(date: .long, time: .omitted)), una sola vez; después lo puedes cambiar aquí.")
                        } else {
                            Text("Esta build no tiene fecha para la fase B: el modo solo cambia desde aquí.")
                        }
                    }
                }

                Section {
                    Button("Restablecer estadísticas", role: .destructive) {
                        showResetConfirmation = true
                    }
                } footer: {
                    Text("Borra el progreso de todos los temas y todas las bonificaciones de este teléfono, en los dos modos. Lo que ya se subió a Supabase no se borra.")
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
            .confirmationDialog("¿Restablecer todas las estadísticas?",
                                isPresented: $showResetConfirmation,
                                titleVisibility: .visible) {
                Button("Restablecer", role: .destructive) {
                    Rewards.shared.resetAll(in: context)
                }
            } message: {
                Text("Se perderán los retos completados, los jefes vencidos y todas las bonificaciones. No se puede deshacer.")
            }
        }
    }
}

#Preview {
    ResearcherView()
        .modelContainer(for: PendingAttempt.self, inMemory: true)
}
