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
    let topics : TopicModels

    private var boost: TopicBoost? { boosts.first { $0.topicId == topics.id } }

    var body: some View {
        
        List{
            Section("Fáciles"){
                ForEach(topics.listQuestionEasy, id: \.self){ tema in
                    exerciseRow(tema, done: boost?.completedEasy.contains(tema) ?? false)
                }
            }
            Section(boost?.bossDefeated == true ? "Dificiles 🏆" : "Dificiles"){
                ForEach(topics.listQuestionHard, id: \.self){ tema in
                    exerciseRow(tema, done: boost?.completedHard.contains(tema) ?? false)
                }
            }
        }
        .navigationTitle(topics.title)
    }

    private func exerciseRow(_ tema: String, done: Bool) -> some View {
        Button {
            router.open(.exercise(topicId: topics.id, prompt: tema))
        } label: {
            HStack {
                Text(tema)
                Spacer()
                if done {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        TopicView(topics: TopicModels(id: "1", difficultRate: 1,  title: "Hola", descriptionTopic: "2", listQuestionEasy: ["Facil"], listQuestionHard: ["Dificl"], status: true))
    }
    .environment(Router())
    .modelContainer(for: TopicBoost.self, inMemory: true)
}
