//
//  MainView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 27/09/26.
//

import Foundation
import SwiftUI

struct MainView: View {
    @Environment(Router.self) private var router
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false

    var body: some View {
        VStack(spacing: 20){
            Text("SmallVictories")
                .font(.largeTitle.bold())

            Button("Ir a los temas"){
                router.open(.topics)
            }

            Button("Mis bonificaciones"){
                router.open(.bonuses)
            }

            Button("Ver tutorial"){
                hasSeenTutorial = false
            }
        }
    }
}

#Preview {
    MainView()
    .environment(Router())
}
