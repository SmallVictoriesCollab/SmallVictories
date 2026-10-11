//
//  Router.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import SwiftUI

@Observable
final class Router {
    var path: [Route] = []

    func open(_ route: Route) { path.append(route) }
    func back() { if !path.isEmpty { path.removeLast() } }
    func popToRoot() { path.removeAll() }
    /// Cambia la pantalla actual por otra sin apilarla (p. ej. "Siguiente ejercicio" en modo lineal).
    func replaceLast(with route: Route) {
        back()
        open(route)
    }
    
    func finishSurvey() { popToRoot() }
    func finishTutorial() { popToRoot() }
}
