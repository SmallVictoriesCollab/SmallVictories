# Revisión del contenido en inglés (27 oct 2026)

Traducción de `es.lproj/question_bank.json` y `es.lproj/knowledge.json` a `en.lproj/`.
Todo el código de este archivo se ejecutó en Swift, en inglés y en español: la respuesta ✅ es lo que realmente
imprime, el error que da o la línea donde se detiene, y los dos idiomas se comportan igual (mismas líneas de error,
mismos crashes, mismas opciones que compilan). Este archivo es solo para revisar; no hace falta agregarlo al commit.

Qué se mantuvo igual que en español:
- Todos los ids (temas, ejercicios, variantes, fragmentos de docs y `docChunk`).
- `title` de cada ejercicio, en español: es la clave del progreso y el `prompt` que se sube a Supabase.
  El alumno ve el `displayTitle` en inglés, que es el encabezado de cada ejercicio.

Debajo de cada pregunta, *ES* es la versión en español, como referencia.

## Constants, variables, and types (bloque 1)

*Store data with let and var and learn their types* — ES: Constantes, variables y tipos

### Fácil · Let vs var: which one can change (`constantes-e1`)

*Title (clave, sin traducir):* let vs var: cuál se puede cambiar · *docChunk:* `constantes-01`

**constantes-e1-v1** — What is the difference between let and var?

- ✅ What you declare with let can't be changed; what you declare with var can be changed later in the code
- ❌ What you declare with var can't be changed; what you declare with let can be changed later in the code
- ❌ They're the same: both can be changed
- ❌ let is only for numbers and var is for text

*Hint:* Using let by default is recommended because it makes code safer; var is only used in certain cases.

*Explanation:* let declares a constant: its value can no longer change. var declares a variable, which can be modified.

> ES: ¿Qué diferencia hay entre let y var? · ✅ Lo que declaras con let no se puede cambiar; lo que declaras con var sí se puede cambiar durante el código

**constantes-e1-v2** — Which keyword do you use to declare a value you'll change later, like the score in a game?

- ✅ var
- ❌ let
- ❌ const
- ❌ func

*Hint:* Think about which of the two lets you assign the value again.

*Explanation:* var declares a variable: later you can write score = 20. let declares a constant, which can't be reassigned. const doesn't exist in Swift, and func is for declaring functions.

> ES: ¿Con qué palabra declaras un dato que vas a cambiar después, como el puntaje de un juego? · ✅ var

**constantes-e1-v3** — What happens with this code?

```swift
let days = 7
days = 8
```

- ✅ It doesn't compile: days is a constant and can't be changed
- ❌ days is 8
- ❌ days is 7 and the second line is ignored
- ❌ days is 15

*Hint:* Look at which keyword was used to declare days.

*Explanation:* days was declared with let, so it's a constant: the line days = 8 is a compile error. The line isn't ignored and nothing is added; to be able to change days you'd have to declare it with var.

> ES: ¿Qué pasa con este código? · ✅ No compila: dias es una constante y no se puede cambiar

### Fácil · Type inference: what type is let x = 3.5 (`constantes-e2`)

*Title (clave, sin traducir):* inferencia de tipos: qué tipo tiene let x = 3.5 · *docChunk:* `constantes-02`

**constantes-e2-v1** — What type does Swift infer for price?

```swift
let price = 3.5
```

- ✅ Double
- ❌ Int
- ❌ Float
- ❌ String

*Hint:* If a number has a decimal point, Swift picks the more precise type by default.

*Explanation:* Swift infers the type from the value. A number with decimals is inferred as Double; Float is only used if you write it explicitly.

> ES: ¿Qué tipo infiere Swift para precio? · ✅ Double

**constantes-e2-v2** — What type does Swift infer for greeting?

```swift
let greeting = "Hello"
```

- ✅ String
- ❌ Character
- ❌ Int
- ❌ Double

*Hint:* Look at what's inside the double quotes.

*Explanation:* Swift infers the type from the value. Text inside double quotes is inferred as String, even if it's a single letter. Single quotes aren't used for text in Swift.

> ES: ¿Qué tipo infiere Swift para nombre? · ✅ String

**constantes-e2-v3** — What type does Swift infer for isActive?

```swift
let isActive = true
```

- ✅ Bool
- ❌ String
- ❌ Int
- ❌ Double

*Hint:* true and false are the only values of a special yes/no type.

*Explanation:* true is a Boolean value, so Swift infers Bool. It isn't String because it has no quotes, and it isn't a number.

> ES: ¿Qué tipo infiere Swift para activo? · ✅ Bool

### Fácil · String interpolation with \(…) (`constantes-e3`)

*Title (clave, sin traducir):* interpolación de strings con \(…) · *docChunk:* `constantes-03`

**constantes-e3-v1** — What does this code print?

```swift
let name = "Luis"
let age = 19
print("Hi, \(name). You are \(age) years old.")
```

- ✅ Hi, Luis. You are 19 years old.
- ❌ Hi, \(name). You are \(age) years old.
- ❌ Hi, name. You are age years old.
- ❌ Hi, Luis. You are age years old.

*Hint:* \(…) inside a String is replaced by the value of what's in the parentheses.

*Explanation:* The interpolation \(name) puts the value of name into the text, and \(age) puts the value of age.

> ES: ¿Qué imprime este código? · ✅ Hola, Luis. Tienes 19 años.

**constantes-e3-v2** — What does this code print?

```swift
let product = "coffee"
let price = 35
print("A \(product) costs $\(price).")
```

- ✅ A coffee costs $35.
- ❌ A \(product) costs $\(price).
- ❌ A product costs $price.
- ❌ A coffee costs $price.

*Hint:* Whatever goes inside \( ) is replaced by its value.

*Explanation:* The interpolation \(product) puts the value of product (coffee) and \(price) puts 35. The other options leave the code or the variable name instead of its value.

> ES: ¿Qué imprime este código? · ✅ Un Café cuesta 35 pesos.

**constantes-e3-v3** — What does this code print?

```swift
let a = 4
let b = 6
print("The sum of \(a) and \(b) is \(a + b)")
```

- ✅ The sum of 4 and 6 is 10
- ❌ The sum of 4 and 6 is 46
- ❌ The sum of a and b is a + b
- ❌ The sum of 4 and 6 is 4 + 6

*Hint:* You can also do math inside \( ).

*Explanation:* \(a + b) first calculates 4 + 6 = 10 and then puts it in the text. The digits aren't glued together (46) because a and b are Int, not text.

> ES: ¿Qué imprime este código? · ✅ La suma de 4 y 6 es 10

### Intermedio · Find the line that doesn't compile (`constantes-m1`)

*Title (clave, sin traducir):* encontrar el error al reasignar una constante

**constantes-m1-v1** — This code doesn't compile. Which line causes the error?

```swift
let points = 10
var lives = 3
points = points + 5
lives = lives - 1
```

- ✅ points = points + 5
- ❌ lives = lives - 1
- ❌ let points = 10
- ❌ var lives = 3

*Hint:* Look for a line that tries to change something declared with let.

*Explanation:* points is a constant (let), so it can't be reassigned. lives can be changed because it's var. To fix it, declare points with var.

> ES: Este código no compila. ¿Qué línea causa el error? · ✅ puntos = puntos + 5

**constantes-m1-v2** — This code doesn't compile. Which line causes the error?

```swift
var level = 1
let name = "Ana"
level = level + 1
name = "Luis"
```

- ✅ name = "Luis"
- ❌ level = level + 1
- ❌ let name = "Ana"
- ❌ var level = 1

*Hint:* Look for the line that changes something declared with let.

*Explanation:* name was declared with let, so it can't be reassigned. level can be changed because it was declared with var, and the declaration lines have no error.

> ES: Este código no compila. ¿Qué línea causa el error? · ✅ nombre = "Luis"

**constantes-m1-v3** — This code doesn't compile. Which line causes the error?

```swift
let maximum = 100
var energy = 80
maximum -= 10
energy += 30
```

- ✅ maximum -= 10
- ❌ energy += 30
- ❌ var energy = 80
- ❌ let maximum = 100

*Hint:* -= and += also change the value, just like an assignment.

*Explanation:* maximum -= 10 is the same as maximum = maximum - 10, and maximum is a constant (let). energy += 30 is fine because energy is var.

> ES: Este código no compila. ¿Qué línea causa el error? · ✅ maximo -= 10

### Intermedio · Adding Int and Double: which line compiles (`constantes-m2`)

*Title (clave, sin traducir):* sumar Int con Double: cuál línea compila

**constantes-m2-v1** — Which of these lines compiles to calculate the total?

```swift
let apples = 3      // Int
let price = 2.5     // Double
```

- ✅ let total = Double(apples) * price
- ❌ let total = apples * price
- ❌ let total = Int(apples) * price
- ❌ let total: Int = apples * price

*Hint:* Swift doesn't mix Int and Double automatically: you have to convert one of them.

*Explanation:* apples is Int and price is Double. To multiply them you have to convert apples with Double(apples). Int(apples) is still an Int.

> ES: ¿Cuál de estas líneas compila para calcular el total? · ✅ let total = Double(manzanas) * precio

**constantes-m2-v2** — Which of these lines compiles to calculate the pay?

```swift
let hours = 8       // Int
let rate = 52.5     // Double
```

- ✅ let pay = Double(hours) * rate
- ❌ let pay = hours * rate
- ❌ let pay = String(hours) * rate
- ❌ let pay: Double = hours * rate

*Hint:* Swift doesn't multiply an Int by a Double: first you have to convert one of them.

*Explanation:* Double(hours) converts 8 to 8.0, so both values are Double. hours * rate mixes Int with Double; String(hours) is text; and declaring pay as Double doesn't convert hours.

> ES: ¿Cuál de estas líneas compila para calcular el pago? · ✅ let pago = Double(horas) * tarifa

**constantes-m2-v3** — Which of these lines compiles to calculate the total grade?

```swift
let base = 7       // Int
let bonus = 1.5    // Double
```

- ✅ let total = Double(base) + bonus
- ❌ let total = base + bonus
- ❌ let total = Int(base) + bonus
- ❌ let total: Int = base + bonus

*Hint:* To add them, both values have to be the same type.

*Explanation:* Double(base) converts 7 to 7.0, which can be added to 1.5. Int(base) is still an Int, and writing total: Int doesn't change the type of bonus.

> ES: ¿Cuál de estas líneas compila para calcular la calificación total? · ✅ let total = Double(base) + bono

### Difícil · Predict the final value after +=, -=, *=, / and % (`constantes-h1`)

*Title (clave, sin traducir):* predecir el valor final tras +=, -=, *=, / y %

**constantes-h1-v1** — What does this code print?

```swift
var x = 7
x += 3
x *= 2
x -= 6
let quotient = x / 4
let remainder = x % 4
print(quotient, remainder)
```

- ✅ 3 2
- ❌ 3.5 2
- ❌ 2 3
- ❌ 2 0

*Hint:* Follow the value of x line by line. With Int, / drops the decimals and % gives the remainder.

*Explanation:* x goes through 10, 20, and 14. 14 / 4 = 3 (division between Ints drops the decimals) and 14 % 4 = 2 (the remainder).

> ES: ¿Qué imprime este código? · ✅ 3 2

**constantes-h1-v2** — What does this code print?

```swift
var x = 4
x *= 5
x += 6
x -= 4
let quotient = x / 4
let remainder = x % 4
print(quotient, remainder)
```

- ✅ 5 2
- ❌ 5.5 2
- ❌ 2 5
- ❌ 6 2

*Hint:* Between two Ints, / drops the decimals and % gives what's left over.

