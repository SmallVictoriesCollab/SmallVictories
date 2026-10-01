//
//  StatusUser.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation

struct StatusUser: Identifiable {
    let id: String
    var lives: Int = 0
    var NumberPromts: Int = 0
    var timeMulti: Double = 1.0
    var timeSpend: Int = 0
}

