# SmallVictories — Tutorial de bienvenida

> Borrador de contenido para el futuro tutorial de la app. La propuesta se basa en el módulo de ejercicios «Fundamentos de Swift» incluido en el proyecto. El recorrido descrito todavía no está implementado en la interfaz.

## ¿De qué va la app?

SmallVictories propone aprender y practicar Swift a través de pequeños retos. La idea es avanzar paso a paso: leer una pregunta, pensar una respuesta y reforzar un concepto antes de continuar.

Cada ejercicio es una oportunidad para conseguir una pequeña victoria. No necesitas dominar todo un tema de una vez; puedes empezar por una pregunta y construir tu conocimiento desde ahí.

## Guion del tutorial

Los siguientes textos están pensados para mostrarse como una secuencia breve de pantallas al abrir la app por primera vez. Los botones son propuestas para la futura interfaz.

### 1. Bienvenido a SmallVictories

**Aprende Swift, una pequeña victoria a la vez.**

Practica conceptos de programación con preguntas breves y ejemplos de código. Empieza con los fundamentos y avanza a tu ritmo.

**Botón:** Siguiente

### 2. Empieza por los fundamentos

**Los grandes avances empiezan con lo básico.**

Tu primer módulo será «Fundamentos de Swift». Practicarás conceptos como constantes, tipos de datos y valores opcionales.

**Botón:** Siguiente

### 3. Resuelve pequeños retos

**Lee, piensa y elige tu respuesta.**

Cada ejercicio presenta una pregunta y varias opciones. Algunos incluyen un fragmento de código: revísalo con calma antes de responder.

No se trata de contestar rápido, sino de entender lo que estás aprendiendo.

**Botón:** Probar un ejemplo

### 4. Tu primera pequeña victoria

**¿Cómo declaras una constante en Swift?**

Elige la instrucción que permite guardar un valor que no cambiará:

- A. `var maxUsers = 100`
- B. `let maxUsers = 100`
- C. `const maxUsers = 100`

**Botón:** Comprobar respuesta

**Si eliges B:**

¡Correcto! En Swift, `let` declara una constante. Has dado tu primer paso.

**Si eliges A o C:**

La respuesta es `let maxUsers = 100`. En Swift, usamos `let` para declarar constantes y `var` para declarar variables que pueden cambiar de valor.

**Botón:** Continuar

### 5. Suma pequeñas victorias

**Cada reto cuenta.**

La propuesta es que las respuestas correctas sumen puntos de experiencia, también llamados XP. Los ejercicios iniciales tienen asignada una recompensa de 10 XP cada uno.

Usa cada reto para reforzar lo que sabes y descubrir qué conceptos necesitas practicar más.

**Botón:** Empezar a practicar

## Ejemplo de una sesión

Este es el recorrido que el tutorial propone introducir:

1. Entrar al módulo «Fundamentos de Swift».
2. Abrir un ejercicio y leer la pregunta.
3. Revisar el código, si el ejercicio incluye uno.
4. Seleccionar una respuesta y comprobarla.
5. Leer la explicación para comprender el concepto.
6. Continuar con el siguiente reto.

Puedes presentar este recorrido con una frase breve dentro de la app:

> Elige un reto, aprende algo nuevo y sigue sumando pequeñas victorias.

## Versión breve para presentar la app

SmallVictories es una propuesta de app para aprender Swift mediante pequeños retos de programación. Su primer módulo se centra en los fundamentos del lenguaje, con preguntas de opción múltiple y ejemplos de código. El objetivo es convertir la práctica en pasos manejables y reconocer cada avance con puntos de experiencia.

## Notas para preparar la implementación

Estas notas son para el equipo que construya el tutorial; no forman parte del texto de bienvenida.

- **Contenido existente:** el archivo `SmallVictories/Excersices.JSON` contiene un módulo de fundamentos, seis ejercicios en la categoría fácil y recompensas de 10 XP. Las categorías media y difícil aún están incompletas.
- **Interfaz actual:** `SmallVictories/App/ContentView.swift` muestra un círculo interactivo. Todavía no presenta módulos, preguntas ni este tutorial.
- **Comportamiento propuesto:** las pantallas de bienvenida, la selección y comprobación de respuestas, las explicaciones y la acumulación de XP necesitan implementarse. Tener una recompensa definida en los datos no significa que los puntos ya se guarden.
- **Revisión del contenido:** antes de publicar, corregir el ejercicio de interpolación de cadenas, cuyo ejemplo y respuestas no usan la sintaxis correcta de Swift, y el título del ejercicio sobre inferencia de tipos, que actualmente aparece como «Declaración de Constantes».
- **Alcance de este borrador:** no se atribuyen a la app funciones de rachas, clasificaciones, cuentas o asistencia con IA, porque el código revisado no confirma su funcionamiento.