*Explanation:* x goes 4 → 20 → 26 → 22. 22 / 4 gives 5 (no decimals, because they're Int) and 22 % 4 gives 2, what's left over. 5.5 would be with Double, and 6 would be rounding.

> ES: ¿Qué imprime este código? · ✅ 5 2

**constantes-h1-v3** — What does this code print?

```swift
var x = 10
x -= 3
x *= 3
x += 2
let quotient = x / 5
let remainder = x % 5
print(quotient, remainder)
```

- ✅ 4 3
- ❌ 4.6 3
- ❌ 3 4
- ❌ 5 3

*Hint:* Calculate x step by step and remember that / between Ints gives no decimals.

*Explanation:* x goes 10 → 7 → 21 → 23. 23 / 5 gives 4 (the decimals are dropped) and 23 % 5 gives 3. 4.6 would be with Double, and 5 would be rounding.

> ES: ¿Qué imprime este código? · ✅ 4 3

## Conditionals (bloque 1)

*Make decisions with if, else, and switch* — ES: Condicionales

### Fácil · Basic if syntax (`condicionales-e1`)

*Title (clave, sin traducir):* sintaxis básica de if · *docChunk:* `if-else-01`

**condicionales-e1-v1** — What does this code print, in order?

```swift
let temperature = 30
if temperature > 25 {
    print("It's hot")
}
print("Done")
```

- ✅ It's hot / Done
- ❌ Only “Done”
- ❌ Only “It's hot”
- ❌ Nothing

*Hint:* The if block only runs if the condition is true; what's outside it always runs.

*Explanation:* 30 > 25 is true, so it prints “It's hot”. print("Done") is outside the if, so it always prints.

> ES: ¿Qué imprime este código, en orden? · ✅ Hace calor / Fin

**condicionales-e1-v2** — What does this code print, in order?

```swift
let balance = 50
if balance > 100 {
    print("You can buy it")
}
print("Thank you")
```

- ✅ Only “Thank you”
- ❌ You can buy it / Thank you
- ❌ Only “You can buy it”
- ❌ Nothing

*Hint:* Is 50 greater than 100? And is the last line inside or outside the if?

*Explanation:* 50 > 100 is false, so the if block doesn't run. print("Thank you") is outside the if, so it always runs.

> ES: ¿Qué imprime este código, en orden? · ✅ Solo «Gracias»

**condicionales-e1-v3** — What does this code print, in order?

```swift
let battery = 15
if battery < 20 {
    print("Low battery")
}
print("Ready")
```

- ✅ Low battery / Ready
- ❌ Only “Ready”
- ❌ Only “Low battery”
- ❌ Nothing

*Hint:* Check the condition, and then what's outside the braces.

*Explanation:* 15 < 20 is true, so it prints “Low battery”. Then print("Ready") runs; it's outside the if and always runs.

> ES: ¿Qué imprime este código, en orden? · ✅ Batería baja / Listo

### Fácil · Else for the opposite case (`condicionales-e2`)

*Title (clave, sin traducir):* else para el caso contrario · *docChunk:* `if-else-02`

**condicionales-e2-v1** — What does this code print?

```swift
let age = 15
if age >= 18 {
    print("Can vote")
} else {
    print("Can't vote yet")
}
```

- ✅ Can't vote yet
- ❌ Can vote
- ❌ Both sentences
- ❌ Nothing

*Hint:* else runs when the if condition is false.

*Explanation:* 15 >= 18 is false, so the if block is skipped and the else block runs.

> ES: ¿Qué imprime este código? · ✅ Todavía no puede votar

**condicionales-e2-v2** — What does this code print?

```swift
let grade = 72
if grade >= 60 {
    print("Passed")
} else {
    print("Failed")
}
```

- ✅ Passed
- ❌ Failed
- ❌ Both sentences
- ❌ Nothing

*Hint:* else only runs when the if condition is false.

*Explanation:* 72 >= 60 is true, so the if block runs. The else is skipped: the two blocks never both run.

> ES: ¿Qué imprime este código? · ✅ Aprobado

**condicionales-e2-v3** — What does this code print?

```swift
let hour = 21
if hour < 12 {
    print("Good morning")
} else {
    print("Good night")
}
```

- ✅ Good night
- ❌ Good morning
- ❌ Both sentences
- ❌ Nothing

*Hint:* Is 21 less than 12?

*Explanation:* 21 < 12 is false, so the if is skipped and the else runs. Exactly one of the two blocks always runs.

> ES: ¿Qué imprime este código? · ✅ Buenas noches

### Fácil · Comparison operators >, == and != (`condicionales-e3`)

*Title (clave, sin traducir):* operadores de comparación >, == y != · *docChunk:* `if-else-03`

**condicionales-e3-v1** — What does this code print?

```swift
let a = 4
let b = 7
print(a > b, a == b, a != b)
```

- ✅ false false true
- ❌ true false true
- ❌ false true false
- ❌ false false false

*Hint:* == asks whether they're equal, and != whether they're different.

*Explanation:* 4 > 7 is false, 4 == 7 is false, and 4 != 7 is true.

> ES: ¿Qué imprime este código? · ✅ false false true

**condicionales-e3-v2** — What does this code print?

```swift
let x = 9
let y = 9
print(x > y, x == y, x != y)
```

- ✅ false true false
- ❌ true true false
- ❌ false true true
- ❌ true false true

*Hint:* If two numbers are equal, neither one is greater than the other.

*Explanation:* 9 > 9 is false because they're equal; 9 == 9 is true; and 9 != 9 is false, because != asks whether they're different.

> ES: ¿Qué imprime este código? · ✅ false true false

**condicionales-e3-v3** — What does this code print?

```swift
let a = 12
let b = 5
print(a > b, a == b, a != b)
```

- ✅ true false true
- ❌ false false true
- ❌ true true false
- ❌ true false false

*Hint:* != means “is not equal to”.

*Explanation:* 12 > 5 is true; 12 == 5 is false; and 12 != 5 is true because they're different.

> ES: ¿Qué imprime este código? · ✅ true false true

### Intermedio · Else if: which branch runs (`condicionales-m1`)

*Title (clave, sin traducir):* else if: qué rama se ejecuta

**condicionales-m1-v1** — What does this code print?

```swift
let points = 75
if points >= 90 {
    print("Gold")
} else if points >= 70 {
    print("Silver")
} else if points >= 50 {
    print("Bronze")
} else {
    print("No medal")
}
```

- ✅ Silver
- ❌ Bronze
- ❌ Silver / Bronze
- ❌ No medal

*Hint:* Swift checks the conditions from top to bottom and stops at the first true one.

*Explanation:* 75 >= 90 is false; 75 >= 70 is true, so it prints “Silver” and doesn't check the rest, even though 75 >= 50 is also true.

> ES: ¿Qué imprime este código? · ✅ Plata

**condicionales-m1-v2** — What does this code print?

```swift
let speed = 95
if speed > 120 {
    print("Big fine")
} else if speed > 90 {
    print("Small fine")
} else if speed > 60 {
    print("Warning")
} else {
    print("No fine")
}
```

- ✅ Small fine
- ❌ Warning
- ❌ Small fine / Warning
- ❌ No fine

*Hint:* The conditions are checked from top to bottom, and only the first one that holds runs.

*Explanation:* 95 > 120 is false; 95 > 90 is true, so it prints “Small fine” and skips the rest. Even though 95 > 60 is also true, that branch is never checked.

> ES: ¿Qué imprime este código? · ✅ Multa leve

**condicionales-m1-v3** — What does this code print?

```swift
let age = 10
if age >= 65 {
    print("Senior ticket")
} else if age >= 18 {
    print("Adult ticket")
} else if age >= 12 {
    print("Youth ticket")
} else {
    print("Child ticket")
}
```

- ✅ Child ticket
- ❌ Youth ticket
- ❌ Youth ticket / Child ticket
- ❌ Adult ticket

*Hint:* Check each condition in order. Does any of them hold for 10?

*Explanation:* 10 isn't >= 65, >= 18, or >= 12, so no condition holds and the else runs: “Child ticket”. Only one branch runs.

> ES: ¿Qué imprime este código? · ✅ Boleto infantil

### Intermedio · Combining conditions with && and || (`condicionales-m2`)

*Title (clave, sin traducir):* combinar condiciones con && y ||

**condicionales-m2-v1** — What does this code print?

```swift
let age = 16
let hasPermission = true
if age >= 18 || hasPermission {
    print("Can go")
}
if age >= 18 && hasPermission {
    print("Can drive")
}
```

- ✅ Only “Can go”
- ❌ Only “Can drive”
- ❌ “Can go” and “Can drive”
- ❌ Nothing

*Hint:* || needs at least one condition to be true; && needs both of them.

*Explanation:* age >= 18 is false and hasPermission is true. With || one true is enough, so it prints “Can go”. With && both are needed, so it doesn't print “Can drive”.

> ES: ¿Qué imprime este código? · ✅ Solo «Puede ir»

**condicionales-m2-v2** — What does this code print?

```swift
let age = 20
let hasTicket = false
if age >= 18 && hasTicket {
    print("Can enter")
}
if age >= 18 || hasTicket {
    print("Can wait in line")
}
```

- ✅ Only “Can wait in line”
- ❌ Only “Can enter”
- ❌ “Can enter” and “Can wait in line”
- ❌ Nothing

*Hint:* && needs both parts to be true; with || one is enough.

*Explanation:* age >= 18 is true but hasTicket is false: with && the result is false, so it doesn't print “Can enter”. With || one true part is enough, so it does print “Can wait in line”.

> ES: ¿Qué imprime este código? · ✅ Solo «Puede esperar en la fila»

**condicionales-m2-v3** — What does this code print?

```swift
let grade = 85
let attendance = 95
if grade >= 90 || attendance >= 90 {
    print("Diploma")
}
if grade >= 80 && attendance >= 80 {
    print("Certificate")
}
```

- ✅ “Diploma” and “Certificate”
- ❌ Only “Diploma”
- ❌ Only “Certificate”
- ❌ Nothing

*Hint:* Evaluate each if separately: both of them are checked.

*Explanation:* In the first one, 85 >= 90 is false but 95 >= 90 is true, and with || one is enough: it prints “Diploma”. In the second one, both parts are true, so && holds too: it prints “Certificate”.

> ES: ¿Qué imprime este código? · ✅ «Diploma» y «Constancia»

### Intermedio · Switch with several values in one case (`condicionales-m3`)

*Title (clave, sin traducir):* switch con varios valores en un case

**condicionales-m3-v1** — What does this code print?

```swift
let day = "saturday"
switch day {
case "saturday", "sunday":
    print("Weekend")
case "monday", "tuesday", "wednesday", "thursday", "friday":
    print("Weekday")
default:
    print("Invalid day")
}
```

- ✅ Weekend
- ❌ Weekday
- ❌ Invalid day
- ❌ Weekend / Invalid day

*Hint:* A case can have several values separated by commas; matching one of them is enough.

*Explanation:* “saturday” is one of the values in the first case, so it prints “Weekend”. In Swift only one case runs: it doesn't fall through to the next case or to default.

> ES: ¿Qué imprime este código? · ✅ Fin de semana

**condicionales-m3-v2** — What does this code print?

```swift
let letter = "e"
switch letter {
case "a", "e", "i", "o", "u":
    print("Vowel")
case "y":
    print("Sometimes a vowel")
default:
    print("Consonant")
}
```

- ✅ Vowel
- ❌ Consonant
- ❌ Sometimes a vowel
- ❌ Vowel / Consonant

*Hint:* A case with several comma-separated values matches if any of them matches.

*Explanation:* "e" is in the list of the first case, so it prints “Vowel”. In Swift the switch ends when that case finishes, so it doesn't continue to default.

> ES: ¿Qué imprime este código? · ✅ Vocal

**condicionales-m3-v3** — What does this code print?

```swift
let month = 4
switch month {
case 12, 1, 2:
    print("Winter")
case 3, 4, 5:
    print("Spring")
case 6, 7, 8:
    print("Summer")
default:
    print("Fall")
}
```

- ✅ Spring
- ❌ Winter
- ❌ Fall
- ❌ Spring / Summer

*Hint:* Find the case that contains 4.

*Explanation:* 4 is in case 3, 4, 5, so it prints “Spring”. Only one case runs: the switch doesn't continue with the next ones.

> ES: ¿Qué imprime este código? · ✅ Primavera

### Difícil · Classify a grade (`condicionales-h1`)

*Title (clave, sin traducir):* clasificar una calificación: el orden de las condiciones importa

**condicionales-h1-v1** — This code should print “Excellent” for 95, but it prints something else. What's the problem?

```swift
let grade = 95
if grade >= 60 {
    print("Passed")
} else if grade >= 90 {
    print("Excellent")
} else {
    print("Failed")
}
```

- ✅ The >= 60 condition comes first and also catches 95
- ❌ It's missing an else if just for 95
- ❌ An else if can't come after an if
- ❌ It should use > instead of >=

*Hint:* Swift goes with the first true condition, from top to bottom.

*Explanation:* 95 >= 60 is true, so it prints “Passed” and never gets to check >= 90. The strictest condition has to go first: grade >= 90.

> ES: Este código debería imprimir «Excelente» para 95, pero imprime otra cosa. ¿Cuál es el problema? · ✅ La condición >= 60 va primero y también atrapa al 95

**condicionales-h1-v2** — This code should print “High fever” for 39.5, but it prints something else. What's the problem?

```swift
let temperature = 39.5
if temperature >= 37.5 {
    print("Fever")
} else if temperature >= 39 {
    print("High fever")
} else {
    print("Normal")
}
```

- ✅ The >= 37.5 condition comes first and also catches 39.5
- ❌ A Double can't be compared with >=
- ❌ It's missing an else if just for 39.5
- ❌ It should use > instead of >=

*Hint:* Only the first condition that holds runs. Which one is it?

*Explanation:* 39.5 >= 37.5 is already true, so it prints “Fever” and never gets to check >= 39. The strictest condition (>= 39) must go first. Doubles can be compared with >=, and changing it to > doesn't change anything here.

> ES: Este código debería imprimir «Fiebre alta» para 39.5, pero imprime otra cosa. ¿Cuál es el problema? · ✅ La condición >= 37.5 va primero y también atrapa al 39.5

**condicionales-h1-v3** — This code should print “Big discount” for a purchase of 1500, but it prints something else. What's the problem?

```swift
let purchase = 1500
if purchase > 500 {
    print("Small discount")
} else if purchase > 1000 {
    print("Big discount")
} else {
    print("No discount")
}
```

- ✅ The > 500 condition comes first and also catches 1500
- ❌ It's missing an else if just for 1500
- ❌ An if can only have one else if
- ❌ You have to use >= instead of >

*Hint:* Does 1500 meet the first condition?

*Explanation:* 1500 > 500 is true, so it prints “Small discount” and skips the rest. You have to check > 1000 first. An if can have several else ifs, and >= doesn't change the result for 1500.

> ES: Este código debería imprimir «Descuento grande» para una compra de 1500, pero imprime otra cosa. ¿Cuál es el problema? · ✅ La condición > 500 va primero y también atrapa al 1500

### Difícil · Switch with ranges and default (`condicionales-h2`)

*Title (clave, sin traducir):* switch con rangos y default

**condicionales-h2-v1** — What does this code print?

```swift
let temperature = 15
switch temperature {
case ..<0:
    print("Freezing")
case 0..<15:
    print("Cold")
case 15...25:
    print("Mild")
default:
    print("Hot")
}
```

- ✅ Mild
- ❌ Cold
- ❌ Cold / Mild
- ❌ Hot

*Hint:* 0..<15 doesn't include 15; 15...25 does.

*Explanation:* 15 isn't in 0..<15 because ..< leaves out the last number. It is in 15...25, so it prints “Mild”. Swift only runs the first case that matches.

> ES: ¿Qué imprime este código? · ✅ Templado

**condicionales-h2-v2** — What does this code print?

```swift
let age = 13
switch age {
case 0..<3:
    print("Baby")
case 3..<13:
    print("Child")
case 13...17:
    print("Teenager")
default:
    print("Adult")
}
```

- ✅ Teenager
- ❌ Child
- ❌ Child / Teenager
- ❌ Adult

*Hint:* ..< doesn't include the last number; ... does.

*Explanation:* 3..<13 goes from 3 to 12, so 13 doesn't fit there. 13...17 includes 13, so it prints “Teenager”. Only one case runs.

> ES: ¿Qué imprime este código? · ✅ Adolescente

**condicionales-h2-v3** — What does this code print?

```swift
let points = 70
switch points {
case ..<50:
    print("Failed")
case 50..<70:
    print("Fair")
case 70..<90:
    print("Good")
default:
    print("Excellent")
}
```

- ✅ Good
- ❌ Fair
- ❌ Fair / Good
- ❌ Excellent

*Hint:* Check whether 70 is included in 50..<70.

*Explanation:* 50..<70 goes up to 69, so 70 doesn't fit. 70..<90 starts at 70, so it prints “Good”.

> ES: ¿Qué imprime este código? · ✅ Bien

## Loops (bloque 1)

*Repeat code with for-in, while, and repeat-while* — ES: Ciclos

### Fácil · For-in with a closed range (`ciclos-e1`)

*Title (clave, sin traducir):* for-in con rango cerrado · *docChunk:* `for-in-02`

**ciclos-e1-v1** — Which numbers does this code print, in order?

```swift
for n in 1...4 {
    print(n)
}
```

- ✅ 1, 2, 3, 4
- ❌ 1, 2, 3
- ❌ 0, 1, 2, 3, 4
- ❌ 2, 3, 4

*Hint:* The ... operator includes the last number of the range.

*Explanation:* The closed range 1...4 goes from 1 to 4 and includes both ends, so it prints 1, 2, 3, 4.

> ES: ¿Qué números imprime este código, en orden? · ✅ 1, 2, 3, 4

**ciclos-e1-v2** — Which numbers does this code print, in order?

```swift
for i in 2...5 {
    print(i)
}
```

- ✅ 2, 3, 4, 5
- ❌ 2, 3, 4
- ❌ 1, 2, 3, 4, 5
- ❌ 3, 4, 5

*Hint:* The ... operator includes the last number of the range.

*Explanation:* The closed range 2...5 goes from 2 to 5 and includes both ends, so it prints 2, 3, 4, 5.

> ES: ¿Qué números imprime este código, en orden? · ✅ 2, 3, 4, 5

**ciclos-e1-v3** — Which numbers does this code print, in order?

```swift
for number in 3...6 {
    print(number)
}
```

- ✅ 3, 4, 5, 6
- ❌ 3, 4, 5
- ❌ 2, 3, 4, 5, 6
- ❌ 4, 5, 6

*Hint:* The ... operator includes the last number of the range.

*Explanation:* The closed range 3...6 goes from 3 to 6 and includes both ends, so it prints 3, 4, 5, 6.

> ES: ¿Qué números imprime este código, en orden? · ✅ 3, 4, 5, 6

### Fácil · Half-open range ..< (`ciclos-e2`)

*Title (clave, sin traducir):* rango semiabierto ..< · *docChunk:* `for-in-02`

**ciclos-e2-v1** — Which numbers does this code print, in order?

```swift
for i in 0..<4 {
    print(i)
}
```

- ✅ 0, 1, 2, 3
- ❌ 0, 1, 2, 3, 4
- ❌ 1, 2, 3, 4
- ❌ 0, 1, 2

*Hint:* ..< stops right before the last number.

*Explanation:* The half-open range 0..<4 includes 0 but not 4, so it prints 0, 1, 2, 3.

> ES: ¿Qué números imprime este código, en orden? · ✅ 0, 1, 2, 3

**ciclos-e2-v2** — Which numbers does this code print, in order?

```swift
for n in 1..<5 {
    print(n)
}
```

- ✅ 1, 2, 3, 4
- ❌ 1, 2, 3, 4, 5
- ❌ 2, 3, 4, 5
- ❌ 1, 2, 3

*Hint:* ..< stops right before the last number.

*Explanation:* The half-open range 1..<5 includes 1 but not 5, so it prints 1, 2, 3, 4.

> ES: ¿Qué números imprime este código, en orden? · ✅ 1, 2, 3, 4

**ciclos-e2-v3** — Which numbers does this code print, in order?

```swift
for step in 2..<6 {
    print(step)
}
```

- ✅ 2, 3, 4, 5
- ❌ 2, 3, 4, 5, 6
- ❌ 3, 4, 5, 6
- ❌ 2, 3, 4

*Hint:* ..< stops right before the last number.

*Explanation:* The half-open range 2..<6 includes 2 but not 6, so it prints 2, 3, 4, 5.

> ES: ¿Qué números imprime este código, en orden? · ✅ 2, 3, 4, 5

### Fácil · Basic while for counting (`ciclos-e3`)

*Title (clave, sin traducir):* while básico para contar · *docChunk:* `while-01`

**ciclos-e3-v1** — Which numbers does this code print, in order?

```swift
var counter = 1
while counter <= 4 {
    print(counter)
    counter += 1
}
```

- ✅ 1, 2, 3, 4
- ❌ 1, 2, 3
- ❌ 2, 3, 4, 5
- ❌ 1, 2, 3, 4, 5

*Hint:* The condition is checked before each pass, and <= lets the limit value through.

*Explanation:* First it prints counter and then adds 1 to it. The loop keeps going while counter <= 4, so it prints 1, 2, 3, 4 and stops when counter is 5.

> ES: ¿Qué números imprime este código, en orden? · ✅ 1, 2, 3, 4

**ciclos-e3-v2** — Which numbers does this code print, in order?

```swift
var laps = 3
while laps <= 6 {
    print(laps)
    laps += 1
}
```

- ✅ 3, 4, 5, 6
- ❌ 3, 4, 5
- ❌ 4, 5, 6, 7
- ❌ 3, 4, 5, 6, 7

*Hint:* The condition is checked before each pass, and <= lets the limit value through.

*Explanation:* First it prints laps and then adds 1 to it. The loop keeps going while laps <= 6, so it prints 3, 4, 5, 6 and stops when laps is 7.

> ES: ¿Qué números imprime este código, en orden? · ✅ 3, 4, 5, 6

**ciclos-e3-v3** — Which numbers does this code print, in order?

```swift
var step = 5
while step <= 8 {
    print(step)
    step += 1
}
```

- ✅ 5, 6, 7, 8
- ❌ 5, 6, 7
- ❌ 6, 7, 8, 9
- ❌ 5, 6, 7, 8, 9

*Hint:* The condition is checked before each pass, and <= lets the limit value through.

*Explanation:* First it prints step and then adds 1 to it. The loop keeps going while step <= 8, so it prints 5, 6, 7, 8 and stops when step is 9.

> ES: ¿Qué números imprime este código, en orden? · ✅ 5, 6, 7, 8

### Fácil · Basic repeat-while (`ciclos-e4`)

*Title (clave, sin traducir):* repeat-while básico · *docChunk:* `while-03`

**ciclos-e4-v1** — How many times is "Hello" printed?

```swift
var n = 0
repeat {
    print("Hello")
    n += 1
} while n < 3
```

- ✅ 3 times
- ❌ 2 times
- ❌ 4 times
- ❌ 1 time

*Hint:* repeat runs the block first and checks the condition at the end of each pass.

*Explanation:* n starts at 0 and goes up by 1. At the end of each pass n < 3 is checked; when n reaches 3 the loop ends. 3 times in total.

> ES: ¿Cuántas veces se imprime "Hola"? · ✅ 3 veces

**ciclos-e4-v2** — How many times is "Hello" printed?

```swift
var attempt = 1
repeat {
    print("Hello")
    attempt += 1
} while attempt < 5
```

- ✅ 4 times
- ❌ 3 times
- ❌ 5 times
- ❌ 1 time

*Hint:* repeat runs the block first and checks the condition at the end of each pass.

*Explanation:* attempt starts at 1 and goes up by 1. At the end of each pass attempt < 5 is checked; when attempt reaches 5 the loop ends. 4 times in total.

> ES: ¿Cuántas veces se imprime "Hola"? · ✅ 4 veces

**ciclos-e4-v3** — How many times is "Hello" printed?

```swift
var round = 5
repeat {
    print("Hello")
    round += 1
} while round < 10
```

- ✅ 5 times
- ❌ 4 times
- ❌ 6 times
- ❌ 1 time

*Hint:* repeat runs the block first and checks the condition at the end of each pass.

*Explanation:* round starts at 5 and goes up by 1. At the end of each pass round < 10 is checked; when round reaches 10 the loop ends. 5 times in total.

> ES: ¿Cuántas veces se imprime "Hola"? · ✅ 5 veces

### Intermedio · Find the loop's mistake (`ciclos-m1`)

*Title (clave, sin traducir):* encontrar el error que causa un ciclo infinito

**ciclos-m1-v1** — This loop should print 1 to 5, but it never ends. Which line is missing inside the while, after the print?

```swift
var counter = 1
while counter <= 5 {
    print(counter)
}
```

- ✅ counter += 1
- ❌ counter -= 1
- ❌ counter = 1
- ❌ print(counter + 1)

*Hint:* For the loop to end, something inside it has to bring the variable closer to the limit.

*Explanation:* Without counter += 1, counter stays at 1 and counter <= 5 is always true. counter -= 1 moves it away from the limit, counter = 1 resets it on every pass, and print(counter + 1) only prints: it doesn't change the variable.

> ES: Este ciclo debería imprimir del 1 al 5, pero nunca termina. ¿Qué línea falta dentro del while, después del print? · ✅ contador += 1

**ciclos-m1-v2** — This loop should print 1 to 3, but it never ends. Which line is missing inside the while, after the print?

```swift
var laps = 1
while laps <= 3 {
    print(laps)
}
```

- ✅ laps += 1
- ❌ laps -= 1
- ❌ laps = 1
- ❌ print(laps + 1)

*Hint:* For the loop to end, something inside it has to bring the variable closer to the limit.

*Explanation:* Without laps += 1, laps stays at 1 and laps <= 3 is always true. laps -= 1 moves it away from the limit, laps = 1 resets it on every pass, and print(laps + 1) only prints: it doesn't change the variable.

> ES: Este ciclo debería imprimir del 1 al 3, pero nunca termina. ¿Qué línea falta dentro del while, después del print? · ✅ vueltas += 1

**ciclos-m1-v3** — This loop should print 1 to 10, but it never ends. Which line is missing inside the while, after the print?

```swift
var step = 1
while step <= 10 {
    print(step)
}
```

- ✅ step += 1
- ❌ step -= 1
- ❌ step = 1
- ❌ print(step + 1)

*Hint:* For the loop to end, something inside it has to bring the variable closer to the limit.

*Explanation:* Without step += 1, step stays at 1 and step <= 10 is always true. step -= 1 moves it away from the limit, step = 1 resets it on every pass, and print(step + 1) only prints: it doesn't change the variable.

> ES: Este ciclo debería imprimir del 1 al 10, pero nunca termina. ¿Qué línea falta dentro del while, después del print? · ✅ paso += 1

**ciclos-m1-v4** — This loop should print 2 to 6, but it never ends. Which line is missing inside the while, after the print?

```swift
var level = 2
while level <= 6 {
    print(level)
}
```

- ✅ level += 1
- ❌ level -= 1
- ❌ level = 2
- ❌ print(level + 1)

*Hint:* For the loop to end, something inside it has to bring the variable closer to the limit.

*Explanation:* Without level += 1, level stays at 2 and level <= 6 is always true. level -= 1 moves it away from the limit, level = 2 resets it on every pass, and print(level + 1) only prints: it doesn't change the variable.

> ES: Este ciclo debería imprimir del 2 al 6, pero nunca termina. ¿Qué línea falta dentro del while, después del print? · ✅ nivel += 1

**ciclos-m1-v5** — This loop should print 0 to 4, but it never ends. Which line is missing inside the while, after the print?

```swift
var attempt = 0
while attempt <= 4 {
    print(attempt)
}
```

- ✅ attempt += 1
- ❌ attempt -= 1
- ❌ attempt = 0
- ❌ print(attempt + 1)

*Hint:* For the loop to end, something inside it has to bring the variable closer to the limit.

*Explanation:* Without attempt += 1, attempt stays at 0 and attempt <= 4 is always true. attempt -= 1 moves it away from the limit, attempt = 0 resets it on every pass, and print(attempt + 1) only prints: it doesn't change the variable.

> ES: Este ciclo debería imprimir del 0 al 4, pero nunca termina. ¿Qué línea falta dentro del while, después del print? · ✅ intento += 1

### Intermedio · while vs repeat-while (`ciclos-m2`)

*Title (clave, sin traducir):* while vs repeat-while con la condición falsa desde el inicio

**ciclos-m2-v1** — What does this code print?

```swift
var a = 10
while a < 5 {
    print("one")
    a += 1
}
var b = 10
repeat {
    print("two")
    b += 1
} while b < 5
```

- ✅ Only “two”, once
- ❌ Nothing
- ❌ “one” and “two”, once each
- ❌ Only “one”, once

*Hint:* while checks the condition before going in; repeat-while checks it at the end.

*Explanation:* The condition is false from the start (10 < 5 is false). while doesn't go in even once, but repeat-while runs its block once before checking the condition, so only “two” is printed.

> ES: ¿Qué imprime este código? · ✅ Solo «dos», una vez

**ciclos-m2-v2** — What does this code print?

```swift
var x = 7
while x < 3 {
    print("while")
    x += 1
}
var y = 7
repeat {
    print("repeat")
    y += 1
} while y < 3
```

- ✅ Only “repeat”, once
- ❌ Nothing
- ❌ “while” and “repeat”, once each
- ❌ Only “while”, once

*Hint:* while checks the condition before going in; repeat-while checks it at the end.

*Explanation:* The condition is false from the start (7 < 3 is false). while doesn't go in even once, but repeat-while runs its block once before checking the condition, so only “repeat” is printed.

> ES: ¿Qué imprime este código? · ✅ Solo «repeat», una vez

**ciclos-m2-v3** — What does this code print?

```swift
var m = 20
while m < 10 {
    print("Hello")
    m += 1
}
var n = 20
repeat {
    print("Goodbye")
    n += 1
} while n < 10
```

- ✅ Only “Goodbye”, once
- ❌ Nothing
- ❌ “Hello” and “Goodbye”, once each
- ❌ Only “Hello”, once

*Hint:* while checks the condition before going in; repeat-while checks it at the end.

*Explanation:* The condition is false from the start (20 < 10 is false). while doesn't go in even once, but repeat-while runs its block once before checking the condition, so only “Goodbye” is printed.

> ES: ¿Qué imprime este código? · ✅ Solo «Adiós», una vez

**ciclos-m2-v4** — What does this code print?

```swift
var p = 6
while p < 6 {
    print("A")
    p += 1
}
var q = 6
repeat {
    print("B")
    q += 1
} while q < 6
```

- ✅ Only “B”, once
- ❌ Nothing
- ❌ “A” and “B”, once each
- ❌ Only “A”, once

*Hint:* while checks the condition before going in; repeat-while checks it at the end.

*Explanation:* The condition is false from the start (6 < 6 is false). while doesn't go in even once, but repeat-while runs its block once before checking the condition, so only “B” is printed.

> ES: ¿Qué imprime este código? · ✅ Solo «B», una vez

**ciclos-m2-v5** — What does this code print?

```swift
var c = 9
while c < 2 {
    print("first")
    c += 1
}
var d = 9
repeat {
    print("second")
    d += 1
} while d < 2
```

- ✅ Only “second”, once
- ❌ Nothing
- ❌ “first” and “second”, once each
- ❌ Only “first”, once

*Hint:* while checks the condition before going in; repeat-while checks it at the end.

*Explanation:* The condition is false from the start (9 < 2 is false). while doesn't go in even once, but repeat-while runs its block once before checking the condition, so only “second” is printed.

> ES: ¿Qué imprime este código? · ✅ Solo «segundo», una vez

### Difícil · Predict the output with break and continue (`ciclos-h1`)

*Title (clave, sin traducir):* predecir la salida con break y continue

**ciclos-h1-v1** — Which numbers does this code print, in order?

```swift
for n in 1...6 {
    if n == 2 { continue }
    if n == 5 { break }
    print(n)
}
```

- ✅ 1, 3, 4
- ❌ 1, 3, 4, 6
- ❌ 1, 2, 3, 4
- ❌ 1, 3, 4, 5

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When n is 2, continue skips the print and moves on to the next pass. When it's 5, break ends the loop before printing, so 6 is never reached. It prints 1, 3, 4.

> ES: ¿Qué números imprime este código, en orden? · ✅ 1, 3, 4

**ciclos-h1-v2** — Which numbers does this code print, in order?

```swift
for i in 2...7 {
    if i == 3 { continue }
    if i == 6 { break }
    print(i)
}
```

- ✅ 2, 4, 5
- ❌ 2, 4, 5, 7
- ❌ 2, 3, 4, 5
- ❌ 2, 4, 5, 6

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When i is 3, continue skips the print and moves on to the next pass. When it's 6, break ends the loop before printing, so 7 is never reached. It prints 2, 4, 5.

> ES: ¿Qué números imprime este código, en orden? · ✅ 2, 4, 5

**ciclos-h1-v3** — Which numbers does this code print, in order?

```swift
for x in 3...8 {
    if x == 4 { continue }
    if x == 7 { break }
    print(x)
}
```

- ✅ 3, 5, 6
- ❌ 3, 5, 6, 8
- ❌ 3, 4, 5, 6
- ❌ 3, 5, 6, 7

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When x is 4, continue skips the print and moves on to the next pass. When it's 7, break ends the loop before printing, so 8 is never reached. It prints 3, 5, 6.

> ES: ¿Qué números imprime este código, en orden? · ✅ 3, 5, 6

**ciclos-h1-v4** — Which numbers does this code print, in order?

```swift
for number in 0...5 {
    if number == 1 { continue }
    if number == 4 { break }
    print(number)
}
```

- ✅ 0, 2, 3
- ❌ 0, 2, 3, 5
- ❌ 0, 1, 2, 3
- ❌ 0, 2, 3, 4

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When number is 1, continue skips the print and moves on to the next pass. When it's 4, break ends the loop before printing, so 5 is never reached. It prints 0, 2, 3.

> ES: ¿Qué números imprime este código, en orden? · ✅ 0, 2, 3

**ciclos-h1-v5** — Which numbers does this code print, in order?

```swift
for value in 4...9 {
    if value == 5 { continue }
    if value == 8 { break }
    print(value)
}
```

- ✅ 4, 6, 7
- ❌ 4, 6, 7, 9
- ❌ 4, 5, 6, 7
- ❌ 4, 6, 7, 8

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When value is 5, continue skips the print and moves on to the next pass. When it's 8, break ends the loop before printing, so 9 is never reached. It prints 4, 6, 7.

> ES: ¿Qué números imprime este código, en orden? · ✅ 4, 6, 7

**ciclos-h1-v6** — Which numbers does this code print, in order?

```swift
for k in 5...10 {
    if k == 6 { continue }
    if k == 9 { break }
    print(k)
}
```

- ✅ 5, 7, 8
- ❌ 5, 7, 8, 10
- ❌ 5, 6, 7, 8
- ❌ 5, 7, 8, 9

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When k is 6, continue skips the print and moves on to the next pass. When it's 9, break ends the loop before printing, so 10 is never reached. It prints 5, 7, 8.

> ES: ¿Qué números imprime este código, en orden? · ✅ 5, 7, 8

**ciclos-h1-v7** — Which numbers does this code print, in order?

```swift
for num in 10...15 {
    if num == 11 { continue }
    if num == 14 { break }
    print(num)
}
```

- ✅ 10, 12, 13
- ❌ 10, 12, 13, 15
- ❌ 10, 11, 12, 13
- ❌ 10, 12, 13, 14

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When num is 11, continue skips the print and moves on to the next pass. When it's 14, break ends the loop before printing, so 15 is never reached. It prints 10, 12, 13.

> ES: ¿Qué números imprime este código, en orden? · ✅ 10, 12, 13

**ciclos-h1-v8** — Which numbers does this code print, in order?

```swift
for j in 6...11 {
    if j == 7 { continue }
    if j == 10 { break }
    print(j)
}
```

- ✅ 6, 8, 9
- ❌ 6, 8, 9, 11
- ❌ 6, 7, 8, 9
- ❌ 6, 8, 9, 10

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When j is 7, continue skips the print and moves on to the next pass. When it's 10, break ends the loop before printing, so 11 is never reached. It prints 6, 8, 9.

> ES: ¿Qué números imprime este código, en orden? · ✅ 6, 8, 9

**ciclos-h1-v9** — Which numbers does this code print, in order?

```swift
for step in 7...12 {
    if step == 8 { continue }
    if step == 11 { break }
    print(step)
}
```

- ✅ 7, 9, 10
- ❌ 7, 9, 10, 12
- ❌ 7, 8, 9, 10
- ❌ 7, 9, 10, 11

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When step is 8, continue skips the print and moves on to the next pass. When it's 11, break ends the loop before printing, so 12 is never reached. It prints 7, 9, 10.

> ES: ¿Qué números imprime este código, en orden? · ✅ 7, 9, 10

**ciclos-h1-v10** — Which numbers does this code print, in order?

```swift
for item in 20...25 {
    if item == 21 { continue }
    if item == 24 { break }
    print(item)
}
```

- ✅ 20, 22, 23
- ❌ 20, 22, 23, 25
- ❌ 20, 21, 22, 23
- ❌ 20, 22, 23, 24

*Hint:* continue only skips to the next pass; break ends the whole loop.

*Explanation:* When item is 21, continue skips the print and moves on to the next pass. When it's 24, break ends the loop before printing, so 25 is never reached. It prints 20, 22, 23.

> ES: ¿Qué números imprime este código, en orden? · ✅ 20, 22, 23

### Difícil · Accumulator: add only the even numbers in a range (`ciclos-h2`)

*Title (clave, sin traducir):* acumulador: sumar solo los pares de un rango

**ciclos-h2-v1** — What is the value of sum when the loop ends?

```swift
var sum = 0
for n in 1...6 {
    if n % 2 == 0 {
        sum += n
    }
}
```

- ✅ 12
- ❌ 21
- ❌ 9
- ❌ 6

*Hint:* n % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 1 and 6 the even numbers are 2, 4, and 6. Only those pass the if, so sum = 2 + 4 + 6 = 12.

> ES: ¿Cuánto vale suma al terminar el ciclo? · ✅ 12

**ciclos-h2-v2** — What is the value of total when the loop ends?

```swift
var total = 0
for i in 3...8 {
    if i % 2 == 0 {
        total += i
    }
}
```

- ✅ 18
- ❌ 33
- ❌ 15
- ❌ 10

*Hint:* i % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 3 and 8 the even numbers are 4, 6, and 8. Only those pass the if, so total = 4 + 6 + 8 = 18.

> ES: ¿Cuánto vale total al terminar el ciclo? · ✅ 18

**ciclos-h2-v3** — What is the value of accumulated when the loop ends?

```swift
var accumulated = 0
for x in 5...10 {
    if x % 2 == 0 {
        accumulated += x
    }
}
```

- ✅ 24
- ❌ 45
- ❌ 21
- ❌ 14

*Hint:* x % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 5 and 10 the even numbers are 6, 8, and 10. Only those pass the if, so accumulated = 6 + 8 + 10 = 24.

> ES: ¿Cuánto vale acumulado al terminar el ciclo? · ✅ 24

**ciclos-h2-v4** — What is the value of sum when the loop ends?

```swift
var sum = 0
for number in 7...12 {
    if number % 2 == 0 {
        sum += number
    }
}
```

- ✅ 30
- ❌ 57
- ❌ 27
- ❌ 18

*Hint:* number % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 7 and 12 the even numbers are 8, 10, and 12. Only those pass the if, so sum = 8 + 10 + 12 = 30.

> ES: ¿Cuánto vale suma al terminar el ciclo? · ✅ 30

**ciclos-h2-v5** — What is the value of result when the loop ends?

```swift
var result = 0
for n in 9...14 {
    if n % 2 == 0 {
        result += n
    }
}
```

- ✅ 36
- ❌ 69
- ❌ 33
- ❌ 22

*Hint:* n % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 9 and 14 the even numbers are 10, 12, and 14. Only those pass the if, so result = 10 + 12 + 14 = 36.

> ES: ¿Cuánto vale resultado al terminar el ciclo? · ✅ 36

**ciclos-h2-v6** — What is the value of total when the loop ends?

```swift
var total = 0
for value in 11...16 {
    if value % 2 == 0 {
        total += value
    }
}
```

- ✅ 42
- ❌ 81
- ❌ 39
- ❌ 26

*Hint:* value % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 11 and 16 the even numbers are 12, 14, and 16. Only those pass the if, so total = 12 + 14 + 16 = 42.

> ES: ¿Cuánto vale total al terminar el ciclo? · ✅ 42

**ciclos-h2-v7** — What is the value of sum when the loop ends?

```swift
var sum = 0
for k in 13...18 {
    if k % 2 == 0 {
        sum += k
    }
}
```

- ✅ 48
- ❌ 93
- ❌ 45
- ❌ 30

*Hint:* k % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 13 and 18 the even numbers are 14, 16, and 18. Only those pass the if, so sum = 14 + 16 + 18 = 48.

> ES: ¿Cuánto vale suma al terminar el ciclo? · ✅ 48

**ciclos-h2-v8** — What is the value of accumulated when the loop ends?

```swift
var accumulated = 0
for i in 15...20 {
    if i % 2 == 0 {
        accumulated += i
    }
}
```

- ✅ 54
- ❌ 105
- ❌ 51
- ❌ 34

*Hint:* i % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 15 and 20 the even numbers are 16, 18, and 20. Only those pass the if, so accumulated = 16 + 18 + 20 = 54.

> ES: ¿Cuánto vale acumulado al terminar el ciclo? · ✅ 54

**ciclos-h2-v9** — What is the value of result when the loop ends?

```swift
var result = 0
for x in 17...22 {
    if x % 2 == 0 {
        result += x
    }
}
```

- ✅ 60
- ❌ 117
- ❌ 57
- ❌ 38

*Hint:* x % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 17 and 22 the even numbers are 18, 20, and 22. Only those pass the if, so result = 18 + 20 + 22 = 60.

> ES: ¿Cuánto vale resultado al terminar el ciclo? · ✅ 60

**ciclos-h2-v10** — What is the value of total when the loop ends?

```swift
var total = 0
for n in 19...24 {
    if n % 2 == 0 {
        total += n
    }
}
```

- ✅ 66
- ❌ 129
- ❌ 63
- ❌ 42

*Hint:* n % 2 == 0 is only true for even numbers, and ... includes the last number.

*Explanation:* Between 19 and 24 the even numbers are 20, 22, and 24. Only those pass the if, so total = 20 + 22 + 24 = 66.

> ES: ¿Cuánto vale total al terminar el ciclo? · ✅ 66

## Collections (bloque 1)

*Group data with Array, Dictionary, and Set* — ES: Colecciones

### Fácil · Access an array by index (`colecciones-e1`)

*Title (clave, sin traducir):* acceder a un array por índice (empieza en 0) · *docChunk:* `colecciones-01`

**colecciones-e1-v1** — What does this code print?

```swift
let fruits = ["apple", "pear", "grape", "kiwi"]
print(fruits[2])
```

- ✅ grape
- ❌ pear
- ❌ kiwi
- ❌ apple

*Hint:* The first element of an array is at index 0.

*Explanation:* Indices start at 0: apple is 0, pear is 1, grape is 2, and kiwi is 3.

> ES: ¿Qué imprime este código? · ✅ uva

**colecciones-e1-v2** — What does this code print?

```swift
let days = ["monday", "tuesday", "wednesday", "thursday"]
print(days[1])
```

- ✅ tuesday
- ❌ monday
- ❌ wednesday
- ❌ thursday

*Hint:* The first element of an array is at index 0.

*Explanation:* Indices start at 0: days[0] is monday and days[1] is tuesday. If you counted from 1 you'd pick monday.

> ES: ¿Qué imprime este código? · ✅ martes

**colecciones-e1-v3** — What does this code print?

```swift
let numbers = [10, 20, 30, 40, 50]
print(numbers[0] + numbers[3])
```

- ✅ 50
- ❌ 40
- ❌ 70
- ❌ Error: index 0 doesn't exist

*Hint:* numbers[0] is the first one. Which one is at index 3?

*Explanation:* numbers[0] is 10 and numbers[3] is 40 (the fourth element), so the sum is 50. 40 would come from counting from 1, and index 0 does exist: it's the first one.

> ES: ¿Qué imprime este código? · ✅ 50

### Fácil · Append and count (`colecciones-e2`)

*Title (clave, sin traducir):* append y count · *docChunk:* `colecciones-02`

**colecciones-e2-v1** — How many elements does tasks have at the end?

```swift
var tasks = ["read", "run"]
tasks.append("study")
tasks.append("sleep")
```

- ✅ 4 elements
- ❌ 2 elements
- ❌ 3 elements
- ❌ 5 elements

*Hint:* append adds an element to the end of the array; count tells you how many there are.

*Explanation:* The array starts with 2 elements and append adds 2 more: 4 in total.

> ES: ¿Cuántos elementos tiene tareas al final? · ✅ 4 elementos

**colecciones-e2-v2** — How many elements does names have at the end?

```swift
var names = ["Ana"]
names.append("Beto")
names.append("Caro")
```

- ✅ 3 elements
- ❌ 1 element
- ❌ 2 elements
- ❌ 4 elements

*Hint:* Each append adds one element to the end.

*Explanation:* It starts with 1 element and each append adds one more: 1 + 2 = 3.

> ES: ¿Cuántos elementos tiene nombres al final? · ✅ 3 elementos

**colecciones-e2-v3** — How many elements does groceries have at the end?

```swift
var groceries = ["bread", "milk", "eggs"]
groceries.append("coffee")
groceries.remove(at: 0)
```

- ✅ 3 elements
- ❌ 4 elements
- ❌ 2 elements
- ❌ 5 elements

*Hint:* append adds one and remove(at:) takes one away.

*Explanation:* It starts with 3, append brings it to 4, and remove(at: 0) removes the bread, so 3 are left: milk, eggs, and coffee.

> ES: ¿Cuántos elementos tiene compras al final? · ✅ 3 elementos

### Intermedio · Loop over an array and add up its elements (`colecciones-m1`)

*Title (clave, sin traducir):* recorrer un array y sumar sus elementos

**colecciones-m1-v1** — What does this code print?

```swift
let prices = [12, 5, 8, 20]
var total = 0
for price in prices {
    total += price
}
print(total)
```

- ✅ 45
- ❌ 20
- ❌ 4
- ❌ 12

*Hint:* On each pass, price takes the next value in the array.

*Explanation:* total keeps adding up each price: 12 + 5 + 8 + 20 = 45.

> ES: ¿Qué imprime este código? · ✅ 45

**colecciones-m1-v2** — What does this code print?

```swift
let goals = [2, 0, 3, 1]
var total = 0
for g in goals {
    total += g
}
print(total)
```

- ✅ 6
- ❌ 1
- ❌ 4
- ❌ 3

*Hint:* On each pass, total adds the current element.

*Explanation:* total goes 0 → 2 → 2 → 5 → 6. 1 would be just the last element, 4 is how many elements there are, and 3 is the largest one.

> ES: ¿Qué imprime este código? · ✅ 6

**colecciones-m1-v3** — What does this code print?

```swift
let quantities = [2, 3, 5]
var total = 0
for q in quantities {
    total += q * 10
}
print(total)
```

- ✅ 100
- ❌ 10
- ❌ 50
- ❌ 3

*Hint:* First each element is multiplied by 10, and then it's added.

*Explanation:* total adds 20, then 30, then 50: 100. 10 would be adding without multiplying, 50 just the last one, and 3 is the number of elements.

> ES: ¿Qué imprime este código? · ✅ 100

### Intermedio · Add and change values in a dictionary (`colecciones-m2`)

*Title (clave, sin traducir):* agregar y modificar valores en un diccionario

**colecciones-m2-v1** — What does inventory look like at the end?

```swift
var inventory = ["apples": 3, "pears": 5]
inventory["pears"] = 8
inventory["grapes"] = 2
```

- ✅ 3 pairs, and pears is 8
- ❌ 4 pairs, and pears is 8
- ❌ 3 pairs, and pears is 5
- ❌ 4 pairs, and pears is 13

*Hint:* Assigning to a key that already exists replaces its value; assigning to a new key adds it.

*Explanation:* inventory["pears"] = 8 replaces the 5 with 8 (it doesn't add another key). inventory["grapes"] = 2 adds a new key. 3 pairs are left: apples, pears, and grapes.

> ES: ¿Cómo queda inventario al final? · ✅ 3 pares, y peras vale 8

**colecciones-m2-v2** — What does ages look like at the end?

```swift
var ages = ["Ana": 20, "Luis": 22]
ages["Ana"] = 21
ages["Sofia"] = 19
```

- ✅ 3 pairs, and Ana is 21
- ❌ 2 pairs, and Ana is 21
- ❌ 3 pairs, and Ana is 20
- ❌ 4 pairs, and Ana is 21

*Hint:* A key that already exists gets replaced; a new one gets added.

*Explanation:* ages["Ana"] = 21 replaces the 20 (it doesn't create another pair) and ages["Sofia"] = 19 adds a new pair. 3 pairs are left.

> ES: ¿Cómo queda edades al final? · ✅ 3 pares, y Ana vale 21

**colecciones-m2-v3** — What does stock look like at the end?

```swift
var stock = ["pencil": 10, "eraser": 4]
stock["eraser"] = 0
stock["ruler"] = 7
stock["pencil"] = 12
```

- ✅ 3 pairs, and pencil is 12
- ❌ 5 pairs, and pencil is 12
- ❌ 3 pairs, and pencil is 22
- ❌ 2 pairs, and pencil is 10

*Hint:* Assigning to a key that already exists doesn't add: it replaces.

*Explanation:* eraser and pencil already existed, so their values are replaced (pencil goes from 10 to 12, not 22). ruler is new and gets added. 3 pairs are left; setting eraser to 0 doesn't delete it.

> ES: ¿Cómo queda stock al final? · ✅ 3 pares, y lápiz vale 12

### Intermedio · Insert elements into a Set (`colecciones-m3`)

*Title (clave, sin traducir):* Set no guarda repetidos

**colecciones-m3-v1** — How many elements does colors have at the end?

```swift
var colors: Set = ["red", "blue"]
colors.insert("green")
colors.insert("red")
colors.insert("blue")
```

- ✅ 3 elements
- ❌ 5 elements
- ❌ 2 elements
- ❌ 4 elements

*Hint:* A Set ignores the elements it already contains.

*Explanation:* Only “green” is new; “red” and “blue” were already there, so insert doesn't repeat them. 3 are left.

> ES: ¿Cuántos elementos tiene colores al final? · ✅ 3 elementos

**colecciones-m3-v2** — How many elements does tags have at the end?

```swift
var tags: Set = ["swift", "ios"]
tags.insert("xcode")
tags.insert("swift")
```

- ✅ 3 elements
- ❌ 4 elements
- ❌ 2 elements
- ❌ 1 element

*Hint:* A Set doesn't store repeated values.

*Explanation:* insert("xcode") adds a new element. insert("swift") does nothing because swift was already there. 3 are left.

> ES: ¿Cuántos elementos tiene etiquetas al final? · ✅ 3 elementos

**colecciones-m3-v3** — What does this code print?

```swift
var seen: Set<Int> = []
for n in [3, 1, 3, 2, 1] {
    seen.insert(n)
}
print(seen.count)
```

- ✅ 3
- ❌ 5
- ❌ 2
- ❌ 0

*Hint:* Count the different numbers that appear.

*Explanation:* 5 numbers are inserted, but 3 and 1 repeat and the Set stores them only once: 1, 2, and 3 are left.

> ES: ¿Qué imprime este código? · ✅ 3

### Difícil · Which line does it stop on? (`colecciones-h1`)

*Title (clave, sin traducir):* índice fuera de rango: qué línea falla

**colecciones-h1-v1** — This program compiles, but it stops with an error when it runs. On which line?

```swift
var grades = [8, 9, 7]
grades.append(10)       // line 2
print(grades[3])        // line 3
grades.remove(at: 0)    // line 4
print(grades[3])        // line 5
```

- ✅ Line 5
- ❌ Line 3
- ❌ Line 4
- ❌ Line 2

*Hint:* After each line, count how many elements the array has. The last valid index is count - 1.

*Explanation:* After append there are 4 elements (indices 0 to 3), so line 3 prints 10. remove(at: 0) leaves 3 elements (indices 0 to 2), which is why grades[3] on line 5 is out of range.

> ES: Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea? · ✅ Línea 5

**colecciones-h1-v2** — This program compiles, but it stops with an error when it runs. On which line?

```swift
let colors = ["red", "green", "blue"]
print(colors[0])                // line 2
print(colors[colors.count - 1]) // line 3
print(colors[colors.count])     // line 4
print(colors[1])                // line 5
```

- ✅ Line 4
- ❌ Line 3
- ❌ Line 5
- ❌ Line 2

*Hint:* If there are 3 elements, what's the last valid index?

*Explanation:* colors.count is 3, so the valid indices are 0, 1, and 2. colors[count - 1] is colors[2] and works; colors[count] is colors[3], which doesn't exist, and that's where it stops.

> ES: Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea? · ✅ Línea 4

**colecciones-h1-v3** — This program compiles, but it stops with an error when it runs. On which line?

```swift
var grades = [6, 9]
grades.remove(at: 0)    // line 2
print(grades[1])        // line 3
grades.append(7)        // line 4
print(grades[1])        // line 5
```

- ✅ Line 3
- ❌ Line 5
- ❌ Line 2
- ❌ Line 4

*Hint:* After remove(at: 0), how many elements are left?

*Explanation:* After removing the 6 only [9] is left, so the only valid index is 0 and grades[1] stops the program on line 3. Line 5 would work, but the program never gets there.

> ES: Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea? · ✅ Línea 3

### Difícil · Count frequencies with dict[k, default: 0] += 1 (`colecciones-h2`)

*Title (clave, sin traducir):* contar frecuencias con dict[k, default: 0] += 1

**colecciones-h2-v1** — What does this code print?

```swift
let votes = ["A", "B", "A", "C", "A", "B"]
var tally: [String: Int] = [:]
for vote in votes {
    tally[vote, default: 0] += 1
}
print(tally["A", default: 0], tally["B", default: 0], tally["C", default: 0])
```

- ✅ 3 2 1
- ❌ 1 1 1
- ❌ 2 1 0
- ❌ 0 0 0

*Hint:* default: 0 is only used the first time a key appears; after that it adds to the stored value.

*Explanation:* Each vote adds 1 to its letter; if the letter doesn't exist yet, it starts at 0. A appears 3 times, B 2 times, and C once.

> ES: ¿Qué imprime este código? · ✅ 3 2 1

**colecciones-h2-v2** — What does this code print?

```swift
let words = ["sun", "sea", "sun", "moon", "sun", "sea"]
var tally: [String: Int] = [:]
for w in words {
    tally[w, default: 0] += 1
}
print(tally["sun", default: 0], tally["sea", default: 0], tally["sky", default: 0])
```

- ✅ 3 2 0
- ❌ 3 2 1
- ❌ 1 1 0
- ❌ 3 2 nil

*Hint:* default: 0 gives 0 when the key doesn't exist.

*Explanation:* sun appears 3 times and sea 2 times. sky was never added, so tally["sky", default: 0] gives 0 instead of nil.

> ES: ¿Qué imprime este código? · ✅ 3 2 0

**colecciones-h2-v3** — What does this code print?

```swift
let rolls = [6, 2, 6, 6, 3, 2]
var times: [Int: Int] = [:]
for r in rolls {
    times[r, default: 0] += 1
}
print(times[6, default: 0], times[2, default: 0], times.count)
```

- ✅ 3 2 3
- ❌ 3 2 6
- ❌ 1 1 3
- ❌ 3 2 4

*Hint:* times.count counts the different keys, not the rolls.

*Explanation:* 6 comes up 3 times and 2 comes up 2 times. The different keys are 6, 2, and 3, so times.count is 3 (not 6, which is the number of rolls).

> ES: ¿Qué imprime este código? · ✅ 3 2 3

## Optionals (bloque 2)

*Handle values that might not exist* — ES: Opcionales

### Fácil · What Int? and nil mean (`opcionales-e1`)

*Title (clave, sin traducir):* qué significa Int? y nil · *docChunk:* `opcionales-01`

**opcionales-e1-v1** — What does this code print, in order?

```swift
var age: Int? = nil
print(age == nil)
age = 20
print(age == nil)
```

- ✅ true / false
- ❌ false / true
- ❌ true / true
- ❌ It doesn't compile: an Int can't be nil

*Hint:* Int? can store an Int or nil (no value).

*Explanation:* age starts with no value (nil), so the first comparison gives true. Then it's assigned 20 and it's no longer nil.

> ES: ¿Qué imprime este código, en orden? · ✅ true / false

**opcionales-e1-v2** — What does this code print, in order?

```swift
var phone: String? = "555-1234"
print(phone == nil)
phone = nil
print(phone == nil)
```

- ✅ false / true
- ❌ true / false
- ❌ false / false
- ❌ It doesn't compile: a String can't be nil

*Hint:* nil means “there's no value”. When is there no value?

*Explanation:* At first phone holds some text, so phone == nil is false. Then it's assigned nil and the comparison gives true. It can be nil because it's String? (optional), not String.

> ES: ¿Qué imprime este código, en orden? · ✅ false / true

**opcionales-e1-v3** — Which of these lines doesn't compile?

- ✅ var a: Int = nil
- ❌ var b: Int? = nil
- ❌ var c: Int? = 5
- ❌ var d: String? = nil

*Hint:* Only types with ? can store nil.

*Explanation:* Int without ? must always hold a number, so it doesn't accept nil. Int? and String? are optionals: they can store a value or nil.

> ES: ¿Cuál de estas líneas no compila? · ✅ var a: Int = nil

### Fácil · Default value with ?? (`opcionales-e2`)

*Title (clave, sin traducir):* valor por defecto con ?? · *docChunk:* `opcionales-02`

**opcionales-e2-v1** — What does this code print?

```swift
let nickname: String? = nil
let name = nickname ?? "Guest"
print("Hi, \(name)")
```

- ✅ Hi, Guest
- ❌ Hi, nil
- ❌ Hi, 
- ❌ Hi, Optional("Guest")

*Hint:* ?? uses the value on the left if it exists; if it's nil, it uses the one on the right.

*Explanation:* nickname is nil, so ?? uses "Guest". name is a regular String (not optional), which is why it prints without Optional(…).

> ES: ¿Qué imprime este código? · ✅ Hola, Invitado

**opcionales-e2-v2** — What does this code print?

```swift
let coupon: Int? = nil
let discount = coupon ?? 0
print("Discount: \(discount)")
```

- ✅ Discount: 0
- ❌ Discount: nil
- ❌ Discount: 
- ❌ Discount: Optional(0)

*Hint:* ?? uses the value on the right when the one on the left is nil.

*Explanation:* coupon is nil, so coupon ?? 0 gives 0. The result is no longer optional, which is why neither Optional(0) nor nil appears.

> ES: ¿Qué imprime este código? · ✅ Descuento: 0

**opcionales-e2-v3** — What does this code print?

```swift
let city: String? = "Boston"
let destination = city ?? "No destination"
print(destination)
```

- ✅ Boston
- ❌ No destination
- ❌ Optional("Boston")
- ❌ Boston No destination

*Hint:* The value on the right of ?? is only used if the optional is nil.

*Explanation:* city has a value, so ?? uses that value: Boston. "No destination" would only be used if city were nil, and destination is no longer optional, so Optional(...) isn't printed.

> ES: ¿Qué imprime este código? · ✅ Mérida

### Fácil · Basic if let (`opcionales-e3`)

*Title (clave, sin traducir):* if let básico · *docChunk:* `opcionales-03`

**opcionales-e3-v1** — What does this code print?

```swift
let pet: String? = "Rex"
if let name = pet {
    print("Your pet is \(name)")
} else {
    print("You don't have a pet")
}
```

- ✅ Your pet is Rex
- ❌ You don't have a pet
- ❌ Your pet is Optional("Rex")
- ❌ Your pet is nil

*Hint:* if let takes the value out of the optional only if it isn't nil.

*Explanation:* pet has a value, so if let stores it in name (without Optional) and runs the first block.

> ES: ¿Qué imprime este código? · ✅ Tu mascota es Firulais

**opcionales-e3-v2** — What does this code print?

```swift
let score: Int? = nil
if let s = score {
    print("Score: \(s)")
} else {
    print("No score")
}
```

- ✅ No score
- ❌ Score: nil
- ❌ Score: 0
- ❌ Nothing

*Hint:* if let only goes into the first block if the optional has a value.

*Explanation:* score is nil, so if let can't take out any value and the else runs. It doesn't turn into 0, and nil isn't printed.

> ES: ¿Qué imprime este código? · ✅ Sin puntaje

**opcionales-e3-v3** — What does this code print?

```swift
let email: String? = "ana@mail.com"
if let email {
    print("Send to \(email)")
} else {
    print("Email is missing")
}
```

- ✅ Send to ana@mail.com
- ❌ Email is missing
- ❌ Send to Optional("ana@mail.com")
- ❌ It doesn't compile: the = is missing after if let email

*Hint:* if let email is the short form of if let email = email.

*Explanation:* email has a value, so it goes into the first block, where email is no longer optional: the text prints without Optional. The short form if let email does compile.

> ES: ¿Qué imprime este código? · ✅ Enviar a ana@mail.com

### Intermedio · Guard let with an early exit (`opcionales-m1`)

*Title (clave, sin traducir):* guard let con salida temprana

**opcionales-m1-v1** — What does this code print, in order?

```swift
let entries: [String?] = ["Ana", nil, "Luis"]
for entry in entries {
    guard let name = entry else {
        print("No name")
        continue
    }
    print("Hi, \(name)")
}
```

- ✅ Hi, Ana / No name / Hi, Luis
- ❌ Hi, Ana / No name
- ❌ Hi, Ana / Hi, nil / Hi, Luis
- ❌ Hi, Ana / Hi, Luis

*Hint:* If the optional is nil, guard runs its else, which has to leave that point (here, with continue).

*Explanation:* For "Ana" and "Luis", guard let takes out the value and the greeting prints. For nil it goes into the else: it prints “No name” and continue moves on to the next element without ending the loop.

> ES: ¿Qué imprime este código, en orden? · ✅ Hola, Ana / Sin nombre / Hola, Luis

**opcionales-m1-v2** — What does this code print, in order?

```swift
let ages: [Int?] = [18, nil, 30, nil]
var sum = 0
for age in ages {
    guard let a = age else {
        print("Missing an age")
        continue
    }
    sum += a
}
print(sum)
```

- ✅ Missing an age / Missing an age / 48
- ❌ Missing an age / 48
- ❌ 48
- ❌ Missing an age / Missing an age / 0

*Hint:* continue skips to the next pass; it doesn't end the loop.

*Explanation:* There are two nils, so the else runs twice. The values 18 and 30 do pass the guard and get added: 48.

> ES: ¿Qué imprime este código, en orden? · ✅ Falta una edad / Falta una edad / 48

**opcionales-m1-v3** — What does this code print, in order?

```swift
let codes: [String?] = [nil, "A1", "B2"]
for code in codes {
    guard let c = code else {
        print("Empty code")
        break
    }
    print("Code \(c)")
}
print("Done")
```

- ✅ Empty code / Done
- ❌ Empty code / Code A1 / Code B2 / Done
- ❌ Done
- ❌ Code A1 / Code B2 / Done

*Hint:* Here the else uses break, not continue.

*Explanation:* The first element is nil, so it prints “Empty code” and break ends the whole loop. A1 and B2 are never checked; then “Done” is printed.

> ES: ¿Qué imprime este código, en orden? · ✅ Código vacío / Fin

### Intermedio · Convert text to a number (`opcionales-m2`)

*Title (clave, sin traducir):* Int("abc") devuelve nil

**opcionales-m2-v1** — What does this code print?

```swift
let a = Int("15")
let b = Int("abc")
let c = Int("7.5")
print(a ?? -1, b ?? -1, c ?? -1)
```

- ✅ 15 -1 -1
- ❌ 15 -1 7
- ❌ 15 0 7
- ❌ 15 -1 7.5

*Hint:* Int(text) returns nil if the text isn't a whole number written exactly as is.

*Explanation:* "15" becomes 15. "abc" isn't a number and "7.5" has decimals, so both give nil, and ?? replaces them with -1.

> ES: ¿Qué imprime este código? · ✅ 15 -1 -1

**opcionales-m2-v2** — What does this code print?

```swift
let a = Int("42")
let b = Int(" 8")
let c = Int("-3")
print(a ?? 0, b ?? 0, c ?? 0)
```

- ✅ 42 0 -3
- ❌ 42 8 -3
- ❌ 42 8 0
- ❌ 42 0 0

*Hint:* Int(text) only works if the text is exactly a whole number.

*Explanation:* "42" and "-3" are valid integers. " 8" starts with a space, so Int(" 8") gives nil and ?? 0 changes it to 0.

> ES: ¿Qué imprime este código? · ✅ 42 0 -3

**opcionales-m2-v3** — What does this code print?

```swift
let input = "twelve"
let number = Int(input) ?? 0
print(number + 1)
```

- ✅ 1
- ❌ 13
- ❌ twelve1
- ❌ It doesn't compile: Int doesn't accept text

*Hint:* Int("twelve") can't read numbers written out in words.

*Explanation:* Int("twelve") gives nil, so ?? 0 leaves number at 0 and it prints 0 + 1 = 1. Int(text) does compile: it returns an optional.

> ES: ¿Qué imprime este código? · ✅ 1

### Intermedio · Why does the program stop? (`opcionales-m3`)

*Title (clave, sin traducir):* encontrar el ! que hace fallar el programa

**opcionales-m3-v1** — This program compiles, but it stops with an error when it runs. On which line?

```swift
let texts = ["8", "12", "three"]
let a = Int(texts[0])!    // line 2
let b = Int(texts[1])!    // line 3
let c = Int(texts[2])!    // line 4
print(a + b + c)          // line 5
```

- ✅ Line 4
- ❌ Line 2
- ❌ Line 3
- ❌ Line 5

*Hint:* ! forces the value out; if the optional is nil, the program stops.

*Explanation:* Int("8") and Int("12") do give numbers. Int("three") gives nil, and the ! on line 4 tries to take out a value that doesn't exist. Using ?? or if let would avoid the error.

> ES: Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea? · ✅ Línea 4

**opcionales-m3-v2** — This program compiles, but it stops with an error when it runs. On which line?

```swift
let prices = ["coffee": 30, "tea": 25]
let a = prices["coffee"]!   // line 2
let b = prices["juice"]!    // line 3
let c = prices["tea"]!      // line 4
print(a + b + c)            // line 5
```

- ✅ Line 3
- ❌ Line 2
- ❌ Line 4
- ❌ Line 5

*Hint:* Reading a dictionary with a key that doesn't exist gives nil.

*Explanation:* "juice" isn't in the dictionary, so prices["juice"] is nil and the ! stops the program on line 3. coffee and tea do exist.

> ES: Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea? · ✅ Línea 3

**opcionales-m3-v3** — This program compiles, but it stops with an error when it runs. On which line?

```swift
var nickname: String? = "Joe"
print(nickname!)         // line 2
nickname = nil           // line 3
print(nickname ?? "-")   // line 4
print(nickname!)         // line 5
```

- ✅ Line 5
- ❌ Line 2
- ❌ Line 3
- ❌ Line 4

*Hint:* ! only fails if the value is nil at that moment.

*Explanation:* On line 2 nickname is "Joe", so ! works. Assigning nil (line 3) isn't an error, and ?? (line 4) handles it. On line 5, ! finds nil and stops the program.

> ES: Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea? · ✅ Línea 5

### Difícil · Predict the output combining if let, guard let, and ?? (`opcionales-h1`)

*Title (clave, sin traducir):* predecir la salida combinando if let, guard let y ??

**opcionales-h1-v1** — What does this code print, in order?

```swift
let prices: [String: Int] = ["coffee": 30, "tea": 25]
let order = ["coffee", "juice", "tea"]
var total = 0
for product in order {
    guard let price = prices[product] else {
        print("No \(product)")
        continue
    }
    total += price
}
let discount: Int? = nil
print(total - (discount ?? 5))
```

- ✅ No juice / 50
- ❌ No juice / 55
- ❌ No juice / 25
- ❌ Only “50”

*Hint:* guard leaves the current pass with continue; ?? uses the value on the right when the optional is nil.

*Explanation:* “juice” isn't in prices, so guard prints “No juice” and continue moves on to the next product. total = 30 + 25 = 55. discount is nil, so ?? uses 5: 55 - 5 = 50.

> ES: ¿Qué imprime este código, en orden? · ✅ No hay jugo / 50

**opcionales-h1-v2** — What does this code print, in order?

```swift
let inventory: [String: Int] = ["pencil": 3, "eraser": 0]
let order = ["pencil", "ruler", "eraser"]
var pieces = 0
for item in order {
    guard let quantity = inventory[item] else {
        print("Not found: \(item)")
        continue
    }
    if quantity == 0 {
        print("Sold out: \(item)")
    }
    pieces += quantity
}
let extra: Int? = 2
print(pieces + (extra ?? 0))
```

- ✅ Not found: ruler / Sold out: eraser / 5
- ❌ Not found: ruler / 5
- ❌ Not found: ruler / Sold out: eraser / 3
- ❌ Sold out: eraser / 5

*Hint:* eraser does exist in the dictionary, even though its value is 0.

*Explanation:* ruler isn't a key in the dictionary: the guard prints “Not found: ruler”. eraser exists with the value 0, so it passes the guard and prints “Sold out: eraser”. pieces = 3 + 0 = 3 and extra is 2, so the final result is 5.

> ES: ¿Qué imprime este código, en orden? · ✅ No existe regla / Agotado: goma / 5

**opcionales-h1-v3** — What does this code print, in order?

```swift
let texts = ["10", "x", "7"]
var sum = 0
for t in texts {
    if let n = Int(t) {
        sum += n
    } else {
        print("Ignored: \(t)")
    }
}
let bonus: Int? = nil
print(sum + (bonus ?? 3))
```

- ✅ Ignored: x / 20
- ❌ Ignored: x / 17
- ❌ Only “20”
- ❌ It doesn't compile: Int(t) can be nil

*Hint:* bonus is nil, so ?? uses the 3.

*Explanation:* "10" and "7" are converted and add up to 17; "x" isn't a number, so it prints “Ignored: x”. Since bonus is nil, bonus ?? 3 gives 3: 17 + 3 = 20.

> ES: ¿Qué imprime este código, en orden? · ✅ Ignorado: x / 20

## Functions and closures (bloque 2)

*Reuse code and transform collections* — ES: Funciones y closures

### Fácil · Declare and call a function with a parameter (`funciones-e1`)

*Title (clave, sin traducir):* declarar y llamar una función con un parámetro · *docChunk:* `funciones-01`

**funciones-e1-v1** — What does this code print?

```swift
func greet(name: String) {
    print("Hello, \(name)!")
}
greet(name: "Sofia")
```

- ✅ Hello, Sofia!
- ❌ Hello, name!
- ❌ Hello, \(name)!
- ❌ Nothing: declaring a function doesn't run it

*Hint:* When you call the function, the parameter name takes the value you pass it.

*Explanation:* greet(name: "Sofia") runs the body of the function with name = "Sofia".

> ES: ¿Qué imprime este código? · ✅ ¡Hola, Sofía!

**funciones-e1-v2** — What does this code print, in order?

```swift
func sayGoodbye(name: String) {
    print("Goodbye, \(name)")
}
sayGoodbye(name: "Leo")
sayGoodbye(name: "Mia")
```

- ✅ Goodbye, Leo / Goodbye, Mia
- ❌ Goodbye, name / Goodbye, name
- ❌ Goodbye, Leo
- ❌ Nothing: declaring a function doesn't run it

*Hint:* The function runs once for each call.

*Explanation:* There are two calls, and in each one name takes the value passed to it: first Leo and then Mia. The declaration alone prints nothing, but here the function does get called.

> ES: ¿Qué imprime este código, en orden? · ✅ Adiós, Leo / Adiós, Mia

**funciones-e1-v3** — What does this code print?

```swift
func clap() {
    print("👏")
}
print("Start")
```

- ✅ Only “Start”
- ❌ 👏 / Start
- ❌ Start / 👏
- ❌ Nothing

*Hint:* Is clap() called anywhere?

*Explanation:* Declaring the function doesn't run it. Since clap() is never written, only print("Start") runs.

> ES: ¿Qué imprime este código? · ✅ Solo «Inicio»

### Fácil · Return value -> Int (`funciones-e2`)

*Title (clave, sin traducir):* valor de retorno -> Int · *docChunk:* `funciones-02`

**funciones-e2-v1** — What does this code print?

```swift
func double(number: Int) -> Int {
    return number * 2
}
let result = double(number: 7) + 1
print(result)
```

- ✅ 15
- ❌ 14
- ❌ 8
- ❌ 16

*Hint:* return hands the result back to whoever called the function; that value can be used in an operation.

*Explanation:* double(number: 7) returns 14, and then 1 is added: result = 15.

> ES: ¿Qué imprime este código? · ✅ 15

**funciones-e2-v2** — What does this code print?

```swift
func triple(number: Int) -> Int {
    return number * 3
}
let result = triple(number: 4) - 2
print(result)
```

- ✅ 10
- ❌ 12
- ❌ 14
- ❌ 2

*Hint:* First the function's return value is calculated, and then the subtraction is done.

*Explanation:* triple(number: 4) returns 12, and 12 - 2 = 10. 12 would be forgetting the subtraction, and 14 would be adding instead of subtracting.

> ES: ¿Qué imprime este código? · ✅ 10

**funciones-e2-v3** — What does this code print?

```swift
func area(base: Int, height: Int) -> Int {
    return base * height
}
let total = area(base: 3, height: 4) + area(base: 2, height: 5)
print(total)
```

- ✅ 22
- ❌ 12
- ❌ 14
- ❌ 120

*Hint:* Each call returns its own result.

*Explanation:* The first call returns 3 × 4 = 12 and the second one 2 × 5 = 10; the sum is 22. 14 would be adding the four numbers, and 120 multiplying the two results.

> ES: ¿Qué imprime este código? · ✅ 22

### Fácil · Argument labels: _ and external names (`funciones-e3`)

*Title (clave, sin traducir):* etiquetas de argumento: _ y nombre externo · *docChunk:* `funciones-03`

**funciones-e3-v1** — What's the correct way to call this function?

```swift
func move(_ steps: Int, toward direction: String) {
    print("\(steps) steps toward \(direction)")
}
```

- ✅ move(3, toward: "north")
- ❌ move(steps: 3, toward: "north")
- ❌ move(3, direction: "north")
- ❌ move(_ 3, toward: "north")

*Hint:* When calling, you use the external label (the first word); _ means no label is written.

*Explanation:* steps has _ as its label, so it's passed without a name. direction has the external label toward, which is the one you write when calling.

> ES: ¿Cuál es la forma correcta de llamar a esta función? · ✅ mover(3, hacia: "norte")

**funciones-e3-v2** — What's the correct way to call this function?

```swift
func add(_ a: Int, to b: Int) -> Int {
    return a + b
}
```

- ✅ add(2, to: 5)
- ❌ add(a: 2, to: 5)
- ❌ add(2, b: 5)
- ❌ add(2, 5)

*Hint:* _ removes the label; to is the external label of the second parameter.

*Explanation:* The first parameter has _, so it goes without a label. The second one is called b inside the function, but outside its label is to. That's why it's add(2, to: 5).

> ES: ¿Cuál es la forma correcta de llamar a esta función? · ✅ sumar(2, con: 5)

**funciones-e3-v3** — What's the correct way to call this function?

```swift
func send(message text: String, to recipient: String) {
    print("To \(recipient): \(text)")
}
```

- ✅ send(message: "Hi", to: "Ana")
- ❌ send(text: "Hi", recipient: "Ana")
- ❌ send("Hi", to: "Ana")
- ❌ send(message: "Hi", recipient: "Ana")

*Hint:* When calling, you use the external labels, the first word of each parameter.

*Explanation:* message and to are the external labels; text and recipient are only used inside the function. Since there's no _, both labels are required.

> ES: ¿Cuál es la forma correcta de llamar a esta función? · ✅ enviar(mensaje: "Hola", a: "Ana")

### Fácil · Parameters with a default value (`funciones-e4`)

*Title (clave, sin traducir):* parámetros con valor por defecto · *docChunk:* `funciones-04`

**funciones-e4-v1** — What does this code print, in order?

```swift
func order(_ drink: String, size: String = "medium") {
    print("\(drink) \(size)")
}
order("Coffee")
order("Tea", size: "large")
```

- ✅ Coffee medium / Tea large
- ❌ Coffee / Tea large
- ❌ Error: the size argument is missing
- ❌ Coffee medium / Tea medium

*Hint:* If you don't pass a parameter that has a default value, that value is used.

*Explanation:* The first call doesn't pass size, so it uses "medium". The second one does pass it and replaces it with "large".

> ES: ¿Qué imprime este código, en orden? · ✅ Café mediano / Té grande

**funciones-e4-v2** — What does this code print, in order?

```swift
func greet(_ name: String, greeting: String = "Hello") {
    print("\(greeting), \(name)")
}
greet("Ana")
greet("Luis", greeting: "Hey")
```

- ✅ Hello, Ana / Hey, Luis
- ❌ Hello, Ana / Hello, Luis
- ❌ , Ana / Hey, Luis
- ❌ Error: the greeting argument is missing

*Hint:* If you don't pass the argument, the value after the = is used.

*Explanation:* In the first call greeting isn't passed, so it's "Hello". In the second one "Hey" is passed, which replaces the default value.

> ES: ¿Qué imprime este código, en orden? · ✅ Hola, Ana / Buenas, Luis

**funciones-e4-v3** — What does this code print?

```swift
func price(_ base: Int, tip: Int = 10) -> Int {
    return base + tip
}
print(price(100), price(100, tip: 0))
```

- ✅ 110 100
- ❌ 100 100
- ❌ 110 110
- ❌ Error: the tip argument is missing

*Hint:* Passing tip: 0 also replaces the default value.

*Explanation:* price(100) uses the default tip, 10: 110. In the second call tip is 0, so it gives 100.

> ES: ¿Qué imprime este código? · ✅ 110 100

### Intermedio · Transform with map (`funciones-m1`)

*Title (clave, sin traducir):* map para transformar

**funciones-m1-v1** — What does this code print?

```swift
let prices = [10, 20, 30]
let withTax = prices.map { $0 + $0 / 10 }
print(withTax)
```

- ✅ [11, 22, 33]
- ❌ [10, 20, 30]
- ❌ 66
- ❌ [1, 2, 3]

*Hint:* map applies the same operation to each element and returns a new array of the same size.

*Explanation:* $0 is each price: 10 + 1 = 11, 20 + 2 = 22, and 30 + 3 = 33. map doesn't change prices: it creates a new array.

> ES: ¿Qué imprime este código? · ✅ [11, 22, 33]

**funciones-m1-v2** — What does this code print?

```swift
let words = ["sun", "moon", "universe"]
let lengths = words.map { $0.count }
print(lengths)
```

- ✅ [3, 4, 8]
- ❌ 15
- ❌ ["sun", "moon", "universe"]
- ❌ 3

*Hint:* map returns a new array with the closure applied to each element.

*Explanation:* map applies $0.count to each word and returns an array with the results: 3, 4, and 8 letters. 15 would be adding them up and 3 is how many words there are: map doesn't add or count, it transforms each element. The original array doesn't change.

> ES: ¿Qué imprime este código? · ✅ [3, 4, 8]

**funciones-m1-v3** — What does this code print?

```swift
let sides = [1, 2, 3]
let areas = sides.map { $0 * $0 }
print(areas)
```

- ✅ [1, 4, 9]
- ❌ [2, 4, 6]
- ❌ 14
- ❌ [1, 2, 3]

*Hint:* $0 * $0 multiplies each element by itself.

*Explanation:* map applies $0 * $0 to each side: 1 × 1, 2 × 2, and 3 × 3. [2, 4, 6] would be $0 * 2, and 14 would be adding up the results, but map doesn't add: it returns an array.

> ES: ¿Qué imprime este código? · ✅ [1, 4, 9]

### Intermedio · Keep some elements with filter (`funciones-m2`)

*Title (clave, sin traducir):* filter para quedarse con algunos elementos

**funciones-m2-v1** — What does this code print?

```swift
let ages = [12, 18, 25, 16, 30]
let adults = ages.filter { $0 >= 18 }
print(adults)
```

- ✅ [18, 25, 30]
- ❌ [25, 30]
- ❌ [12, 16]
- ❌ 3

*Hint:* filter keeps the elements for which the condition is true.

*Explanation:* Only 18, 25, and 30 meet $0 >= 18. filter returns an array with them, in the same order.

> ES: ¿Qué imprime este código? · ✅ [18, 25, 30]

**funciones-m2-v2** — What does this code print?

```swift
let words = ["sun", "universe", "sea", "planet"]
let longWords = words.filter { $0.count > 3 }
print(longWords)
```

- ✅ ["universe", "planet"]
- ❌ ["sun", "sea"]
- ❌ 2
- ❌ ["universe", "sea", "planet"]

*Hint:* filter keeps the elements for which the condition is true.

*Explanation:* Only universe and planet have more than 3 letters. sun and sea have exactly 3, and 3 > 3 is false. filter returns an array, not the count.

> ES: ¿Qué imprime este código? · ✅ ["estrella", "planeta"]

**funciones-m2-v3** — What does this code print?

```swift
let numbers = [3, 8, 11, 14, 20]
let evens = numbers.filter { $0 % 2 == 0 }
print(evens.count)
```

- ✅ 3
- ❌ 2
- ❌ [8, 14, 20]
- ❌ 5

*Hint:* Notice that it prints evens.count, not evens.

*Explanation:* filter keeps 8, 14, and 20 (the ones with a remainder of 0 when divided by 2), and count gives 3. The whole array would be printed with print(evens).

> ES: ¿Qué imprime este código? · ✅ 3

### Difícil · Combine with reduce (`funciones-h1`)

*Title (clave, sin traducir):* reduce para combinar

**funciones-h1-v1** — What does this code print?

```swift
let points = [4, 7, 2, 5]
let total = points.reduce(10) { $0 + $1 }
print(total)
```

- ✅ 28
- ❌ 18
- ❌ 5
- ❌ 10

*Hint:* reduce starts with the initial value ($0) and combines each element ($1) into it.

*Explanation:* It starts at 10: 10 + 4 = 14, 14 + 7 = 21, 21 + 2 = 23, and 23 + 5 = 28.

> ES: ¿Qué imprime este código? · ✅ 28

**funciones-h1-v2** — What does this code print?

```swift
let factors = [2, 3, 4]
let product = factors.reduce(1) { $0 * $1 }
print(product)
```

- ✅ 24
- ❌ 9
- ❌ 0
- ❌ 1

*Hint:* $0 is the accumulated value, and it starts with the initial value, 1.

*Explanation:* It starts at 1 and multiplies: 1 × 2 = 2, 2 × 3 = 6, 6 × 4 = 24. 9 would be adding, and 0 would be starting with 0, because anything multiplied by 0 is 0.

> ES: ¿Qué imprime este código? · ✅ 24

**funciones-h1-v3** — What does this code print?

```swift
let expenses = [120, 80, 50]
let remaining = expenses.reduce(500) { $0 - $1 }
print(remaining)
```

- ✅ 250
- ❌ 750
- ❌ 500
- ❌ -250

*Hint:* It starts at 500 and subtracts the current expense at each step.

*Explanation:* 500 - 120 = 380, 380 - 80 = 300, 300 - 50 = 250. 750 would be adding, and -250 would be starting at 0.

> ES: ¿Qué imprime este código? · ✅ 250

### Difícil · Predict the result of chained filter + map + reduce (`funciones-h2`)

*Title (clave, sin traducir):* predecir el resultado de filter + map + reduce encadenados

**funciones-h2-v1** — What does this code print?

```swift
let numbers = [1, 2, 3, 4, 5, 6]
let result = numbers
    .filter { $0 % 2 == 0 }
    .map { $0 * 3 }
    .reduce(0, +)
print(result)
```

- ✅ 36
- ❌ 63
- ❌ 12
- ❌ 27

*Hint:* Go step by step: first filter, then map over what's left, and finally reduce.

*Explanation:* filter leaves [2, 4, 6]; map triples them: [6, 12, 18]; reduce(0, +) adds them up: 36.

> ES: ¿Qué imprime este código? · ✅ 36

**funciones-h2-v2** — What does this code print?

```swift
let prices = [50, 120, 80, 200]
let total = prices
    .filter { $0 >= 100 }
    .map { $0 / 2 }
    .reduce(0, +)
print(total)
```

- ✅ 160
- ❌ 320
- ❌ 225
- ❌ 65

*Hint:* Do each step in order: first filter, then map, and finally reduce.

*Explanation:* filter leaves [120, 200], map divides them by 2: [60, 100], and reduce adds them up to 160. 320 would be forgetting the map, 225 dividing all of them without filtering, and 65 keeping the ones under 100.

> ES: ¿Qué imprime este código? · ✅ 160

**funciones-h2-v3** — What does this code print?

```swift
let grades = [7, 10, 5, 9, 6]
let result = grades
    .filter { $0 >= 7 }
    .map { $0 + 1 }
    .reduce(0, +)
print(result)
```

- ✅ 29
- ❌ 26
- ❌ 42
- ❌ 21

*Hint:* >= 7 includes 7.

*Explanation:* filter leaves [7, 10, 9], map adds 1 to each one: [8, 11, 10], and reduce gives 29. 26 would be forgetting the map, 42 adding 1 to all of them without filtering, and 21 leaving out the 7.

> ES: ¿Qué imprime este código? · ✅ 29

## Structs and classes (bloque 2)

*Create your own types: value vs. reference* — ES: Structs y clases

### Fácil · Declare a struct with properties (`structs-clases-e1`)

*Title (clave, sin traducir):* declarar un struct con propiedades · *docChunk:* `structs-clases-01`

**structs-clases-e1-v1** — What's the correct way to declare a Book struct with a title and a number of pages?

- ✅ struct Book { var title: String; var pages: Int }
- ❌ struct Book(title: String, pages: Int)
- ❌ var Book = struct { title: String, pages: Int }
- ❌ struct Book { title = String; pages = Int }

*Hint:* Inside the braces of a struct, each property is declared with var or let, its name, and its type.

*Explanation:* A struct is declared with struct Name { … }, and inside it each property has var (or let), a name, and a type.

> ES: ¿Cuál es la forma correcta de declarar un struct Libro con título y número de páginas? · ✅ struct Libro { var titulo: String; var paginas: Int }

**structs-clases-e1-v2** — What's the correct way to declare a Student struct with a name and an age?

- ✅ struct Student { var name: String; var age: Int }
- ❌ struct Student(name: String, age: Int)
- ❌ struct Student { name: String, age: Int }
- ❌ class Student = { var name: String; var age: Int }

*Hint:* The properties go inside braces, and each one has var or let.

*Explanation:* A struct is declared with braces, and each property has var (or let), a name, and a type. It doesn't use parentheses like a function, and it isn't assigned with =.

> ES: ¿Cuál es la forma correcta de declarar un struct Alumno con nombre y edad? · ✅ struct Alumno { var nombre: String; var edad: Int }

**structs-clases-e1-v3** — Which of these declarations compiles?

- ✅ struct Point { var x: Int; var y: Int }
- ❌ struct Point { x: Int; y: Int }
- ❌ struct Point(x: Int, y: Int)
- ❌ struct Point { var x: Int, var y: Int }

*Hint:* Each property is like declaring a variable: var, name, and type.

*Explanation:* Properties are separated as different lines (or with ;), and each one needs var or let. Without var it doesn't compile, the form with parentheses doesn't exist for structs, and a comma can't separate two vars.

> ES: ¿Cuál de estas declaraciones compila? · ✅ struct Punto { var x: Int; var y: Int }

### Fácil · Create an instance and access its properties (`structs-clases-e2`)

*Title (clave, sin traducir):* crear una instancia y acceder a sus propiedades · *docChunk:* `structs-clases-02`

**structs-clases-e2-v1** — What does this code print?

```swift
struct Book {
    var title: String
    var pages: Int
}
let book = Book(title: "Dune", pages: 600)
print("\(book.title) has \(book.pages) pages")
```

- ✅ Dune has 600 pages
- ❌ title has pages pages
- ❌ Book has 600 pages
- ❌ Error: the struct has no init

*Hint:* With a dot (book.title) you read a property of the instance.

*Explanation:* Swift automatically creates Book(title:pages:) for structs. book.title is "Dune" and book.pages is 600.

> ES: ¿Qué imprime este código? · ✅ Dune tiene 600 páginas

**structs-clases-e2-v2** — What does this code print?

```swift
struct Pet {
    var name: String
    var age: Int
}
let p = Pet(name: "Toby", age: 4)
print("\(p.name) is \(p.age) years old")
```

- ✅ Toby is 4 years old
- ❌ name is age years old
- ❌ Pet is 4 years old
- ❌ Error: the struct has no init

*Hint:* p.name reads the name property of the instance p.

*Explanation:* Swift creates the Pet(name:age:) init by itself. p.name is Toby and p.age is 4, and the interpolation puts in those values.

> ES: ¿Qué imprime este código? · ✅ Toby tiene 4 años

**structs-clases-e2-v3** — What does this code print?

```swift
struct Product {
    var name: String
    var price: Int
}
var p = Product(name: "Mug", price: 80)
p.price = 95
print(p.name, p.price)
```

- ✅ Mug 95
- ❌ Mug 80
- ❌ Product 95
- ❌ Error: a property can't be changed

*Hint:* p was declared with var.

*Explanation:* Since p is var and price is var, it can be changed: it goes from 80 to 95. p.name is still Mug; Product is the name of the type, not of the instance.

> ES: ¿Qué imprime este código? · ✅ Taza 95

### Intermedio · A method that changes the struct (`structs-clases-m1`)

*Title (clave, sin traducir):* mutating en un método de un struct

**structs-clases-m1-v1** — This struct doesn't compile. How do you fix it?

```swift
struct Counter {
    var value = 0
    func increment() {
        value += 1
    }
}
```

- ✅ Write mutating before func increment()
- ❌ Change var value to let value
- ❌ Change struct to enum
- ❌ Write return before value += 1

*Hint:* A struct method that changes the struct's properties has to say so.

*Explanation:* A struct's methods can't modify its properties unless they're marked with mutating.

> ES: Este struct no compila. ¿Cómo se arregla? · ✅ Escribir mutating antes de func incrementar()

**structs-clases-m1-v2** — This struct doesn't compile. How do you fix it?

```swift
struct Thermometer {
    var degrees = 20
    func heatUp() {
        degrees += 5
    }
}
```

- ✅ Write mutating before func heatUp()
- ❌ Change var degrees to let degrees
- ❌ Write self.degrees = 25 instead of degrees += 5
- ❌ Add return degrees at the end of the method

*Hint:* A method that changes a property of the struct needs a special keyword.

*Explanation:* In a struct, methods can't change its properties unless they're marked with mutating. With let it would be worse, and self.degrees = 25 also changes the property, so it doesn't compile without mutating either.

> ES: Este struct no compila. ¿Cómo se arregla? · ✅ Escribir mutating antes de func calentar()

**structs-clases-m1-v3** — What does this code print?

```swift
struct Scoreboard {
    var points = 0
    mutating func score(_ n: Int) {
        points += n
    }
}
var s = Scoreboard()
s.score(3)
s.score(2)
print(s.points)
```

- ✅ 5
- ❌ 0
- ❌ 2
- ❌ Error: a struct can't change

*Hint:* Each call to score adds to points.

*Explanation:* score is mutating and s is var, so each call changes points: 0 + 3 + 2 = 5. 2 would be keeping only the last call.

> ES: ¿Qué imprime este código? · ✅ 5

### Intermedio · Copy a struct and change the copy (`structs-clases-m2`)

*Title (clave, sin traducir):* copiar un struct y modificar la copia

**structs-clases-m2-v1** — What does this code print?

```swift
struct Point {
    var x: Int
}
let a = Point(x: 1)
var b = a
b.x = 5
print(a.x, b.x)
```

- ✅ 1 5
- ❌ 5 5
- ❌ 1 1
- ❌ 5 1

*Hint:* Structs are value types: when you assign them, they get copied.

*Explanation:* var b = a creates an independent copy. Changing b.x doesn't affect a.x.

> ES: ¿Qué imprime este código? · ✅ 1 5

**structs-clases-m2-v2** — What does this code print?

```swift
struct Color {
    var name: String
}
let original = Color(name: "red")
var copy = original
copy.name = "blue"
print(original.name, copy.name)
```

- ✅ red blue
- ❌ blue blue
- ❌ red red
- ❌ blue red

*Hint:* When you copy a struct you get an independent value.

*Explanation:* var copy = original creates a copy. Changing copy doesn't touch original, so original stays red and copy ends up blue.

> ES: ¿Qué imprime este código? · ✅ rojo azul

**structs-clases-m2-v3** — What does this code print?

```swift
struct Counter {
    var value: Int
}
var a = Counter(value: 10)
var b = a
a.value += 1
b.value += 5
print(a.value, b.value)
```

- ✅ 11 15
- ❌ 16 16
- ❌ 11 16
- ❌ 10 15

*Hint:* b is a copy of a at the moment of the assignment.

*Explanation:* b copies the 10. After that, each one changes on its own: a ends at 11 and b at 15. If they were the same object (like with a class), both would be 16.

> ES: ¿Qué imprime este código? · ✅ 11 15

### Intermedio · A class that doesn't compile (`structs-clases-m3`)

*Title (clave, sin traducir):* una class necesita init

**structs-clases-m3-v1** — This class doesn't compile. What's missing?

```swift
class Player {
    var name: String
    var level: Int
}
```

- ✅ An init that assigns name and level
- ❌ Writing mutating on the properties
- ❌ Changing var to let
- ❌ Nothing: Swift creates the init automatically, like it does for structs

*Hint:* Unlike structs, classes don't get an automatic initializer with their properties.

*Explanation:* A class with properties that have no initial value needs its own init that gives them a value. Structs do get an automatic one.

> ES: Esta clase no compila. ¿Qué le falta? · ✅ Un init que asigne nombre y nivel

**structs-clases-m3-v2** — This class doesn't compile. Why?

```swift
class Account {
    var owner: String
    var balance: Int
    init(owner: String) {
        self.owner = owner
    }
}
```

- ✅ The init doesn't give balance a value
- ❌ A class can't have an init
- ❌ mutating is missing before init
- ❌ owner and balance should be let

*Hint:* When the init finishes, every property must have a value.

*Explanation:* The init only assigns owner; balance is left without a value, and that's why it doesn't compile. It's fixed with self.balance = 0 inside the init or with var balance = 0. Classes do have inits, and they don't use mutating.

> ES: Esta clase no compila. ¿Por qué? · ✅ El init no le da valor a saldo

**structs-clases-m3-v3** — Which of these classes compiles?

- ✅ class Cat { var name = "Kitty" }
- ❌ class Cat { var name: String }
- ❌ class Cat { let name: String; init() {} }
- ❌ class Cat(name: String) {}

*Hint:* If every property already has an initial value, the class doesn't need to write an init.

*Explanation:* name has an initial value, so the class compiles without an init. Without a value and without an init it doesn't compile, and neither does an empty init, because it leaves name without a value. Classes don't take parameters in parentheses in their declaration.

> ES: ¿Cuál de estas clases compila? · ✅ class Gato { var nombre = "Michi" }

### Difícil · Copy a class and change the copy: what value is left (`structs-clases-h1`)

*Title (clave, sin traducir):* copiar una class y modificar la copia: qué valor queda

**structs-clases-h1-v1** — What does this code print?

```swift
class Account {
    var balance: Int
    init(balance: Int) { self.balance = balance }
}
struct Wallet {
    var balance: Int
}
let a1 = Account(balance: 100)
let a2 = a1
a2.balance -= 30
let w1 = Wallet(balance: 100)
var w2 = w1
w2.balance -= 30
print(a1.balance, w1.balance)
```

- ✅ 70 100
- ❌ 100 100
- ❌ 70 70
- ❌ 100 70

*Hint:* A class is a reference type: two constants can point to the same object. A struct gets copied.

*Explanation:* a2 = a1 doesn't copy the account: both point to the same object, so a1.balance also drops to 70. w2 = w1 does copy the wallet, so w1.balance stays at 100.

> ES: ¿Qué imprime este código? · ✅ 70 100

**structs-clases-h1-v2** — What does this code print?

```swift
class Box {
    var items: Int
    init(items: Int) { self.items = items }
}
struct Bag {
    var items: Int
}
let box1 = Box(items: 2)
let box2 = box1
box2.items += 3
let bag1 = Bag(items: 2)
var bag2 = bag1
bag2.items += 3
print(box1.items, bag1.items)
```

- ✅ 5 2
- ❌ 2 2
- ❌ 5 5
- ❌ 2 5

*Hint:* A class is shared by reference; a struct gets copied.

*Explanation:* box2 points to the same object as box1, so adding 3 in box2 also changes box1: 5. bag2 is an independent copy, so bag1 stays at 2.

> ES: ¿Qué imprime este código? · ✅ 5 2

**structs-clases-h1-v3** — What does this code print?

```swift
class Profile {
    var followers = 0
}
let a = Profile()
let b = a
let c = Profile()
b.followers += 10
c.followers += 1
print(a.followers, b.followers, c.followers)
```

- ✅ 10 10 1
- ❌ 0 10 1
- ❌ 11 11 11
- ❌ 10 10 11

*Hint:* How many different Profile objects are created?

*Explanation:* Two objects are created: one shared by a and b, and another one in c. Adding 10 in b also changes a. c is a separate object, so it only has 1.

> ES: ¿Qué imprime este código? · ✅ 10 10 1

### Difícil · Let with a struct vs let with a class: which compiles (`structs-clases-h2`)

*Title (clave, sin traducir):* let con struct vs let con class: cuál compila

**structs-clases-h2-v1** — What happens when this code is compiled?

```swift
struct PointS { var x = 0 }
class PointC { var x = 0 }
let s = PointS()
let c = PointC()
s.x = 5    // line A
c.x = 5    // line B
```

- ✅ Line A fails; line B compiles
- ❌ Both lines fail
- ❌ Both lines compile
- ❌ Line B fails; line A compiles

*Hint:* let on a struct freezes the whole value; let on a class only fixes which object it points to.

*Explanation:* s is a constant of a value type, so none of its properties can be changed. c is a constant that points to an object; the object can be modified because x is var.

> ES: ¿Qué pasa al compilar este código? · ✅ Falla la línea A; la línea B sí compila

**structs-clases-h2-v2** — What happens when this code is compiled?

```swift
struct Config { var volume = 5 }
class Settings { var volume = 5 }
let config = Config()
let settings = Settings()
settings.volume = 8   // line A
config.volume = 8     // line B
```

- ✅ Line B fails; line A compiles
- ❌ Both lines fail
- ❌ Both lines compile
- ❌ Line A fails; line B compiles

*Hint:* let with a struct freezes the whole value; let with a class only fixes which object it points to.

*Explanation:* config is a struct declared with let, so none of its properties can be changed: line B fails. settings is a class: let doesn't let it point to another object, but it does let you change its var properties.

> ES: ¿Qué pasa al compilar este código? · ✅ Falla la línea B; la línea A sí compila

**structs-clases-h2-v3** — What happens when this code is compiled?

```swift
struct Point { var x = 0 }
class Ship { var x = 0 }
var p = Point()
let s = Ship()
p.x = 3    // line A
s.x = 3    // line B
```

- ✅ Both lines compile
- ❌ Line A fails; line B compiles
- ❌ Line B fails; line A compiles
- ❌ Both lines fail

*Hint:* Look at which keyword each one was declared with.

*Explanation:* p is a struct declared with var, so its properties can be changed. s is a class: even though it's let, its var properties can be changed. Both lines compile.

> ES: ¿Qué pasa al compilar este código? · ✅ Compilan las dos líneas

## Enums (bloque 2)

*Define a closed set of cases* — ES: Enums

### Fácil · Declare an enum with cases (`enums-e1`)

*Title (clave, sin traducir):* declarar un enum con casos · *docChunk:* `enums-01`

**enums-e1-v1** — What's the correct way to declare an enum with the seasons of the year?

- ✅ enum Season { case spring, summer, fall, winter }
- ❌ enum Season = [spring, summer, fall, winter]
- ❌ enum Season { spring, summer, fall, winter }
- ❌ let Season = enum(spring, summer, fall, winter)

*Hint:* Each possible value of an enum is declared with the keyword case.

*Explanation:* An enum lists its cases with case; you can put several on the same line, separated by commas.

> ES: ¿Cuál es la forma correcta de declarar un enum con las estaciones del año? · ✅ enum Estacion { case primavera, verano, otoño, invierno }

**enums-e1-v2** — What's the correct way to declare an enum with the sizes of a coffee?

- ✅ enum Size { case small, medium, large }
- ❌ enum Size { small, medium, large }
- ❌ enum Size = [small, medium, large]
- ❌ enum Size { var small; var medium; var large }

*Hint:* Each case of an enum is declared with a special keyword.

*Explanation:* Cases are declared with case, inside braces. Without case it doesn't compile, it isn't assigned with = or with brackets, and var is for properties, not cases.

> ES: ¿Cuál es la forma correcta de declarar un enum con los tamaños de un café? · ✅ enum Tamaño { case chico, mediano, grande }

**enums-e1-v3** — Which of these declarations compiles?

- ✅ enum Currency { case peso; case dollar }
- ❌ enum Currency { case "peso", "dollar" }
- ❌ enum Currency: case peso, dollar
- ❌ enum Currency() { case peso, dollar }

*Hint:* Cases are names, not text in quotes.

*Explanation:* You can write a separate case for each one, separated by ; or on different lines. Cases don't go in quotes, they need braces, and the enum doesn't take parentheses.

> ES: ¿Cuál de estas declaraciones compila? · ✅ enum Moneda { case peso; case dolar }

### Fácil · Write .case without the enum's name (`enums-e2`)

*Title (clave, sin traducir):* usar .caso con inferencia de tipo · *docChunk:* `enums-02`

**enums-e2-v1** — Why can you write .south instead of Direction.south?

```swift
enum Direction {
    case north, south, east, west
}
var heading: Direction = .north
heading = .south
```

- ✅ Because Swift already knows that heading is of type Direction
- ❌ Because .south is a String
- ❌ Because south is the first case of the enum
- ❌ It only works inside a switch

*Hint:* When Swift knows the variable's type, you can leave out the enum's name.

*Explanation:* heading was declared as Direction, so Swift infers the type and writing .south is enough.

> ES: ¿Por qué se puede escribir .sur en lugar de Direccion.sur? · ✅ Porque Swift ya sabe que rumbo es de tipo Direccion

**enums-e2-v2** — Why can the last line write just .rainy?

```swift
enum Weather {
    case sunny, cloudy, rainy
}
var today = Weather.sunny
today = .rainy
```

- ✅ Because today is already of type Weather from the line before
- ❌ Because .rainy is a String
- ❌ Because the dot creates a new case
- ❌ It only works with the last case of the enum

*Hint:* What type does Swift infer for today on line 4?

*Explanation:* On line 4 Swift infers that today is of type Weather. That's why, when you assign something to it, it knows .rainy is Weather.rainy. The dot doesn't create new cases, and it works with any case.

> ES: ¿Por qué la última línea puede escribir solo .lluvioso? · ✅ Porque hoy ya es de tipo Clima desde la línea anterior

**enums-e2-v3** — Which of these lines doesn't compile?

```swift
enum Color {
    case red, green, blue
}
```

- ✅ let c = .red
- ❌ let c: Color = .red
- ❌ let c = Color.red
- ❌ var c = Color.green; c = .blue

*Hint:* To write just .case, Swift needs to know the type beforehand.

*Explanation:* In let c = .red nothing says that c is a Color, so Swift doesn't know which enum .red belongs to. In the others the type is written (c: Color or Color.red) or already known.

> ES: ¿Cuál de estas líneas no compila? · ✅ let c = .rojo

### Fácil · Switch over an enum (`enums-e3`)

*Title (clave, sin traducir):* switch sobre un enum · *docChunk:* `enums-03`

**enums-e3-v1** — What does this code print?

```swift
enum TrafficLight {
    case red, yellow, green
}
let light = TrafficLight.yellow
switch light {
case .red:
    print("Stop")
case .yellow:
    print("Caution")
case .green:
    print("Go")
}
```

- ✅ Caution
- ❌ Stop
- ❌ Go
- ❌ Caution / Go

*Hint:* switch runs the case that matches the enum's value.

*Explanation:* light is .yellow, so that case runs. No default is needed because all 3 cases are covered.

> ES: ¿Qué imprime este código? · ✅ Precaución

**enums-e3-v2** — What does this code print?

```swift
enum Coin {
    case heads, tails
}
let toss = Coin.tails
switch toss {
case .heads:
    print("You win")
case .tails:
    print("You lose")
}
```

- ✅ You lose
- ❌ You win
- ❌ You win / You lose
- ❌ Nothing

*Hint:* Only the case that matches the value runs.

*Explanation:* toss is .tails, so only that case runs and it prints “You lose”. The switch doesn't continue with the other cases.

> ES: ¿Qué imprime este código? · ✅ Pierdes

**enums-e3-v3** — What does this code print?

```swift
enum Day {
    case monday, tuesday, saturday, sunday
}
let today = Day.saturday
switch today {
case .saturday, .sunday:
    print("Rest")
default:
    print("School")
}
```

- ✅ Rest
- ❌ School
- ❌ Rest / School
- ❌ It doesn't compile: the .sunday case is missing

*Hint:* A case can group several cases separated by commas.

*Explanation:* .saturday is in the first case, so it prints “Rest”. The default covers monday and tuesday, which is why the switch is complete and compiles.

> ES: ¿Qué imprime este código? · ✅ Descanso

### Intermedio · A switch that doesn't compile (`enums-m1`)

*Title (clave, sin traducir):* switch al que le falta un caso: por qué no compila

**enums-m1-v1** — This code doesn't compile. Why?

```swift
enum Level {
    case easy, medium, hard
}
let level = Level.medium
switch level {
case .easy:
    print("Warm-up")
case .medium:
    print("Practice")
}
```

- ✅ The switch doesn't cover the .hard case
- ❌ break is missing at the end of each case
- ❌ level should be declared with var
- ❌ .medium should be written Level.medium

*Hint:* In Swift, a switch has to be exhaustive.

*Explanation:* The switch must cover every possible value. case .hard (or a default) is missing. In Swift you don't need break.

> ES: Este código no compila. ¿Por qué? · ✅ El switch no cubre el caso .dificil

**enums-m1-v2** — This code doesn't compile. Why?

```swift
enum Status {
    case pending, shipped, delivered
}
let s = Status.shipped
switch s {
case .pending:
    print("Waiting")
case .delivered:
    print("Received")
}
```

- ✅ The switch doesn't cover the .shipped case
- ❌ break is missing at the end of each case
- ❌ s should be declared with var
- ❌ You can't switch over an enum

*Hint:* A switch has to handle every possible case.

*Explanation:* The enum has three cases and the switch only covers two. Without case .shipped or a default, Swift won't compile it. In Swift you don't use break in each case, and let is fine because s doesn't change.

> ES: Este código no compila. ¿Por qué? · ✅ El switch no cubre el caso .enviado

**enums-m1-v3** — This code doesn't compile. Which change fixes it?

```swift
enum TrafficLight {
    case red, yellow, green
}
let light = TrafficLight.green
switch light {
case .red:
    print("Stop")
case .green:
    print("Go")
}
```

- ✅ Add case .yellow or a default to the switch
- ❌ Add break after each print
- ❌ Change let light to var light
- ❌ Remove case .red

*Hint:* One case of the enum isn't covered.

*Explanation:* The switch doesn't handle .yellow. It's fixed by adding that case or a default that covers what's missing. break and var don't change anything, and removing .red would leave even more cases uncovered.

> ES: Este código no compila. ¿Qué cambio lo arregla? · ✅ Agregar case .amarillo o un default al switch

### Intermedio · Raw values with rawValue (`enums-m2`)

*Title (clave, sin traducir):* rawValue

**enums-m2-v1** — What does this code print?

```swift
enum Planet: Int {
    case mercury = 1, venus, earth, mars
}
print("Position: \(Planet.earth.rawValue)")
```

- ✅ Position: 3
- ❌ Position: 2
- ❌ Position: 1
- ❌ Position: earth

*Hint:* If the first case is 1, the next ones go up by one.

*Explanation:* mercury is 1, so venus is 2, earth 3, and mars 4.

> ES: ¿Qué imprime este código? · ✅ Posición: 3

**enums-m2-v2** — What does this code print?

```swift
enum Level: Int {
    case low = 10, medium = 20, high = 30
}
print(Level.medium.rawValue + Level.high.rawValue)
```

- ✅ 50
- ❌ 5
- ❌ mediumhigh
- ❌ 30

*Hint:* rawValue is the number that was assigned to each case.

*Explanation:* medium is 20 and high is 30, so the sum is 50. 5 would be using the positions 2 + 3, but here each case has its number written out.

> ES: ¿Qué imprime este código? · ✅ 50

**enums-m2-v3** — What does this code print?

```swift
enum Size: String {
    case small = "S", medium = "M", large
}
print(Size.small.rawValue, Size.large.rawValue)
```

- ✅ S large
- ❌ small large
- ❌ S L
- ❌ S nil

*Hint:* With String, a case without a value uses its own name.

*Explanation:* small has the value "S" written out. large has no value, and in a String enum the default rawValue is the case's name: "large". Swift doesn't make up "L" or leave it as nil.

> ES: ¿Qué imprime este código? · ✅ S grande

### Difícil · Associated values with case .x(let value) (`enums-h1`)

*Title (clave, sin traducir):* valores asociados con case .x(let valor)

**enums-h1-v1** — What does this code print?

```swift
enum Payment {
    case cash(Int)
    case card(number: String, installments: Int)
}
let payments: [Payment] = [.cash(200), .card(number: "1234", installments: 3), .cash(50)]
var totalCash = 0
var totalInstallments = 0
for payment in payments {
    switch payment {
    case .cash(let amount):
        totalCash += amount
    case .card(_, let installments):
        totalInstallments += installments
    }
}
print(totalCash, totalInstallments)
```

- ✅ 250 3
- ❌ 200 3
- ❌ 250 1
- ❌ 253 3

*Hint:* case .cash(let amount) takes out the value stored inside the case.

*Explanation:* There are two cash payments: 200 + 50 = 250. The card has 3 installments, which are added to totalInstallments. The _ ignores the card number.

> ES: ¿Qué imprime este código? · ✅ 250 3

**enums-h1-v2** — What does this code print?

```swift
enum Move {
    case forward(Int)
    case turn(degrees: Int)
}
let route: [Move] = [.forward(5), .turn(degrees: 90), .forward(3), .turn(degrees: 90)]
var distance = 0
var turns = 0
for m in route {
    switch m {
    case .forward(let steps):
        distance += steps
    case .turn(let degrees):
        turns += degrees
    }
}
print(distance, turns)
```

- ✅ 8 180
- ❌ 5 90
- ❌ 8 2
- ❌ 188 0

*Hint:* Each case takes out the associated value of that move.

*Explanation:* The two .forward moves add 5 + 3 = 8 to distance, and the two .turn moves add 90 + 90 = 180 to turns. 8 2 would be counting the turns instead of adding up their degrees.

> ES: ¿Qué imprime este código? · ✅ 8 180

**enums-h1-v3** — What does this code print?

```swift
enum Outcome {
    case success(points: Int)
    case error(String)
}
let games: [Outcome] = [.success(points: 10), .error("no network"), .success(points: 25)]
var total = 0
var errors = 0
for g in games {
    switch g {
    case .success(let points):
        total += points
    case .error:
        errors += 1
    }
}
print(total, errors)
```

- ✅ 35 1
- ❌ 10 1
- ❌ 35 0
- ❌ 25 1

*Hint:* case .error without let also matches, even though it doesn't read the text.

*Explanation:* The two .success cases add 10 + 25 = 35. The .error matches case .error even though its text isn't read, so errors is 1.

> ES: ¿Qué imprime este código? · ✅ 35 1

### Difícil · Enum with a computed property that uses switch (`enums-h2`)

*Title (clave, sin traducir):* enum con propiedad calculada que usa switch

**enums-h2-v1** — What does this code print?

```swift
enum Size {
    case small, medium, large
    var price: Int {
        switch self {
        case .small: return 50
        case .medium: return 70
        case .large: return 90
        }
    }
}
let order: [Size] = [.large, .small, .large]
var total = 0
for s in order {
    total += s.price
}
print(total)
```

- ✅ 230
- ❌ 210
- ❌ 140
- ❌ 180

*Hint:* Every time you ask for s.price, the switch checks which case self is.

*Explanation:* large is 90, small 50, and large again 90: 90 + 50 + 90 = 230.

> ES: ¿Qué imprime este código? · ✅ 230

**enums-h2-v2** — What does this code print?

```swift
enum Transport {
    case bike, truck, car
    var speed: Int {
        switch self {
        case .bike: return 15
        case .truck: return 40
        case .car: return 60
        }
    }
}
let trips: [Transport] = [.bike, .car, .bike]
var sum = 0
for t in trips {
    sum += t.speed
}
print(sum)
```

- ✅ 90
- ❌ 115
- ❌ 75
- ❌ 30

*Hint:* The bike appears twice in trips.

*Explanation:* speed returns a number depending on the case: 15 + 60 + 15 = 90. 115 would be adding one trip of each transport, and 75 counting the bike only once.

> ES: ¿Qué imprime este código? · ✅ 90

**enums-h2-v3** — What does this code print?

```swift
enum Shape {
    case square(side: Int)
    case rectangle(base: Int, height: Int)
    var area: Int {
        switch self {
        case .square(let side): return side * side
        case .rectangle(let b, let h): return b * h
        }
    }
}
let shapes: [Shape] = [.square(side: 3), .rectangle(base: 2, height: 5)]
print(shapes[0].area + shapes[1].area)
```

- ✅ 19
- ❌ 10
- ❌ 13
- ❌ 16

*Hint:* The area of a square is side × side.

*Explanation:* The square with side 3 has area 9 and the 2 × 5 rectangle has area 10: 9 + 10 = 19. 13 would be using the side without multiplying it, and 16 would be calculating 3 × 2 instead of 3 × 3.

> ES: ¿Qué imprime este código? · ✅ 19

## Documentación (knowledge.json)

**constantes-01** (constantes) — In Swift you store data with let or var. let declares a constant: once it has a value, it can't be changed. var declares a variable, which can be changed. Example: let name = "Ana" can't be reassigned, but with var lives = 3 you can later write lives = 2. If you try to change a constant, the code doesn't compile. Using let by default is recommended, and var only when the value is going to change.

> ES: En Swift guardas datos con let o con var. let declara una constante: después de darle un valor ya no se puede cambiar. var declara una variable, que sí se puede cambiar. Ejemplo: let nombre = "Ana" no se puede reasignar, pero con var vidas = 3 puedes escribir después vidas = 2. Si intentas cambiar una constante, el código no compila. Se recomienda usar let por defecto y var solo cuando el valor vaya a cambiar.

**constantes-02** (constantes) — Every value in Swift has a type. The most common ones are Int (whole numbers, like 3), Double (numbers with decimals, like 3.5), String (text in double quotes, like "Hello"), and Bool (true or false). Swift infers the type from the value: let age = 19 is Int, let price = 3.5 is Double, and let greeting = "Hello" is String. You can also write the type: let height: Double = 1.75. A variable can't later hold a value of another type.

> ES: Cada valor en Swift tiene un tipo. Los más comunes son Int (números enteros, como 3), Double (números con decimales, como 3.5), String (texto entre comillas dobles, como "Hola") y Bool (true o false). Swift infiere el tipo a partir del valor: let edad = 19 es Int, let precio = 3.5 es Double y let saludo = "Hola" es String. También puedes escribir el tipo: let altura: Double = 1.75. Una variable no puede guardar después un valor de otro tipo.

**constantes-03** (constantes) — To put the value of a constant or variable inside some text you use interpolation: \(name) inside the quotes. Example: let name = "Luis"; let age = 19; print("Hi, \(name). You are \(age) years old.") prints Hi, Luis. You are 19 years old. Inside \( ) you can also write operations, like \(age + 1).

> ES: Para meter el valor de una constante o variable dentro de un texto se usa la interpolación: \(nombre) dentro de las comillas. Ejemplo: let nombre = "Luis"; let edad = 19; print("Hola, \(nombre). Tienes \(edad) años.") imprime Hola, Luis. Tienes 19 años. Dentro de \( ) también puedes escribir operaciones, como \(edad + 1).

**constantes-04** (constantes) — The arithmetic operators are +, -, *, /, and %. With Int, division with / drops the decimals: 14 / 4 is 3. The % operator gives the remainder of the division: 14 % 4 is 2. Compound operators change a variable using its own value: x += 3 is the same as x = x + 3, and there are also -=, *=, and /=. They only work with var, because they change the value.

> ES: Los operadores aritméticos son +, -, *, / y %. Con Int, la división / descarta los decimales: 14 / 4 es 3. El operador % da el residuo de la división: 14 % 4 es 2. Los operadores compuestos cambian una variable usando su propio valor: x += 3 es lo mismo que x = x + 3, y también existen -=, *= y /=. Solo funcionan con var, porque cambian el valor.

**constantes-05** (constantes) — Swift doesn't mix Int and Double automatically: if apples is Int and price is Double, apples * price doesn't compile. You have to convert one of them, for example Double(apples) * price. When you convert a Double to Int with Int(3.9), the decimals are dropped and you get 3.

> ES: Swift no mezcla Int y Double automáticamente: si manzanas es Int y precio es Double, manzanas * precio no compila. Hay que convertir uno de los dos, por ejemplo Double(manzanas) * precio. Al convertir un Double a Int con Int(3.9) se descartan los decimales y queda 3.

**while-01** (ciclos) — The while loop repeats a block of code as long as a condition is true. The condition is evaluated BEFORE each pass, so if it's false from the start, the block doesn't run even once. Syntax: while condition { statements }. Example: var i = 1; while i <= 3 { print(i); i += 1 } prints 1, 2, and 3.

> ES: El ciclo while repite un bloque de código mientras una condición sea verdadera. La condición se evalúa ANTES de cada vuelta, así que si es falsa desde el inicio el bloque no se ejecuta ni una vez. Sintaxis: while condicion { instrucciones }. Ejemplo: var i = 1; while i <= 3 { print(i); i += 1 } imprime 1, 2 y 3.

**while-02** (ciclos) — To count with while you need three things: a starting variable (var counter = 1), a condition (counter <= 10), and an update inside the loop (counter += 1). If you forget the update, the condition never changes and you get an infinite loop.

> ES: Para contar con while necesitas tres cosas: una variable inicial (var contador = 1), una condición (contador <= 10) y una actualización dentro del ciclo (contador += 1). Si olvidas la actualización, la condición nunca cambia y se produce un ciclo infinito.

**while-03** (ciclos) — repeat-while is the version of while that evaluates the condition AFTER running the block, so it always runs at least once. Syntax: repeat { statements } while condition. Example: var n = 10; repeat { print(n) } while n < 5 prints 10 once even though the condition is false.

> ES: repeat-while es la variante de while que evalúa la condición DESPUÉS de ejecutar el bloque, por lo que siempre se ejecuta al menos una vez. Sintaxis: repeat { instrucciones } while condicion. Ejemplo: var n = 10; repeat { print(n) } while n < 5 imprime 10 una vez aunque la condición sea falsa.

**while-04** (ciclos) — break ends the loop immediately and continues with the code after the loop. continue skips the rest of the current pass and goes back to evaluating the condition. When you use continue in a while loop, make sure to update the variable before the continue so you don't create an infinite loop.

> ES: break termina el ciclo inmediatamente y continúa con el código que hay después del ciclo. continue salta el resto de la vuelta actual y pasa a evaluar la condición de nuevo. Al usar continue en un while, asegúrate de actualizar la variable antes del continue para no crear un ciclo infinito.

**while-05** (ciclos) — Searching for a value with while: var index = 0; var found = false; while index < numbers.count { if numbers[index] == target { found = true; break }; index += 1 }. Conditions can be nested with an if inside the while and combined with && and ||.

> ES: Buscar un valor con while: var indice = 0; var encontrado = false; while indice < numeros.count { if numeros[indice] == objetivo { encontrado = true; break }; indice += 1 }. Las condiciones pueden anidarse con if dentro del while y combinarse con && y ||.

**for-in-01** (ciclos) — The for-in loop goes through each element of a sequence: ranges, arrays, dictionaries, or strings. Syntax: for element in sequence { statements }. You don't need to create or update a counter by hand.

> ES: El ciclo for-in recorre cada elemento de una secuencia: rangos, arrays, diccionarios o strings. Sintaxis: for elemento in secuencia { instrucciones }. No necesitas crear ni actualizar un contador manualmente.

**for-in-02** (ciclos) — Ranges in Swift: 1...5 is a closed range that includes 5 (1, 2, 3, 4, 5). 1..<5 is a half-open range that does NOT include 5 (1, 2, 3, 4). Example: for number in 1...5 { print(number) }. If you don't need the value, use an underscore: for _ in 1...3 { print("Hello") }.

> ES: Rangos en Swift: 1...5 es un rango cerrado que incluye el 5 (1, 2, 3, 4, 5). 1..<5 es un rango semiabierto que NO incluye el 5 (1, 2, 3, 4). Ejemplo: for numero in 1...5 { print(numero) }. Si no necesitas el valor, usa guion bajo: for _ in 1...3 { print("Hola") }.

**for-in-03** (ciclos) — Looping over an array: let names = ["Ana", "Luis", "Sofia"]; for name in names { print("Hi, \(name)") }. If you also need the position, use enumerated(): for (index, name) in names.enumerated() { print(index, name) }.

> ES: Recorrer un array: let nombres = ["Ana", "Luis", "Sofía"]; for nombre in nombres { print("Hola, \(nombre)") }. Si además necesitas la posición, usa enumerated(): for (indice, nombre) in nombres.enumerated() { print(indice, nombre) }.

**for-in-04** (ciclos) — To filter inside a for-in loop, use if or the where clause. Adding up only the even numbers: var sum = 0; for n in numbers where n % 2 == 0 { sum += n }. The % operator returns the remainder of a division; a number is even if n % 2 == 0.

> ES: Para filtrar dentro de un for-in usa if o la cláusula where. Sumar solo los pares: var suma = 0; for n in numeros where n % 2 == 0 { suma += n }. El operador % devuelve el residuo de una división; un número es par si n % 2 == 0.

**if-else-01** (condicionales) — The if statement runs a block only if its condition is true. The condition must be of type Bool; it doesn't need parentheses, but the braces are required. Syntax: if condition { statements }. Example: let age = 20; if age >= 18 { print("Adult") } prints "Adult".

> ES: La sentencia if ejecuta un bloque solo si su condición es verdadera. La condición debe ser de tipo Bool; no necesita paréntesis, pero las llaves son obligatorias. Sintaxis: if condicion { instrucciones }. Ejemplo: let edad = 20; if edad >= 18 { print("Mayor de edad") } imprime "Mayor de edad".

**if-else-02** (condicionales) — else runs a block when the if condition is false, so exactly one of the two blocks always runs. Example: let temperature = 15; if temperature > 25 { print("It's hot") } else { print("It's not hot") } prints "It's not hot".

> ES: else ejecuta un bloque cuando la condición del if es falsa, así que siempre se ejecuta exactamente uno de los dos bloques. Ejemplo: let temperatura = 15; if temperatura > 25 { print("Hace calor") } else { print("No hace calor") } imprime "No hace calor".

**if-else-03** (condicionales) — Comparison operators in Swift: == (equal), != (not equal), > (greater than), < (less than), >= (greater than or equal), and <= (less than or equal). They all return a Bool. Careful: = assigns a value and == compares; writing if x = 5 is a compile error in Swift.

> ES: Operadores de comparación en Swift: == (igual), != (distinto), > (mayor), < (menor), >= (mayor o igual) y <= (menor o igual). Todos devuelven un Bool. Cuidado: = asigna un valor y == compara; escribir if x = 5 es un error de compilación en Swift.

**if-else-04** (condicionales) — else if checks several conditions in order. Swift evaluates them from top to bottom and runs only the first block whose condition is true; the rest are ignored. Example: if grade >= 90 { print("A") } else if grade >= 80 { print("B") } else { print("C") }. That's why order matters: if the condition grade >= 80 came first, a grade of 95 would print "B".

> ES: else if revisa varias condiciones en orden. Swift las evalúa de arriba hacia abajo y ejecuta solo el primer bloque cuya condición sea verdadera; las demás se ignoran. Ejemplo: if nota >= 90 { print("A") } else if nota >= 80 { print("B") } else { print("C") }. Por eso el orden importa: si la condición nota >= 80 fuera primero, una nota de 95 imprimiría "B".

**if-else-05** (condicionales) — Logical operators: && (and) is true only if both conditions are; || (or) is true if at least one is; ! (not) flips a Bool. Example: if age >= 18 && hasPermission { print("Can enter") }. You can also put an if inside another one (a nested if), although with && it's usually easier to read.

> ES: Operadores lógicos: && (y) es verdadero solo si las dos condiciones lo son; || (o) es verdadero si al menos una lo es; ! (no) invierte un Bool. Ejemplo: if edad >= 18 && tienePermiso { print("Puede entrar") }. También se puede poner un if dentro de otro (if anidado), aunque con && suele quedar más legible.

**switch-01** (condicionales) — switch compares a value against several cases and runs the first one that matches. Syntax: switch value { case option1: statements case option2: statements default: statements }. Example: let day = 2; switch day { case 1: print("Monday") case 2: print("Tuesday") default: print("Another day") } prints "Tuesday".

> ES: switch compara un valor con varios casos y ejecuta el primero que coincida. Sintaxis: switch valor { case opcion1: instrucciones case opcion2: instrucciones default: instrucciones }. Ejemplo: let dia = 2; switch dia { case 1: print("Lunes") case 2: print("Martes") default: print("Otro día") } imprime "Martes".

**switch-02** (condicionales) — In Swift, switch must be exhaustive: it has to cover every possible value. With Int or String it's impossible to list them all, so you add default at the end; if it's missing, the code doesn't compile. Unlike other languages, Swift doesn't need break: when a case finishes, the switch ends by itself and doesn't fall through to the next case.

> ES: En Swift, switch debe ser exhaustivo: tiene que cubrir todos los valores posibles. Con Int o String es imposible listarlos todos, por eso se agrega default al final; si falta, el código no compila. A diferencia de otros lenguajes, en Swift no hace falta break: al terminar un case, el switch termina solo y no pasa al siguiente case.

**switch-03** (condicionales) — A case can group several values separated by commas. Example: switch letter { case "a", "e", "i", "o", "u": print("Vowel") default: print("Consonant") }. Every case must have at least one statement; an empty case is a compile error.

> ES: Un case puede agrupar varios valores separados por comas. Ejemplo: switch letra { case "a", "e", "i", "o", "u": print("Vocal") default: print("Consonante") }. Cada case debe tener al menos una instrucción; un case vacío es un error de compilación.

**switch-04** (condicionales) — switch accepts ranges in its cases. Example: let temperature = 28; switch temperature { case ..<0: print("Freezing") case 0...15: print("Cold") case 16...25: print("Mild") default: print("Hot") } prints "Hot". 0...15 includes 15, and ..<0 stands for all values less than 0.

> ES: switch acepta rangos en los case. Ejemplo: let temperatura = 28; switch temperatura { case ..<0: print("Congelando") case 0...15: print("Frío") case 16...25: print("Templado") default: print("Calor") } imprime "Calor". 0...15 incluye el 15 y ..<0 representa todos los valores menores que 0.

**colecciones-01** (colecciones) — An Array stores several values of the same type, in order. It's written in square brackets, separated by commas: let fruits = ["apple", "pear", "grape"]. Each element has a position called an index, and the first one is 0, not 1: fruits[0] is "apple" and fruits[2] is "grape". An array of text is of type [String], and one of whole numbers is [Int].

> ES: Un Array guarda varios valores del mismo tipo, en orden. Se escribe entre corchetes y separados por comas: let frutas = ["manzana", "pera", "uva"]. Cada elemento tiene una posición llamada índice, y el primero es el 0, no el 1: frutas[0] es "manzana" y frutas[2] es "uva". Un array de textos es de tipo [String] y uno de números enteros es [Int].

**colecciones-02** (colecciones) — To change an array, it has to be declared with var. append adds an element to the end: tasks.append("read"). count tells you how many elements it has, and isEmpty tells you whether it's empty. remove(at: 0) removes the element at index 0, and the ones after it move up one place. Example: with var list = ["a", "b"], after list.append("c") list.count is 3.

> ES: Para modificar un array tiene que estar declarado con var. append agrega un elemento al final: tareas.append("leer"). count dice cuántos elementos tiene e isEmpty dice si está vacío. remove(at: 0) quita el elemento del índice 0 y los que siguen se recorren un lugar. Ejemplo: con var lista = ["a", "b"], después de lista.append("c") lista.count vale 3.

**colecciones-03** (colecciones) — With for-in you go through an array element by element: for price in prices { total += price } adds up all the prices. Valid indices go from 0 to count - 1. Asking for an index outside that range, like list[list.count], does compile, but when it runs the program stops with the error Index out of range. Watch out: after append or remove, the indices change.

> ES: Con for-in recorres un array elemento por elemento: for precio in precios { total += precio } suma todos los precios. Los índices válidos van de 0 a count - 1. Pedir un índice fuera de ese rango, como lista[lista.count], sí compila, pero al ejecutarse el programa se detiene con el error Index out of range. Ojo: después de append o remove, los índices cambian.

**colecciones-04** (colecciones) — A Dictionary stores key: value pairs, in no particular order: let prices = ["coffee": 30, "tea": 25]. You read it with the key: prices["coffee"] returns an optional (Int?), because the key might not exist; prices["juice"] is nil. Assigning with a new key adds the pair, and with one that already exists it replaces the value: prices["tea"] = 28. With prices["juice", default: 0] you get 0 instead of nil, which is useful for counting: tally[vote, default: 0] += 1.

> ES: Un Dictionary guarda pares clave: valor, sin orden: let precios = ["café": 30, "té": 25]. Se lee con la clave: precios["café"] devuelve un opcional (Int?), porque la clave podría no existir; precios["jugo"] es nil. Asignar con una clave nueva agrega el par, y con una que ya existe reemplaza el valor: precios["té"] = 28. Con precios["jugo", default: 0] obtienes 0 en lugar de nil, útil para contar: conteo[voto, default: 0] += 1.

**colecciones-05** (colecciones) — A Set stores values with no order and no repeats. You declare it by giving the type: var colors: Set = ["red", "blue"]. insert adds a value; if it was already there, the Set doesn't change. contains tells you whether a value is in it: colors.contains("red") is true. Since it has no order, you can't read it by index. It's useful for removing repeats: Set([1, 2, 2, 3]).count is 3.

> ES: Un Set guarda valores sin orden y sin repetidos. Se declara indicando el tipo: var colores: Set = ["rojo", "azul"]. insert agrega un valor; si ya estaba, el Set no cambia. contains dice si un valor está: colores.contains("rojo") es true. Como no tiene orden, no se lee por índice. Sirve para quitar repetidos: Set([1, 2, 2, 3]).count es 3.

**opcionales-01** (opcionales) — An optional is a value that may or may not exist. It's marked with ? after the type: var age: Int? can hold a number or nil, which means “there's no value”. A regular Int can never be nil: var x: Int = nil doesn't compile. Example: var nickname: String? = nil and later nickname = "Joe". To find out whether there's a value you can compare: nickname == nil is true when there's no value.

> ES: Un opcional es un valor que puede existir o no. Se marca con ? después del tipo: var edad: Int? puede guardar un número o nil, que significa «no hay valor». Un Int normal nunca puede ser nil: var x: Int = nil no compila. Ejemplo: var apodo: String? = nil y después apodo = "Pepe". Para saber si hay valor puedes comparar: apodo == nil es true cuando no hay valor.

**opcionales-02** (opcionales) — The ?? operator gives a default value when the optional is nil: let name = nickname ?? "Guest". If nickname has a value, that one is used; if it's nil, "Guest" is used. The result is no longer optional; it's a regular String. If you print an optional without unwrapping it, it shows up as Optional("Joe"), so it's a good idea to use ?? or if let before showing it.

> ES: El operador ?? da un valor por defecto cuando el opcional es nil: let nombre = apodo ?? "Invitado". Si apodo tiene valor se usa ese; si es nil se usa "Invitado". El resultado ya no es opcional, es un String normal. Si imprimes un opcional sin desenvolverlo aparece como Optional("Pepe"), por eso conviene usar ?? o if let antes de mostrarlo.

**opcionales-03** (opcionales) — if let unwraps an optional: if let name = pet { print(name) } else { print("No pet") }. If pet has a value, name receives it without the ? and the first block runs; if it's nil, the else runs. There's also the short form if let pet { ... }, which uses the same name inside the block.

> ES: if let desenvuelve un opcional: if let nombre = mascota { print(nombre) } else { print("No hay mascota") }. Si mascota tiene valor, nombre lo recibe ya sin el ? y se ejecuta el primer bloque; si es nil, se ejecuta el else. También existe la forma corta if let mascota { ... }, que usa el mismo nombre dentro del bloque.

**opcionales-04** (opcionales) — guard let checks at the start and leaves if there's no value: guard let name = entry else { continue }. The else is required to leave with return, continue, or break. After the guard, name is used without ? in the rest of the code. Inside a for loop, continue moves on to the next pass and break ends the loop. It's useful for leaving early instead of nesting many ifs.

> ES: guard let comprueba al inicio y sale si no hay valor: guard let nombre = entrada else { continue }. El else está obligado a salir con return, continue o break. Después del guard, nombre se usa sin ? en el resto del código. Dentro de un for, continue pasa a la siguiente vuelta y break termina el ciclo. Sirve para salir temprano en lugar de anidar muchos if.

**opcionales-05** (opcionales) — Some operations return optionals because they can fail: Int("15") returns 15, but Int("abc") and Int("7.5") return nil. Reading a dictionary does too: prices["juice"] can be nil. The ! sign forces the value out: Int("15")! is 15, but if the value is nil, ! stops the program when it runs. Only use ! if you're sure there's a value; otherwise, use if let, guard let, or ??.

> ES: Algunas operaciones devuelven opcionales porque pueden fallar: Int("15") devuelve 15, pero Int("abc") e Int("7.5") devuelven nil. Leer un diccionario también: precios["jugo"] puede ser nil. El signo ! saca el valor a la fuerza: Int("15")! es 15, pero si el valor es nil, ! detiene el programa al ejecutarse. Usa ! solo si estás seguro de que hay valor; si no, usa if let, guard let o ??.

**funciones-01** (funciones) — A function groups code so you can reuse it. It's declared with func, a name, and its parameters in parentheses: func greet(name: String) { print("Hello, \(name)") }. Declaring it doesn't run it: the code runs every time you call it, for example greet(name: "Ana"). When you call it, you write the parameter's label, a colon, and the value.

> ES: Una función agrupa código para reutilizarlo. Se declara con func, un nombre y sus parámetros entre paréntesis: func saludar(nombre: String) { print("Hola, \(nombre)") }. Declararla no la ejecuta: el código corre cada vez que la llamas, por ejemplo saludar(nombre: "Ana"). Al llamarla escribes la etiqueta del parámetro, dos puntos y el valor.

**funciones-02** (funciones) — A function can return a value. The type is given with -> after the parameters, and the value with return: func double(number: Int) -> Int { return number * 2 }. The result can be stored or used in an operation: with let x = double(number: 4) + 1, x is 9. As soon as return runs, the function ends.

> ES: Una función puede devolver un valor. El tipo se indica con -> después de los parámetros y el valor con return: func doble(numero: Int) -> Int { return numero * 2 }. El resultado se puede guardar o usar en una operación: con let x = doble(numero: 4) + 1, x vale 9. En cuanto se ejecuta return, la función termina.

**funciones-03** (funciones) — Each parameter can have an external label, used when calling, and an internal name, used inside the function: func move(_ steps: Int, toward direction: String). The underscore _ removes the label, so you call it as move(3, toward: "north"). Inside the function you use steps and direction. If you write just one name, like in func greet(name: String), it works for both.

> ES: Cada parámetro puede tener una etiqueta externa, que se usa al llamar, y un nombre interno, que se usa dentro de la función: func mover(_ pasos: Int, hacia direccion: String). El guion bajo _ quita la etiqueta, así que se llama mover(3, hacia: "norte"). Dentro de la función se usan pasos y direccion. Si escribes un solo nombre, como en func saludar(nombre: String), sirve para las dos cosas.

**funciones-04** (funciones) — A parameter can have a default value, written with = in the declaration: func order(_ drink: String, size: String = "medium"). When you call it you can leave out that argument and the default value is used: order("Coffee") uses "medium", and order("Tea", size: "large") replaces it. Parameters without a default value always have to be passed.

> ES: Un parámetro puede tener un valor por defecto, escrito con = en la declaración: func pedir(_ bebida: String, tamaño: String = "mediano"). Al llamarla puedes omitir ese argumento y se usa el valor por defecto: pedir("Café") usa "mediano", y pedir("Té", tamaño: "grande") lo reemplaza. Los parámetros sin valor por defecto siempre se tienen que pasar.

**funciones-05** (funciones) — A closure is a function without a name that's written in braces and passed as an argument. map applies the closure to each element and returns a new array of the same size: [1, 2, 3].map { $0 * 10 } gives [10, 20, 30]. filter keeps only the elements for which the closure returns true: [5, 12, 8].filter { $0 > 6 } gives [12, 8]. $0 is the current element, and the original array doesn't change.

> ES: Un closure es una función sin nombre que se escribe entre llaves y se pasa como argumento. map aplica el closure a cada elemento y devuelve un array nuevo del mismo tamaño: [1, 2, 3].map { $0 * 10 } da [10, 20, 30]. filter se queda solo con los elementos para los que el closure da true: [5, 12, 8].filter { $0 > 6 } da [12, 8]. $0 es el elemento actual, y el array original no cambia.

**funciones-06** (funciones) — reduce combines all the elements into a single value. It takes an initial value and a closure with two pieces of data: the accumulated value ($0) and the current element ($1). [4, 7, 2].reduce(0) { $0 + $1 } gives 13; with an initial value of 10 it would give 23. reduce(0, +) is the short way to add. They can be chained: numbers.filter { $0 % 2 == 0 }.map { $0 * 3 }.reduce(0, +) first filters, then transforms, and finally adds.

> ES: reduce combina todos los elementos en un solo valor. Recibe un valor inicial y un closure con dos datos: lo acumulado ($0) y el elemento actual ($1). [4, 7, 2].reduce(0) { $0 + $1 } da 13; con valor inicial 10 daría 23. reduce(0, +) es la forma corta de sumar. Se pueden encadenar: numeros.filter { $0 % 2 == 0 }.map { $0 * 3 }.reduce(0, +) primero filtra, luego transforma y al final suma.

**structs-clases-01** (structs-clases) — A struct creates your own type that groups related data into properties: struct Book { var title: String; var pages: Int }. Each property has var or let, a name, and a type, just like a variable. By convention, the type's name starts with a capital letter (Book) and the properties' names with a lowercase letter (title).

> ES: Un struct crea un tipo propio que agrupa datos relacionados en propiedades: struct Libro { var titulo: String; var paginas: Int }. Cada propiedad lleva var o let, un nombre y un tipo, igual que una variable. Por convención, el nombre del tipo empieza con mayúscula (Libro) y el de las propiedades con minúscula (titulo).

**structs-clases-02** (structs-clases) — To create an instance of a struct you use the initializer that Swift generates by itself, with one label per property: var book = Book(title: "Dune", pages: 600). Properties are read with a dot: book.title is "Dune". If the instance is var you can change them: book.pages = 650. If you declare it with let, none of its properties can be changed.

> ES: Para crear una instancia de un struct usas el inicializador que Swift genera solo, con una etiqueta por propiedad: var libro = Libro(titulo: "Dune", paginas: 600). Las propiedades se leen con punto: libro.titulo es "Dune". Si la instancia es var puedes cambiarlas: libro.paginas = 650. Si la declaras con let, ninguna de sus propiedades se puede cambiar.

**structs-clases-03** (structs-clases) — A method is a function inside a type. In a struct, a method that changes the struct's own properties is marked with mutating: mutating func increment() { value += 1 }. Without mutating it doesn't compile, because a struct's methods can't modify it by default. A mutating method can only be called on an instance declared with var.

> ES: Un método es una función dentro de un tipo. En un struct, el método que cambia sus propias propiedades se marca con mutating: mutating func incrementar() { valor += 1 }. Sin mutating no compila, porque los métodos de un struct no pueden modificarlo por defecto. Un método mutating solo se puede llamar sobre una instancia declarada con var.

**structs-clases-04** (structs-clases) — A class also groups properties and methods, but Swift doesn't generate an init with its properties for it. If any property has no initial value, you have to write an init that gives all of them a value: class Player { var name: String; init(name: String) { self.name = name } }. self.name is the property and name is the parameter. A class's methods don't use mutating.

> ES: Una class también agrupa propiedades y métodos, pero Swift no le genera un init con sus propiedades. Si alguna propiedad no tiene valor inicial, tienes que escribir un init que les dé valor a todas: class Jugador { var nombre: String; init(nombre: String) { self.nombre = nombre } }. self.nombre es la propiedad y nombre es el parámetro. Los métodos de una class no usan mutating.

**structs-clases-05** (structs-clases) — Structs are value types and classes are reference types. When you copy a struct (var b = a) you get an independent copy: changing b doesn't change a. When you copy a class (let a2 = a1) both point to the same object: changing a2.balance also changes a1.balance. That's why, with let, you can't change the properties of a struct, but you can change the var properties of a class.

> ES: Los structs son tipos por valor y las clases son tipos por referencia. Al copiar un struct (var b = a) obtienes una copia independiente: cambiar b no cambia a. Al copiar una clase (let c2 = c1) las dos apuntan al mismo objeto: cambiar c2.saldo también cambia c1.saldo. Por eso, con let no puedes cambiar las propiedades de un struct, pero sí las propiedades var de una clase.

**enums-01** (enums) — An enum defines a type with a closed set of cases: enum Season { case spring, summer, fall, winter }. Cases are written with case, on one line separated by commas or one per line. A variable of that type can only be one of those cases: var today = Season.summer. That way Swift prevents invalid values, like misspelled text.

> ES: Un enum define un tipo con un conjunto cerrado de casos: enum Estacion { case primavera, verano, otoño, invierno }. Los casos se escriben con case, en una línea separados por comas o uno por línea. Una variable de ese tipo solo puede valer uno de esos casos: var hoy = Estacion.verano. Así Swift evita valores inválidos, como un texto mal escrito.

**enums-02** (enums) — When Swift already knows the type, you can write just .case without the enum's name: var heading: Direction = .north and later heading = .south. It works because heading is already of type Direction. The same happens when comparing (if heading == .south) and in the cases of a switch. On the other hand, let h = .south doesn't compile: Swift doesn't know which enum it belongs to.

> ES: Cuando Swift ya sabe el tipo, puedes escribir solo .caso sin el nombre del enum: var rumbo: Direccion = .norte y después rumbo = .sur. Funciona porque rumbo ya es de tipo Direccion. Lo mismo pasa al comparar (if rumbo == .sur) y en los case de un switch. En cambio, let r = .sur no compila: Swift no sabe de qué enum es.

**enums-03** (enums) — switch is the natural way to decide based on an enum: switch light { case .red: print("Stop") case .yellow: print("Caution") case .green: print("Go") }. The switch must cover every case; if one is missing and there's no default, it doesn't compile. A case can group several: case .saturday, .sunday. In Swift you don't write break: when a case finishes, the switch ends.

> ES: switch es la forma natural de decidir según un enum: switch luz { case .rojo: print("Alto") case .amarillo: print("Precaución") case .verde: print("Avanza") }. El switch debe cubrir todos los casos; si falta uno y no hay default, no compila. Un case puede agrupar varios: case .sabado, .domingo. En Swift no se escribe break: al terminar un case, termina el switch.

**enums-04** (enums) — An enum can have a raw value (rawValue) of type Int or String, given after the name: enum Planet: Int { case mercury = 1, venus, earth }. With Int, cases without a value take the next number: venus is 2 and earth is 3. With String, if you don't write a value, the rawValue is the case's name. You read it with .rawValue: Planet.earth.rawValue is 3.

> ES: Un enum puede tener un valor bruto (rawValue) de tipo Int o String, que se indica después del nombre: enum Planeta: Int { case mercurio = 1, venus, tierra }. Con Int, los casos sin valor toman el siguiente número: venus es 2 y tierra es 3. Con String, si no escribes valor, el rawValue es el nombre del caso. Se lee con .rawValue: Planeta.tierra.rawValue es 3.

**enums-05** (enums) — A case can carry associated values, which change with each instance: enum Payment { case cash(Int); case card(installments: Int) }. You create one with let p = Payment.cash(200). To read the value you use a switch with let: case .cash(let amount): print(amount). An enum can also have computed properties that use switch self to return a different value for each case, for example the price of each size.

> ES: Un caso puede llevar valores asociados, que cambian en cada instancia: enum Pago { case efectivo(Int); case tarjeta(cuotas: Int) }. Se crea con let p = Pago.efectivo(200). Para leer el valor se usa switch con let: case .efectivo(let monto): print(monto). Un enum también puede tener propiedades calculadas que usan switch self para devolver un valor distinto en cada caso, por ejemplo el precio de cada talla.
