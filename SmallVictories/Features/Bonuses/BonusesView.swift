//
//  BonusesView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 06/10/26.
//

import Foundation
import SwiftData
import SwiftUI

/// Muestra las recompensas permanentes (PlayerState) y las temporales de cada tema (TopicBoost),
/// y permite restablecerlas todas.
struct BonusesView: View {
    @Environment(\.modelContext) private var context
    @Query private var players: [PlayerState]
    @Query private var boosts: [TopicBoost]
    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial
    @State private var showResetConfirmation = false

    /// Recompensas permanentes del modo actual.
    private var player: PlayerState? { players.first { $0.mode == mode } }

    var body: some View {
        List {
            Section {
                bonusRow("Vidas extra", systemImage: "heart.fill", color: .red,
                         value: "+\(player?.lives ?? 0)")
                bonusRow("Multiplicador de tiempo", systemImage: "timer", color: .blue,
                         value: timeMultiplierText)
                bonusRow("Prompts de IA", systemImage: "sparkles", color: .purple,
                         value: "\(player?.promptCount ?? 0)")
            } header: {
                Text("Permanentes")
            } footer: {
                Text("Se ganan al superar cada difícil por primera vez y valen para todos los temas.")
            }

            Section {
                ForEach(TopicStore.topics(for: mode)) { topic in
                    topicRow(topic, boost: boosts.first { $0.topicId == topic.id })
                }
            } header: {
                Text("Temporales por tema")
            } footer: {
                Text("Se ganan en los ejercicios intermedios y solo valen dentro de su tema.")
            }

            Section {
                Button("Restablecer estadísticas", role: .destructive) {
                    showResetConfirmation = true
                }
            } footer: {
                Text("Borra el progreso de todos los temas y todas las bonificaciones.")
            }
        }
        .navigationTitle("Mis bonificaciones")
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

    private var timeMultiplierText: String {
        let multiplier = player?.timeMultiplier ?? 1
        let percent = Int(((multiplier - 1) * 100).rounded())
        return String(format: "×%.1f (+%d %%)", multiplier, percent)
    }

    private func bonusRow(_ title: LocalizedStringKey, systemImage: String, color: Color, value: String) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .foregroundStyle(color)
            Spacer()
            Text(value)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func topicRow(_ topic: TopicModels, boost: TopicBoost?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(topic.title)
                    .font(.headline)
                Spacer()
                bossProgress(topic, boost: boost)
            }

            if let boost, hasBonuses(boost) {
                HStack(spacing: 14) {
                    Label("+\(boost.extraLives)", systemImage: "heart.fill")
                        .foregroundStyle(.red)
                    Label("+\(boost.extraSeconds) s", systemImage: "timer")
                        .foregroundStyle(.blue)
                    Label("\(boost.guides)", systemImage: "sparkles")
                        .foregroundStyle(.purple)
                    if boost.docsUnlocked {
                        Label("Docs", systemImage: "doc.text.fill")
                            .foregroundStyle(.green)
                    }
                }
                .font(.subheadline)
                .monospacedDigit()
            } else {
                Text("Sin bonificaciones")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func bossProgress(_ topic: TopicModels, boost: TopicBoost?) -> some View {
        if boost?.bossDefeated == true {
            Text("🏆")
        } else {
            let beaten = boost?.hardBeaten(in: topic) ?? 0
            Text("Jefe \(beaten)/\(topic.listQuestionHard.count)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func hasBonuses(_ boost: TopicBoost) -> Bool {
        boost.extraLives > 0 || boost.extraSeconds > 0 || boost.guides > 0 || boost.docsUnlocked
    }
}

#Preview {
    let container = try! ModelContainer(
        for: PlayerState.self, TopicBoost.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    container.mainContext.insert(PlayerState(lives: 1, promptCount: 2, timeMultiplier: 1.1))
    if let topic = TopicStore.all.first {
        let boost = TopicBoost(topicId: topic.id)
        boost.extraLives = 1
        boost.extraSeconds = 30
        boost.guides = 2
        boost.completedHard = Array(topic.listQuestionHard.prefix(1))
        container.mainContext.insert(boost)
    }

    return NavigationStack {
        BonusesView()
    }
    .modelContainer(container)
}
