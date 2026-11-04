import Foundation
import SwiftData
import SwiftUI

struct RootView: View {
    @State private var router = Router()
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false
    @AppStorage(ConsentContent.versionKey) private var consentVersion = 0

    var body: some View {
        // En la build del estudio no se entra sin consentimiento (o si cambió su versión).
        // La build pública no lo pide: nada sale del teléfono.
        if !StudyConfig.usesDatabase || consentVersion >= ConsentContent.version {
            studyApp
        } else {
            ConsentView()
        }
    }

    @ViewBuilder
    private var studyApp: some View {
        @Bindable var router = router
        NavigationStack(path: $router.path) {
            MainView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .topics:
                        TopicNavigation()
                    case .topicById(let id):
                        if let topic = TopicStore.topicById(id: id) {
                            TopicView(topics: topic)
                        }
                    case .exercise(let topicId, let prompt):
                        ExcerciseView(topicId: topicId, prompt: prompt)
                            .id("\(topicId)|\(prompt)") // estado nuevo al pasar al siguiente ejercicio
                    case .bonuses:
                        BonusesView()
                    }
                }
        }
        .environment(router)
        // Progreso de la descarga de Qwen3.5 (ejercicios con IA), en cualquier pantalla.
        .safeAreaInset(edge: .bottom) { QuestionModelBanner() }
        .fullScreenCover(isPresented: .constant(!hasSeenTutorial)) {
            TutorialView { hasSeenTutorial = true }
        }
        .onAppear{
            // Un PlayerState por modo: las recompensas permanentes de una fase no pasan a la otra.
            for mode in StudyMode.allCases {
                _ = PlayerState.forMode(mode, in: context)
            }
        }
        // Se revisa la fecha de la fase B al abrir la app o volver a ella, y al regresar al inicio.
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { applyPhaseBStart() }
        }
        .onChange(of: router.path.isEmpty) { _, atHome in
            if atHome { applyPhaseBStart() }
        }
    }

    /// El día de la fase B la app cambia sola de modo y vuelve a explicar las reglas.
    /// Solo en la pantalla de inicio, para no cambiar el modo a la mitad de un ejercicio.
    private func applyPhaseBStart() {
        guard router.path.isEmpty, StudyMode.applyPhaseBStart() else { return }
        hasSeenTutorial = false
    }
}
