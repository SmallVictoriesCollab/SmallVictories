//
//  MainView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 27/09/26.
//

import Foundation
import SwiftData
import SwiftUI

struct MainView: View {
    @Environment(Router.self) private var router
    @Query private var boosts: [TopicBoost]
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false
    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial
    @State private var showResearcher = false
    @State private var showSettings = false

    /// Solo cuenta los temas del modo actual.
    private var topics: [TopicModels] { TopicStore.topics(for: mode) }
    private func boost(_ topic: TopicModels) -> TopicBoost? { boosts.first { $0.topicId == topic.id } }

    private var totalExercises: Int { topics.map(\.linearOrder.count).reduce(0, +) }
    private var completedExercises: Int {
        topics.map { topic in topic.linearOrder.filter { boost(topic)?.isCompleted($0) == true }.count }
            .reduce(0, +)
    }
    private var bossesDefeated: Int { topics.filter { boost($0)?.bossDefeated == true }.count }
    private var docsUnlocked: Int { topics.filter { boost($0)?.docsUnlocked == true }.count }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                header
                progressCard
                actions
            }
            .padding(24)
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .toolbar {
            // Configuración está en las dos builds: el idioma y el ID valen siempre.
            ToolbarItem(placement: .topBarTrailing) {
                Button("Configuración", systemImage: "gearshape") { showSettings = true }
                    .accessibilityIdentifier("home.settings")
            }
        }
        .sheet(isPresented: $showResearcher) {
            ResearcherView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 52))
                .foregroundStyle(.white)
                .frame(width: 112, height: 112)
                .background(
                    LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: .circle
                )
                .shadow(color: .orange.opacity(0.35), radius: 16, y: 8)

            // Mantener presionado abre el panel del investigador (cambio de modo A/B).
            Text("SmallVictories")
                .font(.largeTitle.bold())
                .onLongPressGesture(minimumDuration: 2) { showResearcher = true }
                .accessibilityIdentifier("home.title")

            Text("Aprende Swift, una pequeña victoria a la vez.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 24)
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Tu progreso")
                    .font(.headline)
                Spacer()
                Text("\(completedExercises)/\(totalExercises)")
                    .font(.subheadline.bold())
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(completedExercises), total: Double(max(totalExercises, 1)))
                .tint(.accentColor)
            HStack(spacing: 8) {
                StatChip(text: String(localized: "\(bossesDefeated)/\(topics.count) jefes"),
                         systemImage: "crown.fill", color: .purple)
                StatChip(text: String(localized: "\(docsUnlocked)/\(topics.count) documentación"),
                         systemImage: "book.fill", color: .blue)
            }
        }
        .card()
    }

    private var actions: some View {
        VStack(spacing: 12) {
            Button {
                router.open(.topics)
            } label: {
                Label("Ir a los temas", systemImage: "arrow.right")
                    .labelStyle(TrailingIconLabelStyle())
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            HStack(spacing: 12) {
                tileButton("Mis bonificaciones", systemImage: "gift.fill", color: .pink) {
                    router.open(.bonuses)
                }
                tileButton("Ver tutorial", systemImage: "questionmark.circle.fill", color: .blue) {
                    hasSeenTutorial = false
                }
            }
        }
    }
}

extension MainView {
    /// Botón cuadrado con el ícono arriba y el texto abajo.
    fileprivate func tileButton(_ title: LocalizedStringKey, systemImage: String, color: Color,
                                action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(color)
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// Texto primero y el ícono después ("Ir a los temas →").
private struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.title
            configuration.icon
        }
    }
}

#Preview {
    MainView()
        .environment(Router())
        .modelContainer(for: TopicBoost.self, inMemory: true)
}
