//
//  GenerateQuestion.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import FoundationModels

//This is in process to do it.
@Generable
struct EasyStep {
    @Guide(description: "Pregunta sencilla que practica UNA sola habilidad necesaria para la pregunta difícil")
    var question: String

    @Guide(description: "Respuesta correcta y breve")
    var answer: String
}

@Generable
struct Scaffold {
    @Guide(description: "De la más fácil a la más cercana a la pregunta difícil", .count(3))
    var steps: [EasyStep]
}
