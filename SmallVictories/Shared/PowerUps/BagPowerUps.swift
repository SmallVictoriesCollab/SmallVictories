//
//  BagPoweruUps.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation

enum PowerUp: CaseIterable {
    case promts
    case timeMulti
    case lives
}

struct PowerUpBag {
    private var remaining: [PowerUp] = []

    mutating func next() -> PowerUp {
        if remaining.isEmpty {
            remaining = PowerUp.allCases.shuffled()
        }
        return remaining.removeLast()
    }
}

@Observable
final class getUser {
    var user = StatusUser(id: "local")

    var bag = PowerUpBag()
    
    func iteratePowerUp() {
        let powerUp = bag.next()
        switch powerUp{
        case .promts:
            user.NumberPromts+=1
        case .lives:
            user.lives+=1
        case .timeMulti:
            user.timeMulti+=0.1
        }
    }
}
