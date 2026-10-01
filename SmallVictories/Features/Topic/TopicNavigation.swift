//
//  TopicNavigation.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 30/09/26.
//

import Foundation
import SwiftUI

struct TopicNavigation: View {
    @Environment(Router.self) private var router

    var body: some View {
        List(TopicStore.all) { topic in
            Button {
                router.open(.topicById(topic.id))
            } label: {
                VStack(alignment: .leading) {
                    Text("Tema: \(topic.title)")
                        .font(.headline)
                    Text(topic.descriptionTopic)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Temas")
    }
}

#Preview {
    NavigationStack {
        TopicNavigation()
    }
    .environment(Router())
}
