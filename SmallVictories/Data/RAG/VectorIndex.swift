//
//  VectorIndex.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 01/10/26.
//

import Foundation
import NaturalLanguage

struct DocChunk: Codable, Identifiable, Hashable {
    var id: String
    var topicId: String
    var text: String
}

/// Índice de embeddings en memoria sobre knowledge.json (la parte "Retrieval" del RAG).
final class VectorIndex {
    static let shared = VectorIndex()

    private struct Item {
        let chunk: DocChunk
        let vector: [Double]
    }

    private let embedding = NLEmbedding.sentenceEmbedding(for: AppLanguage.current.naturalLanguage)
    private lazy var items: [Item] = buildItems()

    func search(_ query: String, topicId: String? = nil, topK: Int = 3) -> [DocChunk] {
        let candidates = items.filter { topicId == nil || $0.chunk.topicId == topicId }

        // Sin modelo de embeddings: devolvemos los fragmentos del tema tal cual.
        guard let embedding, let queryVector = embedding.vector(for: query) else {
            return Array(candidates.prefix(topK).map(\.chunk))
        }

        return candidates
            .map { ($0.chunk, cosine(queryVector, $0.vector)) }
            .sorted { $0.1 > $1.1 }
            .prefix(topK)
            .map(\.0)
    }

    /// Todos los fragmentos de un tema en el orden de knowledge.json (para DocsView).
    func chunks(for topicId: String) -> [DocChunk] {
        items.map(\.chunk).filter { $0.topicId == topicId }
    }

    /// El fragmento que un ejercicio del banco usa como introducción (BankExercise.docChunk).
    func chunk(id: String) -> DocChunk? {
        items.first { $0.chunk.id == id }?.chunk
    }

    private func buildItems() -> [Item] {
        guard let url = Bundle.main.url(forResource: "knowledge", withExtension: "json") else {
            print("No se encontró knowledge.json en el bundle")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let chunks = try JSONDecoder().decode([DocChunk].self, from: data)
            return chunks.map { chunk in
                Item(chunk: chunk, vector: embedding?.vector(for: chunk.text) ?? [])
            }
        } catch {
            print("Error leyendo knowledge.json:", error)
            return []
        }
    }

    private func cosine(_ a: [Double], _ b: [Double]) -> Double {
        guard a.count == b.count, !a.isEmpty else { return 0 }
        var dot = 0.0, normA = 0.0, normB = 0.0
        for i in a.indices {
            dot += a[i] * b[i]
            normA += a[i] * a[i]
            normB += b[i] * b[i]
        }
        return dot / (sqrt(normA) * sqrt(normB) + 1e-9)
    }
}
