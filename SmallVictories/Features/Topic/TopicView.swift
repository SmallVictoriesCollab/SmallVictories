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

    var body: some View {
        
        List{
            Section(boost?.docsUnlocked == true ? "Fáciles 📖" : "Fáciles"){
                ForEach(topics.listQuestionEasy, id: \.self){ tema in
                    exerciseRow(tema)
                }
            }
            Section("Intermedios"){
                ForEach(topics.listQuestionMedium, id: \.self){ tema in
                    exerciseRow(tema)
                }
            }
            Section(boost?.bossDefeated == true ? "Dificiles 🏆" : "Dificiles"){
                ForEach(topics.listQuestionHard, id: \.self){ tema in
                    exerciseRow(tema)
                }
            }
        }
        .navigationTitle(topics.title)
    }

    /// En modo lineal, los ejercicios que todavía no tocan salen con candado y no se pueden abrir.
    private func exerciseRow(_ tema: String) -> some View {
        let locked = !mode.canOpen(tema, in: topics, boost: boost)
        return Button {
            router.open(.exercise(topicId: topics.id, prompt: tema))
        } label: {
            HStack {
                Text(tema)
                Spacer()
                if boost?.isCompleted(tema) == true {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                } else if locked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Bloqueado")
                }
            }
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
