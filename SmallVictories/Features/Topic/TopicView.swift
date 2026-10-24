//
//  TopicView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftData
import SwiftUI

struct TopicView:View {
    @Environment(Router.self) private var router
    @Query private var boosts: [TopicBoost]
    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial
    let topics : TopicModels

    private var boost: TopicBoost? { boosts.first { $0.topicId == topics.id } }
    private var completed: Int { topics.linearOrder.filter { boost?.isCompleted($0) == true }.count }

    var body: some View {
        List {
            Section {
                header
            }
            section(.easy, prompts: topics.listQuestionEasy)
            section(.medium, prompts: topics.listQuestionMedium)
            section(.hard, prompts: topics.listQuestionHard)
        }
        .navigationTitle(topics.title)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(topics.descriptionTopic)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                ProgressView(value: Double(completed), total: Double(max(topics.linearOrder.count, 1)))
                    .tint(boost?.bossDefeated == true ? .purple : .accentColor)
                Text("\(completed)/\(topics.linearOrder.count)")
                    .font(.caption.bold())
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func section(_ difficulty: Difficulty, prompts: [String]) -> some View {
        Section {
            ForEach(prompts, id: \.self) { tema in
                exerciseRow(tema, difficulty: difficulty)
            }
        } header: {
            HStack {
                Label(difficulty.sectionTitle, systemImage: difficulty.symbol)
                    .foregroundStyle(difficulty.color)
                    .font(.subheadline.bold())
                Spacer()
                // Recompensas del tema: documentación (todos los fáciles) y jefe vencido.
                if difficulty == .easy, boost?.docsUnlocked == true {
                    Label("Documentación", systemImage: "book.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.blue)
                }
                if difficulty == .hard, boost?.bossDefeated == true {
                    Label("Jefe vencido", systemImage: "crown.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.purple)
                }
            }
            .textCase(nil)
        }
    }

    /// En modo lineal, los ejercicios que todavía no tocan salen con candado y no se pueden abrir.
    private func exerciseRow(_ tema: String, difficulty: Difficulty) -> some View {
        let locked = !mode.canOpen(tema, in: topics, boost: boost)
        let done = boost?.isCompleted(tema) == true
        return Button {
            router.open(.exercise(topicId: topics.id, prompt: tema))
        } label: {
            HStack(spacing: 12) {
                Group {
                    if done {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else if locked {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Bloqueado")
                    } else {
                        Image(systemName: "circle")
                            .foregroundStyle(difficulty.color)
                    }
                }
                .font(.title3)
                .frame(width: 28)

                Text(TopicStore.displayTitle(topicId: topics.id, prompt: tema))
                    .foregroundStyle(locked ? Color.secondary : Color.primary)

                Spacer(minLength: 0)
                if !locked {
                    Image(systemName: "chevron.right")
                        .font(.footnote.bold())
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 4)
        }
        .disabled(locked)
        .accessibilityIdentifier(tema)
    }
}

#Preview {
    NavigationStack {
        TopicView(topics: TopicModels(id: "1", difficultRate: 1,  title: "Hola", descriptionTopic: "2", listQuestionEasy: ["Facil"], listQuestionMedium: ["Media"], listQuestionHard: ["Dificl"], status: true))
    }
    .environment(Router())
    .modelContainer(for: TopicBoost.self, inMemory: true)
}
