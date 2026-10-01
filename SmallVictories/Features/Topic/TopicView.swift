//
//  TopicView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftUI

struct TopicView:View {
    @Environment(Router.self) private var router
    let topics : TopicModels
    var body: some View {
        
        List{
            Section("Fáciles"){
                ForEach(topics.listQuestionEasy, id: \.self){ tema in
                    Button(tema){
                        router.open(.exercise(topicId: topics.id, prompt: tema))
                    }
                }
            }
            Section("Dificiles"){
                ForEach(topics.listQuestionHard, id: \.self){ tema in
                    Button(tema){
                        router.open(.exercise(topicId: topics.id, prompt: tema))
                    }
                }
            }
        }
        .navigationTitle(topics.title)
    }
}

#Preview {
    NavigationStack {
        TopicView(topics: TopicModels(id: "1", difficultRate: 1,  title: "Hola", descriptionTopic: "2", listQuestionEasy: ["Facil"], listQuestionHard: ["Dificl"], status: true))
    }
    .environment(Router())
}
