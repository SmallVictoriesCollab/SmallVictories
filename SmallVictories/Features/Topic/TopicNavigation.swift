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

    /// Solo los temas del modo actual (cada modo tiene su propio archivo de temas).
    private var topics: [TopicModels] { TopicStore.topics(for: mode) }

    var body: some View {
        List {
            ForEach(Array(topics.enumerated()), id: \.element.id) { index, topic in
                Section {
                    topicRow(topic, number: index + 1)
                }
            }
        }
        .listSectionSpacing(12)
        .navigationTitle("Temas")
    }

    private func topicRow(_ topic: TopicModels, number: Int) -> some View {
        // En modo lineal, un tema se abre al vencer al jefe del anterior.
        let locked = !mode.canOpen(topic, in: topics, boosts: boosts)
        let boost = boosts.first { $0.topicId == topic.id }
        let done = topic.linearOrder.filter { boost?.isCompleted($0) == true }.count
        let total = topic.linearOrder.count

        return Button {
            router.open(.topicById(topic.id))
        } label: {
            HStack(spacing: 14) {
                badge(number: number, locked: locked, defeated: boost?.bossDefeated == true)

                VStack(alignment: .leading, spacing: 6) {
                    // Color explícito: dentro de un botón de lista, .primary tomaría el color de marca.
                    Text(topic.title)
                        .font(.headline)
                        .foregroundStyle(locked ? Color.secondary : Color.primary)
                    Text(topic.descriptionTopic)
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                    if !locked {
                        HStack(spacing: 8) {
                            ProgressView(value: Double(done), total: Double(max(total, 1)))
                                .tint(boost?.bossDefeated == true ? .purple : .accentColor)
                            Text("\(done)/\(total)")
                                .font(.caption.bold())
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Spacer(minLength: 0)
                if !locked {
                    Image(systemName: "chevron.right")
                        .font(.footnote.bold())
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 6)
        }
        .disabled(locked)
        .accessibilityIdentifier("topic.\(topic.id)")
    }

    /// Número del tema; candado si está bloqueado y corona si ya se venció al jefe.
    @ViewBuilder
    private func badge(number: Int, locked: Bool, defeated: Bool) -> some View {
        let color: Color = defeated ? .purple : (locked ? .gray : .accentColor)
        ZStack {
            Circle()
                .fill(color.opacity(locked ? 0.15 : 0.18))
            if defeated {
                Image(systemName: "crown.fill")
                    .foregroundStyle(color)
            } else if locked {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Bloqueado")
            } else {
                Text("\(number)")
                    .font(.title3.bold())
                    .foregroundStyle(color)
            }
        }
        .frame(width: 48, height: 48)
    }
}

#Preview {
    NavigationStack {
        TopicNavigation()
    }
    .environment(Router())
    .modelContainer(for: TopicBoost.self, inMemory: true)
}
