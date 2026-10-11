//
//  DocsView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 11/10/26.
//

import SwiftUI

/// Documentación del tema (fragmentos de knowledge.json). Se desbloquea al completar todos los fáciles.
struct DocsView: View {
    @Environment(\.dismiss) private var dismiss
    let topic: TopicModels

    private var chunks: [DocChunk] { VectorIndex.shared.chunks(for: topic.id) }

    var body: some View {
        NavigationStack {
            List(chunks) { chunk in
                Text(chunk.text)
                    .padding(.vertical, 4)
            }
            .navigationTitle("Documentación: \(topic.title)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    DocsView(topic: TopicModels(id: "while", difficultRate: 1, title: "Ciclo while", descriptionTopic: "",
                                listQuestionEasy: [], listQuestionMedium: [], listQuestionHard: [], status: false))
}
