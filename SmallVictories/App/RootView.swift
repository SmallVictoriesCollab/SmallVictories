import Foundation
import SwiftUI

struct RootView: View {
    @State private var router = Router()

    var body: some View {
        @Bindable var router = router
        
        NavigationStack(path: $router.path) {
            MainView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .tutorial:
                        ScreenTutorial()
                    case .introduction:
                        Example()
                    }
                }
        }
        .environment(router)
    }
}
