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
    @State private var showResearcher = false

    var body: some View {
        VStack(spacing: 20){
            // Mantener presionado abre el panel del investigador (cambio de modo A/B).
            Text("SmallVictories")
                .font(.largeTitle.bold())
                .onLongPressGesture(minimumDuration: 2) { showResearcher = true }
                .accessibilityIdentifier("home.title")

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
        .sheet(isPresented: $showResearcher) {
            ResearcherView()
        }
    }
}

#Preview {
    MainView()
    .environment(Router())
}
