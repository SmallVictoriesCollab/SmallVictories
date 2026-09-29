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

    var body: some View {
        VStack(spacing: 20){
            Text("Hello, this is small victories")
            
            
            Text("Button to see the tutorial of the app")
            Button("Go to tutorial"){
                router.open(.tutorial)
            }
            Text("Button to see skip directly to the introduction")
            Button("Go to the introduction"){
                router.open(.introduction)
            }
        }
    }
}

#Preview {
    MainView()
    .environment(Router())
}
