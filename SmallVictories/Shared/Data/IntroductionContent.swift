enum IntroductionContent {
    /// Open question: it combines every idea practiced by the easy steps.
    static let hardQuestion = IntroQuestion(
        id: "intro_hard_pigeon",
        title: "Los trenes y la paloma",
        question: "Dos trenes parten al mismo tiempo el uno hacia el otro desde dos estaciones separadas por 500 km, a 80 km/h y 120 km/h. En ese instante, una paloma que vuela a 100 km/h sale del frente de un tren hacia el otro; al tocarlo regresa al primero, y repite esto hasta que los trenes chocan. ¿Cuántos kilómetros recorre la paloma en total?",
        correctAnswer: "250",
        unit: "km",
        hint: "Los trenes chocan en 2.5 horas y la paloma vuela todo ese tiempo a 100 km/h: 100 × 2.5 = 250 km. Aunque haga infinitos giros, sus trayectos forman una serie geométrica que suma exactamente ese tiempo."
    )

    /// Multiple choice: each step practices ONE idea needed for the hard question.
    static let easySteps: [IntroQuestion] = [
        IntroQuestion(
            id: "intro_01_trains_meet",
            title: "Tiempo de encuentro de los trenes",
            question: "Dos trenes parten simultáneamente el uno hacia el otro desde dos estaciones separadas por una distancia de 500 km. Sus velocidades son de 80 km/h y 120 km/h respectivamente. ¿Cuánto tiempo tardan los dos trenes en encontrarse?",
            options: ["2.0 horas", "2.5 horas", "4.0 horas", "6.25 horas"],
            correctOptionIndex: 1,
            hint: "Como viajan en sentidos opuestos, sus velocidades se suman: 80 km/h + 120 km/h = 200 km/h. Dividiendo la distancia total entre esta velocidad (500 km ÷ 200 km/h) obtenemos exactamente 2.5 horas."
        ),
        IntroQuestion(
            id: "intro_02_pigeon_turns",
            title: "Dinámica de los giros de la paloma",
            question: "Al mismo tiempo que los trenes, una paloma sale volando de la parte delantera de un tren hacia el otro. Al tocarlo, regresa hacia el primero, repitiendo esto de forma sucesiva hasta que los trenes chocan. ¿Cuántos giros o trayectos de ida y vuelta realiza teóricamente la paloma antes del choque?",
            options: [
                "Exactamente 10 giros",
                "Un número finito determinado por la proporción de las velocidades",
                "Un número infinito de giros",
                "Cero giros, se queda estática a medio camino"
            ],
            correctOptionIndex: 2,
            hint: "A medida que los trenes se acercan, la distancia entre ellos tiende a cero. El tiempo de cada trayecto se vuelve cada vez más pequeño, permitiéndole realizar infinitos rebotes dentro del límite de 2.5 horas."
        ),
        IntroQuestion(
            id: "intro_03_geometric",
            title: "Progresión matemática del movimiento",
            question: "Si analizamos la duración de cada viaje consecutivo que realiza la paloma entre los dos trenes que se aproximan, ¿qué tipo de comportamiento matemático describe la disminución de dichos trayectos?",
            options: [
                "Progresión aritmética",
                "Sucesión cuadrática",
                "Progresión geométrica",
                "Progresión armónica simple"
            ],
            correctOptionIndex: 2,
            hint: "Cada tramo se reduce multiplicándose por una razón constante menor que 1. Al sumarse todos, forman una serie geométrica convergente cuyo límite de tiempo es igual al tiempo total del choque de los trenes."
        )
    ]
}
