//
//  ExercisePrefetcher.swift
//  SmallVictories
//

import Foundation

/// Genera el siguiente ejercicio mientras el alumno resuelve el actual, para que al pasar ya esté listo
/// (con Qwen3.5 cada ejercicio tarda de 20 a 40 s). Prepara uno solo a la vez: dos generaciones
/// al mismo tiempo se estorban y piden el doble de memoria.
final class ExercisePrefetcher {
    static let shared = ExercisePrefetcher()

    private var key: String?
    private var task: Task<Exercise, any Error>?

    /// Empieza a generar ese ejercicio, salvo que ya sea el que se está preparando; el anterior se cancela.
    func prefetch(topic: TopicModels, prompt: String) {
        let key = Self.slotKey(topic.id, prompt)
        guard key != self.key else { return }
        task?.cancel()
        self.key = key
        task = Task { try await ExerciseGenerator().generate(topic: topic, prompt: prompt) }
    }

    /// La generación preparada para ese ejercicio (terminada o en curso); nil si se preparó otro.
    func take(topicId: TopicModels.ID, prompt: String) -> Task<Exercise, any Error>? {
        guard key == Self.slotKey(topicId, prompt), let task else { return nil }
        key = nil
        self.task = nil
        return task
    }

    private static func slotKey(_ topicId: TopicModels.ID, _ prompt: String) -> String { "\(topicId)|\(prompt)" }
}
