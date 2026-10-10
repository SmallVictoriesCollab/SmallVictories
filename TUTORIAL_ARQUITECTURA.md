# Tutorial de bienvenida — arquitectura

## Archivos

| Archivo dentro de `SmallVictories/` | Responsabilidad |
| --- | --- |
| `Features/Tutorial/TutorialContent.swift` | `TutorialStep` y la lista `TutorialContent.steps` con los textos, símbolos y colores. |
| `Features/Tutorial/TutorialView.swift` | Páginas deslizables, botones «Siguiente», «Omitir» y «Empezar». Llama a `onFinish` al terminar. |
| `App/RootView.swift` | Muestra `TutorialView` en `fullScreenCover` mientras `hasSeenTutorial` sea `false`. |
| `Features/Main/MainView.swift` | El botón «Ver tutorial» pone `hasSeenTutorial = false` para volver a mostrarlo. |

## Flujo

1. `hasSeenTutorial` vive en `@AppStorage` (UserDefaults), así que se recuerda entre aperturas.
2. Primera apertura: `hasSeenTutorial == false` → se abre el tutorial a pantalla completa.
3. «Empezar» u «Omitir» → `hasSeenTutorial = true` → se cierra y aparece `MainView`.

## Cómo ampliarlo

- Para cambiar textos o añadir pasos, edita solo `TutorialContent.steps` y usa ids únicos.
- Para cambiar el diseño de las páginas, edita `stepPage(_:)` en `TutorialView`.
- `TUTORIAL.md` es el guion editorial original (menciona XP, que la app ya no usa).
