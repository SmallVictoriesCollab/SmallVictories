//
//  TopicStore.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 30/09/26.
//

import Foundation

enum TopicStore {
    static let all: [TopicModels] = {
        guard let url = Bundle.main.url(forResource: "topics", withExtension: "json") else {
            print("No se encontró topics.json en el bundle")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([TopicModels].self, from: data)
        } catch {
            print("Error leyendo topics.json:", error)
            return []
        }
    }()

    static func topicById(id: String) -> TopicModels? {
        all.first { $0.id == id }
    }
}
