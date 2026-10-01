//
//  ExcerciseView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftUI

struct ExcerciseView:View {
    @Environment(Router.self) private var router
    let topicId: TopicModels.ID
    let prompt: String

    @State private var exercise: GeneratedExercise?
    @State private var errorMessage: String?
    @State private var selectedIndex: Int?
    @State private var showHint = false

    private var topic: TopicModels? { TopicStore.topicById(id: topicId) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Tema: \(topic?.title ?? topicId)")
                    .font(.title)
                Text(prompt)
                    .font(.title3)
                    .foregroundStyle(.secondary)

                if let exercise {
                    exerciseContent(exercise)
                } else if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                    Button("Reintentar") { Task { await loadExercise() } }
                } else {
                    ProgressView("Generando ejercicio…")
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Ejercicio")
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadExercise() }
    }

    @ViewBuilder
    private func exerciseContent(_ exercise: GeneratedExercise) -> some View {
        Text(exercise.question)
            .font(.headline)

        if !exercise.codeSnippet.isEmpty {
            Text(exercise.codeSnippet)
                .font(.system(.body, design: .monospaced))
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.gray.opacity(0.15), in: .rect(cornerRadius: 8))
        }

        ForEach(Array(exercise.options.enumerated()), id: \.offset) { index, option in
            Button {
                selectedIndex = index
            } label: {
                Text(option)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(optionColor(index, correct: exercise.correctOptionIndex),
                                in: .rect(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .disabled(selectedIndex != nil)
        }

        if let selectedIndex {
            Text(selectedIndex == exercise.correctOptionIndex ? "¡Correcto! 🎉" : "Incorrecto")
                .font(.headline)
            Text(exercise.explanation)
            Button("Otro ejercicio") { Task { await loadExercise() } }
        } else {
            Button(showHint ? exercise.hint : "Ver pista") { showHint = true }
        }
    }

    private func optionColor(_ index: Int, correct: Int) -> Color {
        guard let selectedIndex else { return .gray.opacity(0.1) }
        if index == correct { return .green.opacity(0.3) }
        if index == selectedIndex { return .red.opacity(0.3) }
        return .gray.opacity(0.1)
    }

    private func loadExercise() async {
        guard let topic else {
            errorMessage = "No se encontró el tema \(topicId)"
            return
        }
        exercise = nil
        errorMessage = nil
        selectedIndex = nil
        showHint = false
        do {
            exercise = try await ExerciseGenerator().generate(topic: topic, prompt: prompt)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ExcerciseView(topicId: "while", prompt: "contar del 1 al 10 con while")
    }
    .environment(Router())
}
