# Base del tutorial

## Objetivo

Ofrecer una bienvenida que explique SmallVictories y dejar una estructura fácil de ampliar con datos compartidos y pantallas SwiftUI. El tutorial tiene cuatro pasos informativos; el motor de ejercicios queda pendiente.

## Archivos y responsabilidades

| Archivo dentro de `SmallVictories/` | Responsabilidad |
| --- | --- |
| `App/SmallVictoriesApp.swift` | Crea una única instancia de `AppState` y la inyecta con `.environment`. |
| `App/AppState.swift` | Comparte si el tutorial está visible y recuerda su finalización en `UserDefaults`. |
| `App/ContentView.swift` | Decide si presenta el tutorial o el inicio. |
| `Shared/Models/TutorialStep.swift` | Define los datos de cada paso: identificador, título, mensaje, símbolo y ejemplo opcional. |
| `Shared/Data/TutorialContent.swift` | Contiene los textos y el orden de los pasos. |
| `Features/Tutorial/TutorialState.swift` | Mantiene el paso actual y limita la navegación al rango válido. |
| `Features/Tutorial/ScreenTutorial.swift` | Compone el recorrido, el progreso y los botones. |
| `Features/Tutorial/TutorialStepView.swift` | Dibuja un paso a partir de sus datos. |
| `Features/Home/HomeView.swift` | Punto de entrada para desarrollar el inicio; permite repetir la bienvenida. |

## Flujo de datos

1. La app crea `AppState` y consulta la preferencia local `hasCompletedTutorial`.
2. `ContentView` observa `isShowingTutorial` para elegir la pantalla.
3. `ScreenTutorial` conserva su propio `TutorialState` con `@State` y obtiene el estado compartido con `@Environment(AppState.self)`.
4. `TutorialState` usa el catálogo `TutorialContent.steps` y entrega el paso actual a `TutorialStepView`.
5. «Empezar» y «Omitir» llaman a `finishTutorial()`, guardan la preferencia y muestran el inicio.
6. «Volver a ver el tutorial» llama a `showTutorial()`. Al crearse de nuevo la pantalla, el recorrido empieza desde el primer paso.

El índice de navegación pertenece al tutorial. La finalización pertenece a la app y persiste entre aperturas. Si se cierra la app a mitad del recorrido, la próxima apertura comienza en el primer paso.

## Cómo ampliar el tutorial

- Para editar textos o añadir pasos, modifica `TutorialContent.steps`. Conserva al menos un paso y usa identificadores únicos y estables.
- Para cambiar el diseño de todas las páginas, modifica `TutorialStepView`.
- Para cambiar controles o navegación, modifica `ScreenTutorial` y `TutorialState`.
- Para añadir un ejercicio interactivo, crea un modelo y una vista de ejercicio independientes; conecta después sus datos con el catálogo de ejercicios. El ejemplo actual es informativo y no entrega XP.
- Para ampliar el inicio, continúa en `HomeView`.

No se necesitan paquetes externos ni un singleton. El contenido está en Swift para que los cambios se validen al compilar; si más adelante se carga desde JSON, se deberá validar que el catálogo no esté vacío antes de crear el estado.

## Verificación

`TutorialTests` comprueba los límites de navegación, el reinicio y la persistencia usando una suite de preferencias aislada. `TutorialUITests` recorre la bienvenida, comprueba el regreso, finaliza, vuelve a abrir la app y repite u omite el tutorial.

Desde Xcode, abre el proyecto, elige un simulador y ejecuta Product → Test. Los archivos nuevos se incorporan mediante los grupos sincronizados del proyecto.

`TUTORIAL.md` conserva el guion editorial inicial; este archivo describe la base que se implementó. La pantalla inicial todavía no abre ejercicios ni acumula experiencia.
