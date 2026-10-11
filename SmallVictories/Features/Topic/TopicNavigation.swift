//
//  TopicNavigation.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 30/09/26.
//

import Foundation
import SwiftData
import SwiftUI

struct TopicNavigation: View {
    @Environment(Router.self) private var router
    @Query private var boosts: [TopicBoost]
    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial

    var body: some View {
        List(TopicStore.all) { topic in
            // En modo lineal, un tema se abre al vencer al jefe del anterior.
            let locked = !mode.canOpen(topic, in: TopicStore.all, boosts: boosts)
            Button {
                router.open(.topicById(topic.id))
            } label: {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Tema: \(topic.title)")
                            .font(.headline)
                        Text(topic.descriptionTopic)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if locked {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Bloqueado")
                    } else {
                        status(of: topic)
                    }
                }
            }
            .disabled(locked)
            .accessibilityIdentifier("topic.\(topic.id)")
        }
        .navigationTitle("Temas")
    }

    /// 🏆 jefe vencido, ✅ todos los difíciles superados.
    @ViewBuilder
    private func status(of topic: TopicModels) -> some View {
        let boost = boosts.first { $0.topicId == topic.id }
        if boost?.bossDefeated == true {
            Text("🏆")
        } else if let boost, !topic.listQuestionHard.isEmpty,
                  topic.listQuestionHard.allSatisfy(boost.completedHard.contains) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
        }
    }
}

#Preview {
    NavigationStack {
        TopicNavigation()
    }
    .environment(Router())
    .modelContainer(for: TopicBoost.self, inMemory: true)
}
