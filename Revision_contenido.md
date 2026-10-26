# Revisión del contenido nuevo (24 oct 2026)

Todo el código de este archivo se ejecutó en Swift: la respuesta marcada con ✅ es lo que realmente imprime, el error que da o la línea donde se detiene.
Este archivo es solo para revisar; no hace falta agregarlo al commit.

## Constantes, variables y tipos (bloque 1)

### Fácil · let vs var: cuál se puede cambiar (`constantes-e1`)

**constantes-e1-v2** — ¿Con qué palabra declaras un dato que vas a cambiar después, como el puntaje de un juego?

- ✅ var
- ❌ let
- ❌ const
- ❌ func

*Pista:* Piensa en cuál de las dos permite volver a asignar el valor.

*Explicación:* var declara una variable: después puedes escribir puntaje = 20. let declara una constante, que ya no se puede reasignar. const no existe en Swift y func sirve para declarar funciones.

**constantes-e1-v3** — ¿Qué pasa con este código?

```swift
let dias = 7
dias = 8
```

- ✅ No compila: dias es una constante y no se puede cambiar
- ❌ dias vale 8
- ❌ dias vale 7 y la segunda línea se ignora
- ❌ dias vale 15

*Pista:* Fíjate con qué palabra se declaró dias.

*Explicación:* dias se declaró con let, así que es una constante: la línea dias = 8 da un error al compilar. No se ignora ni se suma; para poder cambiarla habría que declararla con var.

### Fácil · inferencia de tipos: qué tipo tiene let x = 3.5 (`constantes-e2`)

**constantes-e2-v3** — ¿Qué tipo infiere Swift para activo?

```swift
let activo = true
```

- ✅ Bool
- ❌ String
- ❌ Int
- ❌ Double

*Pista:* true y false son los únicos valores de un tipo especial para sí/no.

*Explicación:* true es un valor booleano, así que Swift infiere Bool. No es String porque no lleva comillas, y no es un número.

### Fácil · interpolación de strings con \(…) (`constantes-e3`)

**constantes-e3-v2** — ¿Qué imprime este código?

```swift
let producto = "Café"
let precio = 35
print("Un \(producto) cuesta \(precio) pesos.")
```

- ✅ Un Café cuesta 35 pesos.
- ❌ Un \(producto) cuesta \(precio) pesos.
- ❌ Un producto cuesta precio pesos.
- ❌ Un Café cuesta precio pesos.

*Pista:* Lo que va dentro de \( ) se reemplaza por su valor.

*Explicación:* La interpolación \(producto) pone el valor de producto (Café) y \(precio) pone 35. Las demás opciones dejan el código o el nombre de la variable en lugar de su valor.

**constantes-e3-v3** — ¿Qué imprime este código?

```swift
let a = 4
let b = 6
print("La suma de \(a) y \(b) es \(a + b)")
```

- ✅ La suma de 4 y 6 es 10
- ❌ La suma de 4 y 6 es 46
- ❌ La suma de a y b es a + b
- ❌ La suma de 4 y 6 es 4 + 6

*Pista:* Dentro de \( ) también se pueden hacer operaciones.

*Explicación:* \(a + b) primero calcula 4 + 6 = 10 y luego lo pone en el texto. No se pegan los dígitos (46) porque a y b son Int, no textos.

### Intermedio · Encuentra la línea que no compila (`constantes-m1`)

**constantes-m1-v2** — Este código no compila. ¿Qué línea causa el error?

```swift
var nivel = 1
let nombre = "Ana"
nivel = nivel + 1
nombre = "Luis"
```

- ✅ nombre = "Luis"
- ❌ nivel = nivel + 1
- ❌ let nombre = "Ana"
- ❌ var nivel = 1

*Pista:* Busca la línea que cambia algo declarado con let.

*Explicación:* nombre se declaró con let, así que no se puede reasignar. nivel sí se puede cambiar porque se declaró con var, y las líneas que declaran no tienen error.

**constantes-m1-v3** — Este código no compila. ¿Qué línea causa el error?

```swift
let maximo = 100
var energia = 80
maximo -= 10
energia += 30
```

- ✅ maximo -= 10
- ❌ energia += 30
- ❌ var energia = 80
- ❌ let maximo = 100

*Pista:* -= y += también cambian el valor, igual que una asignación.

*Explicación:* maximo -= 10 es lo mismo que maximo = maximo - 10, y maximo es una constante (let). energia += 30 está bien porque energia es var.

### Intermedio · sumar Int con Double: cuál línea compila (`constantes-m2`)

**constantes-m2-v2** — ¿Cuál de estas líneas compila para calcular el pago?

```swift
let horas = 8        // Int
let tarifa = 52.5    // Double
```

- ✅ let pago = Double(horas) * tarifa
- ❌ let pago = horas * tarifa
- ❌ let pago = String(horas) * tarifa
- ❌ let pago: Double = horas * tarifa

*Pista:* Swift no multiplica un Int por un Double: primero hay que convertir uno de los dos.

*Explicación:* Double(horas) convierte el 8 a 8.0 y así los dos valores son Double. horas * tarifa mezcla Int con Double; String(horas) es texto; y declarar pago como Double no convierte a horas.

**constantes-m2-v3** — ¿Cuál de estas líneas compila para calcular la calificación total?

```swift
let base = 7        // Int
let bono = 1.5      // Double
```

- ✅ let total = Double(base) + bono
- ❌ let total = base + bono
- ❌ let total = Int(base) + bono
- ❌ let total: Int = base + bono

*Pista:* Para sumar, los dos valores tienen que ser del mismo tipo.

*Explicación:* Double(base) convierte el 7 a 7.0 y se puede sumar con 1.5. Int(base) sigue siendo Int, y escribir total: Int no cambia el tipo de bono.

### Difícil (jefe) · predecir el valor final tras +=, -=, *=, / y % (`constantes-h1`)

**constantes-h1-v2** — ¿Qué imprime este código?

```swift
var x = 4
x *= 5
x += 6
x -= 4
let cociente = x / 4
let residuo = x % 4
print(cociente, residuo)
```

- ✅ 5 2
- ❌ 5.5 2
- ❌ 2 5
- ❌ 6 2

*Pista:* Entre dos Int, / descarta los decimales y % da lo que sobra.

*Explicación:* x pasa por 4 → 20 → 26 → 22. 22 / 4 da 5 (sin decimales, porque son Int) y 22 % 4 da 2, lo que sobra. 5.5 sería con Double y 6 sería redondear.

**constantes-h1-v3** — ¿Qué imprime este código?

```swift
var x = 10
x -= 3
x *= 3
x += 2
let cociente = x / 5
let residuo = x % 5
print(cociente, residuo)
```

- ✅ 4 3
- ❌ 4.6 3
- ❌ 3 4
- ❌ 5 3

*Pista:* Calcula x paso por paso y recuerda que / entre Int no da decimales.

*Explicación:* x pasa por 10 → 7 → 21 → 23. 23 / 5 da 4 (se descartan los decimales) y 23 % 5 da 3. 4.6 sería con Double y 5 sería redondear.

## Condicionales (bloque 1)

### Fácil · sintaxis básica de if (`condicionales-e1`)

**condicionales-e1-v2** — ¿Qué imprime este código, en orden?

```swift
let saldo = 50
if saldo > 100 {
    print("Puedes comprarlo")
}
print("Gracias")
```

- ✅ Solo «Gracias»
- ❌ Puedes comprarlo / Gracias
- ❌ Solo «Puedes comprarlo»
- ❌ Nada

*Pista:* ¿50 es mayor que 100? ¿Y la última línea está dentro o fuera del if?

*Explicación:* 50 > 100 es falso, así que el bloque del if no se ejecuta. print("Gracias") está fuera del if, así que se ejecuta siempre.

**condicionales-e1-v3** — ¿Qué imprime este código, en orden?

```swift
let bateria = 15
if bateria < 20 {
    print("Batería baja")
}
print("Listo")
```

- ✅ Batería baja / Listo
- ❌ Solo «Listo»
- ❌ Solo «Batería baja»
- ❌ Nada

*Pista:* Revisa la condición y luego lo que está fuera de las llaves.

*Explicación:* 15 < 20 es verdadero, así que se imprime «Batería baja». Después se ejecuta print("Listo"), que está fuera del if y corre siempre.

### Fácil · else para el caso contrario (`condicionales-e2`)

**condicionales-e2-v2** — ¿Qué imprime este código?

```swift
let nota = 72
if nota >= 60 {
    print("Aprobado")
} else {
    print("Reprobado")
}
```

- ✅ Aprobado
- ❌ Reprobado
- ❌ Las dos frases
- ❌ Nada

*Pista:* else solo se ejecuta cuando la condición del if es falsa.

*Explicación:* 72 >= 60 es verdadero, así que se ejecuta el bloque del if. El else se salta: nunca se ejecutan los dos bloques.

**condicionales-e2-v3** — ¿Qué imprime este código?

```swift
let hora = 21
if hora < 12 {
    print("Buenos días")
} else {
    print("Buenas noches")
}
```

- ✅ Buenas noches
- ❌ Buenos días
- ❌ Las dos frases
- ❌ Nada

*Pista:* ¿21 es menor que 12?

*Explicación:* 21 < 12 es falso, así que se salta el if y se ejecuta el else. Siempre se ejecuta exactamente uno de los dos bloques.

### Fácil · operadores de comparación >, == y != (`condicionales-e3`)

**condicionales-e3-v2** — ¿Qué imprime este código?

```swift
let x = 9
let y = 9
print(x > y, x == y, x != y)
```

- ✅ false true false
- ❌ true true false
- ❌ false true true
- ❌ true false true

*Pista:* Si dos números son iguales, ninguno es mayor que el otro.

*Explicación:* 9 > 9 es false porque son iguales; 9 == 9 es true; y 9 != 9 es false, porque != pregunta si son distintos.

**condicionales-e3-v3** — ¿Qué imprime este código?

```swift
let a = 12
let b = 5
print(a > b, a == b, a != b)
```

- ✅ true false true
- ❌ false false true
- ❌ true true false
- ❌ true false false

*Pista:* != significa «es distinto de».

*Explicación:* 12 > 5 es true; 12 == 5 es false; y 12 != 5 es true porque son distintos.

### Intermedio · else if: qué rama se ejecuta (`condicionales-m1`)

**condicionales-m1-v2** — ¿Qué imprime este código?

```swift
let velocidad = 95
if velocidad > 120 {
    print("Multa grave")
} else if velocidad > 90 {
    print("Multa leve")
} else if velocidad > 60 {
    print("Advertencia")
} else {
    print("Sin multa")
}
```

- ✅ Multa leve
- ❌ Advertencia
- ❌ Multa leve / Advertencia
- ❌ Sin multa

*Pista:* Las condiciones se revisan de arriba hacia abajo y solo se ejecuta la primera que se cumple.

*Explicación:* 95 > 120 es falso; 95 > 90 es verdadero, así que imprime «Multa leve» y se salta el resto. Aunque 95 > 60 también es cierto, esa rama ya no se revisa.

**condicionales-m1-v3** — ¿Qué imprime este código?

```swift
let edad = 10
if edad >= 65 {
    print("Boleto de adulto mayor")
} else if edad >= 18 {
    print("Boleto de adulto")
} else if edad >= 12 {
    print("Boleto juvenil")
} else {
    print("Boleto infantil")
}
```

- ✅ Boleto infantil
- ❌ Boleto juvenil
- ❌ Boleto juvenil / Boleto infantil
- ❌ Boleto de adulto

*Pista:* Revisa cada condición en orden. ¿Alguna se cumple con 10?

*Explicación:* 10 no es >= 65, ni >= 18, ni >= 12, así que ninguna condición se cumple y se ejecuta el else: «Boleto infantil». Solo se ejecuta una rama.

### Intermedio · combinar condiciones con && y || (`condicionales-m2`)

**condicionales-m2-v2** — ¿Qué imprime este código?

```swift
let edad = 20
let tieneBoleto = false
if edad >= 18 && tieneBoleto {
    print("Puede entrar")
}
if edad >= 18 || tieneBoleto {
    print("Puede esperar en la fila")
}
```

- ✅ Solo «Puede esperar en la fila»
- ❌ Solo «Puede entrar»
- ❌ «Puede entrar» y «Puede esperar en la fila»
- ❌ Nada

*Pista:* && necesita que las dos partes sean verdaderas; || con una basta.

*Explicación:* edad >= 18 es true pero tieneBoleto es false: con && el resultado es false, así que no entra. Con || basta con que una sea true, así que sí imprime «Puede esperar en la fila».

**condicionales-m2-v3** — ¿Qué imprime este código?

```swift
let calificacion = 85
let asistencia = 95
if calificacion >= 90 || asistencia >= 90 {
    print("Diploma")
}
if calificacion >= 80 && asistencia >= 80 {
    print("Constancia")
}
```

- ✅ «Diploma» y «Constancia»
- ❌ Solo «Diploma»
- ❌ Solo «Constancia»
- ❌ Nada

*Pista:* Evalúa cada if por separado: los dos se revisan.

*Explicación:* En el primero, 85 >= 90 es false pero 95 >= 90 es true, y con || basta una: imprime «Diploma». En el segundo, las dos partes son true, así que && también se cumple: imprime «Constancia».

### Intermedio · switch con varios valores en un case (`condicionales-m3`)

**condicionales-m3-v2** — ¿Qué imprime este código?

```swift
let letra = "e"
switch letra {
case "a", "e", "i", "o", "u":
    print("Vocal")
case "y":
    print("A veces vocal")
default:
    print("Consonante")
}
```

- ✅ Vocal
- ❌ Consonante
- ❌ A veces vocal
- ❌ Vocal / Consonante

*Pista:* Un case con varios valores separados por comas se cumple si coincide cualquiera.

*Explicación:* "e" está en la lista del primer case, así que imprime «Vocal». En Swift el switch termina al acabar ese case, así que no sigue al default.

**condicionales-m3-v3** — ¿Qué imprime este código?

```swift
let mes = 4
switch mes {
case 12, 1, 2:
    print("Invierno")
case 3, 4, 5:
    print("Primavera")
case 6, 7, 8:
    print("Verano")
default:
    print("Otoño")
}
```

- ✅ Primavera
- ❌ Invierno
- ❌ Otoño
- ❌ Primavera / Verano

*Pista:* Busca el case que contiene el 4.

*Explicación:* El 4 está en case 3, 4, 5, así que imprime «Primavera». Solo se ejecuta un case: el switch no continúa con los siguientes.

### Difícil (jefe) · Clasificar una calificación (`condicionales-h1`)

**condicionales-h1-v2** — Este código debería imprimir «Fiebre alta» para 39.5, pero imprime otra cosa. ¿Cuál es el problema?

```swift
let temperatura = 39.5
if temperatura >= 37.5 {
    print("Fiebre")
} else if temperatura >= 39 {
    print("Fiebre alta")
} else {
    print("Normal")
}
```

- ✅ La condición >= 37.5 va primero y también atrapa al 39.5
- ❌ Un Double no se puede comparar con >=
- ❌ Falta un else if solo para el 39.5
- ❌ Debería usar > en lugar de >=

*Pista:* Solo se ejecuta la primera condición que se cumple. ¿Cuál es?

*Explicación:* 39.5 >= 37.5 ya es verdadero, así que imprime «Fiebre» y nunca llega a revisar >= 39. La condición más estricta (>= 39) debe ir primero. Los Double sí se comparan con >=, y cambiar a > no cambia nada aquí.

**condicionales-h1-v3** — Este código debería imprimir «Descuento grande» para una compra de 1500, pero imprime otra cosa. ¿Cuál es el problema?

```swift
let compra = 1500
if compra > 500 {
    print("Descuento chico")
} else if compra > 1000 {
    print("Descuento grande")
} else {
    print("Sin descuento")
}
```

- ✅ La condición > 500 va primero y también atrapa al 1500
- ❌ Falta un else if solo para el 1500
- ❌ Un if solo puede tener un else if
- ❌ Hay que usar >= en lugar de >

*Pista:* ¿1500 cumple la primera condición?

*Explicación:* 1500 > 500 es verdadero, así que imprime «Descuento chico» y se salta el resto. Hay que revisar primero > 1000. Un if puede tener varios else if, y >= no cambia el resultado con 1500.

### Difícil (jefe) · switch con rangos y default (`condicionales-h2`)

**condicionales-h2-v2** — ¿Qué imprime este código?

```swift
let edad = 13
switch edad {
case 0..<3:
    print("Bebé")
case 3..<13:
    print("Niño")
case 13...17:
    print("Adolescente")
default:
    print("Adulto")
}
```

- ✅ Adolescente
- ❌ Niño
- ❌ Niño / Adolescente
- ❌ Adulto

*Pista:* ..< no incluye el último número; ... sí lo incluye.

*Explicación:* 3..<13 va del 3 al 12, así que el 13 no entra ahí. 13...17 incluye el 13, así que imprime «Adolescente». Solo se ejecuta un case.

**condicionales-h2-v3** — ¿Qué imprime este código?

```swift
let puntos = 70
switch puntos {
case ..<50:
    print("Reprobado")
case 50..<70:
    print("Suficiente")
case 70..<90:
    print("Bien")
default:
    print("Excelente")
}
```

- ✅ Bien
- ❌ Suficiente
- ❌ Suficiente / Bien
- ❌ Excelente

*Pista:* Fíjate si el 70 está incluido en 50..<70.

*Explicación:* 50..<70 llega hasta el 69, así que el 70 no entra. 70..<90 sí empieza en 70, así que imprime «Bien».

## Colecciones (bloque 1)

### Documentación

**colecciones-01** — Un Array guarda varios valores del mismo tipo, en orden. Se escribe entre corchetes y separados por comas: let frutas = ["manzana", "pera", "uva"]. Cada elemento tiene una posición llamada índice, y el primero es el 0, no el 1: frutas[0] es "manzana" y frutas[2] es "uva". Un array de textos es de tipo [String] y uno de números enteros es [Int].

**colecciones-02** — Para modificar un array tiene que estar declarado con var. append agrega un elemento al final: tareas.append("leer"). count dice cuántos elementos tiene e isEmpty dice si está vacío. remove(at: 0) quita el elemento del índice 0 y los que siguen se recorren un lugar. Ejemplo: con var lista = ["a", "b"], después de lista.append("c") lista.count vale 3.

**colecciones-03** — Con for-in recorres un array elemento por elemento: for precio in precios { total += precio } suma todos los precios. Los índices válidos van de 0 a count - 1. Pedir un índice fuera de ese rango, como lista[lista.count], sí compila, pero al ejecutarse el programa se detiene con el error Index out of range. Ojo: después de append o remove, los índices cambian.

**colecciones-04** — Un Dictionary guarda pares clave: valor, sin orden: let precios = ["café": 30, "té": 25]. Se lee con la clave: precios["café"] devuelve un opcional (Int?), porque la clave podría no existir; precios["jugo"] es nil. Asignar con una clave nueva agrega el par, y con una que ya existe reemplaza el valor: precios["té"] = 28. Con precios["jugo", default: 0] obtienes 0 en lugar de nil, útil para contar: conteo[voto, default: 0] += 1.

**colecciones-05** — Un Set guarda valores sin orden y sin repetidos. Se declara indicando el tipo: var colores: Set = ["rojo", "azul"]. insert agrega un valor; si ya estaba, el Set no cambia. contains dice si un valor está: colores.contains("rojo") es true. Como no tiene orden, no se lee por índice. Sirve para quitar repetidos: Set([1, 2, 2, 3]).count es 3.

### Fácil · Acceder a un array por índice (`colecciones-e1`)

**colecciones-e1-v2** — ¿Qué imprime este código?

```swift
let dias = ["lunes", "martes", "miércoles", "jueves"]
print(dias[1])
```

- ✅ martes
- ❌ lunes
- ❌ miércoles
- ❌ jueves

*Pista:* El primer elemento de un array está en el índice 0.

*Explicación:* Los índices empiezan en 0: dias[0] es lunes y dias[1] es martes. Si contaras desde 1 elegirías lunes.

**colecciones-e1-v3** — ¿Qué imprime este código?

```swift
let numeros = [10, 20, 30, 40, 50]
print(numeros[0] + numeros[3])
```

- ✅ 50
- ❌ 40
- ❌ 70
- ❌ Error: el índice 0 no existe

*Pista:* numeros[0] es el primero. ¿Cuál es el que está en el índice 3?

*Explicación:* numeros[0] es 10 y numeros[3] es 40 (el cuarto elemento), así que la suma es 50. Con 40 contarías desde 1, y el índice 0 sí existe: es el primero.

### Fácil · append y count (`colecciones-e2`)

**colecciones-e2-v2** — ¿Cuántos elementos tiene nombres al final?

```swift
var nombres = ["Ana"]
nombres.append("Beto")
nombres.append("Caro")
```

- ✅ 3 elementos
- ❌ 1 elemento
- ❌ 2 elementos
- ❌ 4 elementos

*Pista:* Cada append agrega un elemento al final.

*Explicación:* Empieza con 1 elemento y cada append agrega uno más: 1 + 2 = 3.

**colecciones-e2-v3** — ¿Cuántos elementos tiene compras al final?

```swift
var compras = ["pan", "leche", "huevos"]
compras.append("café")
compras.remove(at: 0)
```

- ✅ 3 elementos
- ❌ 4 elementos
- ❌ 2 elementos
- ❌ 5 elementos

*Pista:* append suma uno y remove(at:) quita uno.

*Explicación:* Empieza con 3, append lo deja en 4 y remove(at: 0) quita el pan, así que quedan 3: leche, huevos y café.

### Intermedio · recorrer un array y sumar sus elementos (`colecciones-m1`)

**colecciones-m1-v2** — ¿Qué imprime este código?

```swift
let goles = [2, 0, 3, 1]
var total = 0
for g in goles {
    total += g
}
print(total)
```

- ✅ 6
- ❌ 1
- ❌ 4
- ❌ 3

*Pista:* En cada vuelta, total suma el elemento actual.

*Explicación:* total va 0 → 2 → 2 → 5 → 6. 1 sería solo el último elemento, 4 es cuántos elementos hay y 3 es el mayor.

**colecciones-m1-v3** — ¿Qué imprime este código?

```swift
let cantidades = [2, 3, 5]
var total = 0
for c in cantidades {
    total += c * 10
}
print(total)
```

- ✅ 100
- ❌ 10
- ❌ 50
- ❌ 3

*Pista:* Primero se multiplica cada elemento por 10 y luego se suma.

*Explicación:* total suma 20, luego 30 y luego 50: 100. 10 sería sumar sin multiplicar, 50 solo el último y 3 es la cantidad de elementos.

### Intermedio · agregar y modificar valores en un diccionario (`colecciones-m2`)

**colecciones-m2-v2** — ¿Cómo queda edades al final?

```swift
var edades = ["Ana": 20, "Luis": 22]
edades["Ana"] = 21
edades["Sofía"] = 19
```

- ✅ 3 pares, y Ana vale 21
- ❌ 2 pares, y Ana vale 21
- ❌ 3 pares, y Ana vale 20
- ❌ 4 pares, y Ana vale 21

*Pista:* Una clave que ya existe se reemplaza; una nueva se agrega.

*Explicación:* edades["Ana"] = 21 reemplaza el 20 (no crea otro par) y edades["Sofía"] = 19 agrega un par nuevo. Quedan 3 pares.

**colecciones-m2-v3** — ¿Cómo queda stock al final?

```swift
var stock = ["lápiz": 10, "goma": 4]
stock["goma"] = 0
stock["regla"] = 7
stock["lápiz"] = 12
```

- ✅ 3 pares, y lápiz vale 12
- ❌ 5 pares, y lápiz vale 12
- ❌ 3 pares, y lápiz vale 22
- ❌ 2 pares, y lápiz vale 10

*Pista:* Asignar a una clave que ya existe no suma: reemplaza.

*Explicación:* goma y lápiz ya existían, así que sus valores se reemplazan (lápiz pasa de 10 a 12, no a 22). regla es nueva y se agrega. Quedan 3 pares; poner goma en 0 no la borra.

### Intermedio · Insertar elementos en un Set (`colecciones-m3`)

**colecciones-m3-v2** — ¿Cuántos elementos tiene etiquetas al final?

```swift
var etiquetas: Set = ["swift", "ios"]
etiquetas.insert("xcode")
etiquetas.insert("swift")
```

- ✅ 3 elementos
- ❌ 4 elementos
- ❌ 2 elementos
- ❌ 1 elemento

*Pista:* Un Set no guarda valores repetidos.

*Explicación:* insert("xcode") agrega un elemento nuevo. insert("swift") no hace nada porque swift ya estaba. Quedan 3.

**colecciones-m3-v3** — ¿Qué imprime este código?

```swift
var vistos: Set<Int> = []
for n in [3, 1, 3, 2, 1] {
    vistos.insert(n)
}
print(vistos.count)
```

- ✅ 3
- ❌ 5
- ❌ 2
- ❌ 0

*Pista:* Cuenta los números distintos que aparecen.

*Explicación:* Se insertan 5 números, pero el 3 y el 1 se repiten y el Set los guarda una sola vez: quedan 1, 2 y 3.

### Difícil (jefe) · ¿En qué línea se detiene? (`colecciones-h1`)

**colecciones-h1-v2** — Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea?

```swift
let colores = ["rojo", "verde", "azul"]
print(colores[0])                 // línea 2
print(colores[colores.count - 1]) // línea 3
print(colores[colores.count])     // línea 4
print(colores[1])                 // línea 5
```

- ✅ Línea 4
- ❌ Línea 3
- ❌ Línea 5
- ❌ Línea 2

*Pista:* Si hay 3 elementos, ¿cuál es el último índice válido?

*Explicación:* colores.count es 3, así que los índices válidos son 0, 1 y 2. colores[count - 1] es colores[2] y funciona; colores[count] es colores[3], que no existe, y ahí se detiene.

**colecciones-h1-v3** — Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea?

```swift
var notas = [6, 9]
notas.remove(at: 0)    // línea 2
print(notas[1])        // línea 3
notas.append(7)        // línea 4
print(notas[1])        // línea 5
```

- ✅ Línea 3
- ❌ Línea 5
- ❌ Línea 2
- ❌ Línea 4

*Pista:* Después de remove(at: 0), ¿cuántos elementos quedan?

*Explicación:* Después de quitar el 6 solo queda [9], así que el único índice válido es 0 y notas[1] detiene el programa en la línea 3. La línea 5 funcionaría, pero ya no se llega a ella.

### Difícil (jefe) · contar frecuencias con dict[k, default: 0] += 1 (`colecciones-h2`)

**colecciones-h2-v2** — ¿Qué imprime este código?

```swift
let palabras = ["sol", "mar", "sol", "luna", "sol", "mar"]
var conteo: [String: Int] = [:]
for p in palabras {
    conteo[p, default: 0] += 1
}
print(conteo["sol", default: 0], conteo["mar", default: 0], conteo["cielo", default: 0])
```

- ✅ 3 2 0
- ❌ 3 2 1
- ❌ 1 1 0
- ❌ 3 2 nil

*Pista:* default: 0 da 0 cuando la clave no existe.

*Explicación:* sol aparece 3 veces y mar 2. cielo nunca se agregó, así que conteo["cielo", default: 0] da 0 en lugar de nil.

**colecciones-h2-v3** — ¿Qué imprime este código?

```swift
let tiradas = [6, 2, 6, 6, 3, 2]
var veces: [Int: Int] = [:]
for t in tiradas {
    veces[t, default: 0] += 1
}
print(veces[6, default: 0], veces[2, default: 0], veces.count)
```

- ✅ 3 2 3
- ❌ 3 2 6
- ❌ 1 1 3
- ❌ 3 2 4

*Pista:* veces.count cuenta las claves distintas, no las tiradas.

*Explicación:* El 6 sale 3 veces y el 2 sale 2 veces. Las claves distintas son 6, 2 y 3, así que veces.count es 3 (no 6, que es el número de tiradas).

## Opcionales (bloque 2)

### Documentación

**opcionales-01** — Un opcional es un valor que puede existir o no. Se marca con ? después del tipo: var edad: Int? puede guardar un número o nil, que significa «no hay valor». Un Int normal nunca puede ser nil: var x: Int = nil no compila. Ejemplo: var apodo: String? = nil y después apodo = "Pepe". Para saber si hay valor puedes comparar: apodo == nil es true cuando no hay valor.

**opcionales-02** — El operador ?? da un valor por defecto cuando el opcional es nil: let nombre = apodo ?? "Invitado". Si apodo tiene valor se usa ese; si es nil se usa "Invitado". El resultado ya no es opcional, es un String normal. Si imprimes un opcional sin desenvolverlo aparece como Optional("Pepe"), por eso conviene usar ?? o if let antes de mostrarlo.

**opcionales-03** — if let desenvuelve un opcional: if let nombre = mascota { print(nombre) } else { print("No hay mascota") }. Si mascota tiene valor, nombre lo recibe ya sin el ? y se ejecuta el primer bloque; si es nil, se ejecuta el else. También existe la forma corta if let mascota { ... }, que usa el mismo nombre dentro del bloque.

**opcionales-04** — guard let comprueba al inicio y sale si no hay valor: guard let nombre = entrada else { continue }. El else está obligado a salir con return, continue o break. Después del guard, nombre se usa sin ? en el resto del código. Dentro de un for, continue pasa a la siguiente vuelta y break termina el ciclo. Sirve para salir temprano en lugar de anidar muchos if.

**opcionales-05** — Algunas operaciones devuelven opcionales porque pueden fallar: Int("15") devuelve 15, pero Int("abc") e Int("7.5") devuelven nil. Leer un diccionario también: precios["jugo"] puede ser nil. El signo ! saca el valor a la fuerza: Int("15")! es 15, pero si el valor es nil, ! detiene el programa al ejecutarse. Usa ! solo si estás seguro de que hay valor; si no, usa if let, guard let o ??.

### Fácil · qué significa Int? y nil (`opcionales-e1`)

**opcionales-e1-v2** — ¿Qué imprime este código, en orden?

```swift
var telefono: String? = "555-1234"
print(telefono == nil)
telefono = nil
print(telefono == nil)
```

- ✅ false / true
- ❌ true / false
- ❌ false / false
- ❌ No compila: un String no puede ser nil

*Pista:* nil significa «no hay valor». ¿Cuándo no hay valor?

*Explicación:* Al principio telefono tiene un texto, así que telefono == nil es false. Después se le asigna nil y la comparación da true. Puede ser nil porque es String? (opcional), no String.

**opcionales-e1-v3** — ¿Cuál de estas líneas no compila?

- ✅ var a: Int = nil
- ❌ var b: Int? = nil
- ❌ var c: Int? = 5
- ❌ var d: String? = nil

*Pista:* Solo los tipos con ? pueden guardar nil.

*Explicación:* Int sin ? siempre tiene que tener un número, así que no acepta nil. Int? y String? son opcionales: pueden guardar un valor o nil.

### Fácil · valor por defecto con ?? (`opcionales-e2`)

**opcionales-e2-v2** — ¿Qué imprime este código?

```swift
let cupon: Int? = nil
let descuento = cupon ?? 0
print("Descuento: \(descuento)")
```

- ✅ Descuento: 0
- ❌ Descuento: nil
- ❌ Descuento: 
- ❌ Descuento: Optional(0)

*Pista:* ?? usa el valor de la derecha cuando el de la izquierda es nil.

*Explicación:* cupon es nil, así que cupon ?? 0 da 0. El resultado ya no es opcional, por eso no aparece Optional(0) ni nil.

**opcionales-e2-v3** — ¿Qué imprime este código?

```swift
let ciudad: String? = "Mérida"
let destino = ciudad ?? "Sin destino"
print(destino)
```

- ✅ Mérida
- ❌ Sin destino
- ❌ Optional("Mérida")
- ❌ Mérida Sin destino

*Pista:* El valor de la derecha de ?? solo se usa si el opcional es nil.

*Explicación:* ciudad tiene valor, así que ?? usa ese valor: Mérida. "Sin destino" solo se usaría si ciudad fuera nil, y destino ya no es opcional, así que no se imprime Optional(...).

### Fácil · if let básico (`opcionales-e3`)

**opcionales-e3-v2** — ¿Qué imprime este código?

```swift
let puntaje: Int? = nil
if let p = puntaje {
    print("Puntaje: \(p)")
} else {
    print("Sin puntaje")
}
```

- ✅ Sin puntaje
- ❌ Puntaje: nil
- ❌ Puntaje: 0
- ❌ Nada

*Pista:* if let solo entra al primer bloque si el opcional tiene valor.

*Explicación:* puntaje es nil, así que if let no puede sacar ningún valor y se ejecuta el else. No se convierte en 0 ni se imprime nil.

**opcionales-e3-v3** — ¿Qué imprime este código?

```swift
let correo: String? = "ana@mail.com"
if let correo {
    print("Enviar a \(correo)")
} else {
    print("Falta el correo")
}
```

- ✅ Enviar a ana@mail.com
- ❌ Falta el correo
- ❌ Enviar a Optional("ana@mail.com")
- ❌ No compila: falta el = después de if let correo

*Pista:* if let correo es la forma corta de if let correo = correo.

*Explicación:* correo tiene valor, así que entra al primer bloque, donde correo ya no es opcional: se imprime el texto sin Optional. La forma corta if let correo sí compila.

### Intermedio · guard let con salida temprana (`opcionales-m1`)

**opcionales-m1-v2** — ¿Qué imprime este código, en orden?

```swift
let edades: [Int?] = [18, nil, 30, nil]
var suma = 0
for edad in edades {
    guard let e = edad else {
        print("Falta una edad")
        continue
    }
    suma += e
}
print(suma)
```

- ✅ Falta una edad / Falta una edad / 48
- ❌ Falta una edad / 48
- ❌ 48
- ❌ Falta una edad / Falta una edad / 0

*Pista:* continue salta a la siguiente vuelta, no termina el ciclo.

*Explicación:* Hay dos nil, así que el else se ejecuta dos veces. Los valores 18 y 30 sí pasan el guard y se suman: 48.

**opcionales-m1-v3** — ¿Qué imprime este código, en orden?

```swift
let codigos: [String?] = [nil, "A1", "B2"]
for codigo in codigos {
    guard let c = codigo else {
        print("Código vacío")
        break
    }
    print("Código \(c)")
}
print("Fin")
```

- ✅ Código vacío / Fin
- ❌ Código vacío / Código A1 / Código B2 / Fin
- ❌ Fin
- ❌ Código A1 / Código B2 / Fin

*Pista:* Aquí el else usa break, no continue.

*Explicación:* El primer elemento es nil, así que imprime «Código vacío» y break termina todo el ciclo. A1 y B2 nunca se revisan; después se imprime «Fin».

### Intermedio · Convertir texto a número (`opcionales-m2`)

**opcionales-m2-v2** — ¿Qué imprime este código?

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

*Pista:* Int(texto) solo funciona si el texto es exactamente un número entero.

*Explicación:* "42" y "-3" son enteros válidos. " 8" empieza con un espacio, así que Int(" 8") da nil y ?? 0 lo cambia por 0.

**opcionales-m2-v3** — ¿Qué imprime este código?

```swift
let entrada = "doce"
let numero = Int(entrada) ?? 0
print(numero + 1)
```

- ✅ 1
- ❌ 13
- ❌ doce1
- ❌ No compila: Int no acepta texto

*Pista:* Int("doce") no sabe leer números escritos con letras.

*Explicación:* Int("doce") da nil, así que ?? 0 deja numero en 0 y se imprime 0 + 1 = 1. Int(texto) sí compila: devuelve un opcional.

### Intermedio · ¿Por qué se detiene el programa? (`opcionales-m3`)

**opcionales-m3-v2** — Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea?

```swift
let precios = ["café": 30, "té": 25]
let a = precios["café"]!   // línea 2
let b = precios["jugo"]!   // línea 3
let c = precios["té"]!     // línea 4
print(a + b + c)           // línea 5
```

- ✅ Línea 3
- ❌ Línea 2
- ❌ Línea 4
- ❌ Línea 5

*Pista:* Leer un diccionario con una clave que no existe da nil.

*Explicación:* "jugo" no está en el diccionario, así que precios["jugo"] es nil y el ! detiene el programa en la línea 3. café y té sí existen.

**opcionales-m3-v3** — Este programa compila, pero se detiene con un error al ejecutarse. ¿En qué línea?

```swift
var apodo: String? = "Pepe"
print(apodo!)        // línea 2
apodo = nil          // línea 3
print(apodo ?? "-")  // línea 4
print(apodo!)        // línea 5
```

- ✅ Línea 5
- ❌ Línea 2
- ❌ Línea 3
- ❌ Línea 4

*Pista:* ! solo falla si en ese momento el valor es nil.

*Explicación:* En la línea 2 apodo vale "Pepe", así que ! funciona. Asignar nil (línea 3) no es error, y ?? (línea 4) lo maneja. En la línea 5, ! encuentra nil y detiene el programa.

### Difícil (jefe) · predecir la salida combinando if let, guard let y ?? (`opcionales-h1`)

**opcionales-h1-v2** — ¿Qué imprime este código, en orden?

```swift
let inventario: [String: Int] = ["lápiz": 3, "goma": 0]
let pedido = ["lápiz", "regla", "goma"]
var piezas = 0
for articulo in pedido {
    guard let cantidad = inventario[articulo] else {
        print("No existe \(articulo)")
        continue
    }
    if cantidad == 0 {
        print("Agotado: \(articulo)")
    }
    piezas += cantidad
}
let extra: Int? = 2
print(piezas + (extra ?? 0))
```

- ✅ No existe regla / Agotado: goma / 5
- ❌ No existe regla / 5
- ❌ No existe regla / Agotado: goma / 3
- ❌ Agotado: goma / 5

*Pista:* goma sí existe en el diccionario, aunque valga 0.

*Explicación:* regla no es clave del diccionario: el guard imprime «No existe regla». goma existe con valor 0, así que pasa el guard e imprime «Agotado: goma». piezas = 3 + 0 = 3 y extra vale 2, así que el final es 5.

**opcionales-h1-v3** — ¿Qué imprime este código, en orden?

```swift
let textos = ["10", "x", "7"]
var suma = 0
for t in textos {
    if let n = Int(t) {
        suma += n
    } else {
        print("Ignorado: \(t)")
    }
}
let bono: Int? = nil
print(suma + (bono ?? 3))
```

- ✅ Ignorado: x / 20
- ❌ Ignorado: x / 17
- ❌ Solo «20»
- ❌ No compila: Int(t) puede ser nil

*Pista:* bono es nil, así que ?? usa el 3.

*Explicación:* "10" y "7" se convierten y suman 17; "x" no es número, así que se imprime «Ignorado: x». Como bono es nil, bono ?? 3 da 3: 17 + 3 = 20.

## Funciones y closures (bloque 2)

### Documentación

**funciones-01** — Una función agrupa código para reutilizarlo. Se declara con func, un nombre y sus parámetros entre paréntesis: func saludar(nombre: String) { print("Hola, \(nombre)") }. Declararla no la ejecuta: el código corre cada vez que la llamas, por ejemplo saludar(nombre: "Ana"). Al llamarla escribes la etiqueta del parámetro, dos puntos y el valor.

**funciones-02** — Una función puede devolver un valor. El tipo se indica con -> después de los parámetros y el valor con return: func doble(numero: Int) -> Int { return numero * 2 }. El resultado se puede guardar o usar en una operación: con let x = doble(numero: 4) + 1, x vale 9. En cuanto se ejecuta return, la función termina.

**funciones-03** — Cada parámetro puede tener una etiqueta externa, que se usa al llamar, y un nombre interno, que se usa dentro de la función: func mover(_ pasos: Int, hacia direccion: String). El guion bajo _ quita la etiqueta, así que se llama mover(3, hacia: "norte"). Dentro de la función se usan pasos y direccion. Si escribes un solo nombre, como en func saludar(nombre: String), sirve para las dos cosas.

**funciones-04** — Un parámetro puede tener un valor por defecto, escrito con = en la declaración: func pedir(_ bebida: String, tamaño: String = "mediano"). Al llamarla puedes omitir ese argumento y se usa el valor por defecto: pedir("Café") usa "mediano", y pedir("Té", tamaño: "grande") lo reemplaza. Los parámetros sin valor por defecto siempre se tienen que pasar.

**funciones-05** — Un closure es una función sin nombre que se escribe entre llaves y se pasa como argumento. map aplica el closure a cada elemento y devuelve un array nuevo del mismo tamaño: [1, 2, 3].map { $0 * 10 } da [10, 20, 30]. filter se queda solo con los elementos para los que el closure da true: [5, 12, 8].filter { $0 > 6 } da [12, 8]. $0 es el elemento actual, y el array original no cambia.

**funciones-06** — reduce combina todos los elementos en un solo valor. Recibe un valor inicial y un closure con dos datos: lo acumulado ($0) y el elemento actual ($1). [4, 7, 2].reduce(0) { $0 + $1 } da 13; con valor inicial 10 daría 23. reduce(0, +) es la forma corta de sumar. Se pueden encadenar: numeros.filter { $0 % 2 == 0 }.map { $0 * 3 }.reduce(0, +) primero filtra, luego transforma y al final suma.

### Fácil · declarar y llamar una función con un parámetro (`funciones-e1`)

**funciones-e1-v2** — ¿Qué imprime este código, en orden?

```swift
func despedir(nombre: String) {
    print("Adiós, \(nombre)")
}
despedir(nombre: "Leo")
despedir(nombre: "Mia")
```

- ✅ Adiós, Leo / Adiós, Mia
- ❌ Adiós, nombre / Adiós, nombre
- ❌ Adiós, Leo
- ❌ Nada: declarar una función no la ejecuta

*Pista:* La función se ejecuta una vez por cada llamada.

*Explicación:* Hay dos llamadas, y en cada una nombre toma el valor que se le pasa: primero Leo y luego Mia. La declaración sola no imprime nada, pero aquí sí se llama.

**funciones-e1-v3** — ¿Qué imprime este código?

```swift
func aplaudir() {
    print("👏")
}
print("Inicio")
```

- ✅ Solo «Inicio»
- ❌ 👏 / Inicio
- ❌ Inicio / 👏
- ❌ Nada

*Pista:* ¿En algún lugar se llama a aplaudir()?

*Explicación:* Declarar la función no la ejecuta. Como nunca se escribe aplaudir(), solo corre print("Inicio").

### Fácil · valor de retorno -> Int (`funciones-e2`)

**funciones-e2-v2** — ¿Qué imprime este código?

```swift
func triple(numero: Int) -> Int {
    return numero * 3
}
let resultado = triple(numero: 4) - 2
print(resultado)
```

- ✅ 10
- ❌ 12
- ❌ 14
- ❌ 2

*Pista:* Primero se calcula lo que devuelve la función y después se resta.

*Explicación:* triple(numero: 4) devuelve 12, y 12 - 2 = 10. 12 sería olvidar la resta y 14 sería sumar en lugar de restar.

**funciones-e2-v3** — ¿Qué imprime este código?

```swift
func area(base: Int, altura: Int) -> Int {
    return base * altura
}
let total = area(base: 3, altura: 4) + area(base: 2, altura: 5)
print(total)
```

- ✅ 22
- ❌ 12
- ❌ 14
- ❌ 120

*Pista:* Cada llamada devuelve su propio resultado.

*Explicación:* La primera llamada devuelve 3 × 4 = 12 y la segunda 2 × 5 = 10; la suma es 22. 14 sería sumar los cuatro números y 120 multiplicar los dos resultados.

### Fácil · etiquetas de argumento: _ y nombre externo (`funciones-e3`)

**funciones-e3-v2** — ¿Cuál es la forma correcta de llamar a esta función?

```swift
func sumar(_ a: Int, con b: Int) -> Int {
    return a + b
}
```

- ✅ sumar(2, con: 5)
- ❌ sumar(a: 2, con: 5)
- ❌ sumar(2, b: 5)
- ❌ sumar(2, 5)

*Pista:* _ quita la etiqueta; con es la etiqueta externa del segundo parámetro.

*Explicación:* El primer parámetro tiene _, así que va sin etiqueta. El segundo se llama b por dentro, pero por fuera su etiqueta es con. Por eso: sumar(2, con: 5).

**funciones-e3-v3** — ¿Cuál es la forma correcta de llamar a esta función?

```swift
func enviar(mensaje texto: String, a destinatario: String) {
    print("Para \(destinatario): \(texto)")
}
```

- ✅ enviar(mensaje: "Hola", a: "Ana")
- ❌ enviar(texto: "Hola", destinatario: "Ana")
- ❌ enviar("Hola", a: "Ana")
- ❌ enviar(mensaje: "Hola", destinatario: "Ana")

*Pista:* Al llamar se usan las etiquetas externas, las primeras de cada parámetro.

*Explicación:* mensaje y a son las etiquetas externas; texto y destinatario solo se usan dentro de la función. Como no hay _, las dos etiquetas son obligatorias.

### Fácil · parámetros con valor por defecto (`funciones-e4`)

**funciones-e4-v2** — ¿Qué imprime este código, en orden?

```swift
func saludar(_ nombre: String, saludo: String = "Hola") {
    print("\(saludo), \(nombre)")
}
saludar("Ana")
saludar("Luis", saludo: "Buenas")
```

- ✅ Hola, Ana / Buenas, Luis
- ❌ Hola, Ana / Hola, Luis
- ❌ , Ana / Buenas, Luis
- ❌ Error: falta el argumento saludo

*Pista:* Si no pasas el argumento, se usa el valor que está después del =.

*Explicación:* En la primera llamada no se pasa saludo, así que vale "Hola". En la segunda se pasa "Buenas", que reemplaza al valor por defecto.

**funciones-e4-v3** — ¿Qué imprime este código?

```swift
func precio(_ base: Int, propina: Int = 10) -> Int {
    return base + propina
}
print(precio(100), precio(100, propina: 0))
```

- ✅ 110 100
- ❌ 100 100
- ❌ 110 110
- ❌ Error: falta el argumento propina

*Pista:* Pasar propina: 0 también reemplaza al valor por defecto.

*Explicación:* precio(100) usa la propina por defecto, 10: 110. En la segunda llamada propina vale 0, así que da 100.

### Intermedio · map para transformar (`funciones-m1`)

**funciones-m1-v2** — ¿Qué imprime este código?

```swift
let palabras = ["sol", "luna", "estrella"]
let largos = palabras.map { $0.count }
print(largos)
```

- ✅ [3, 4, 8]
- ❌ 15
- ❌ ["sol", "luna", "estrella"]
- ❌ 3

*Pista:* map devuelve un array nuevo con el closure aplicado a cada elemento.

*Explicación:* map aplica $0.count a cada palabra y devuelve un array con los resultados: 3, 4 y 8 letras. 15 sería sumarlos y 3 es cuántas palabras hay: map no suma ni cuenta, transforma cada elemento. El array original no cambia.

**funciones-m1-v3** — ¿Qué imprime este código?

```swift
let lados = [1, 2, 3]
let areas = lados.map { $0 * $0 }
print(areas)
```

- ✅ [1, 4, 9]
- ❌ [2, 4, 6]
- ❌ 14
- ❌ [1, 2, 3]

*Pista:* $0 * $0 multiplica cada elemento por sí mismo.

*Explicación:* map aplica $0 * $0 a cada lado: 1 × 1, 2 × 2 y 3 × 3. [2, 4, 6] sería $0 * 2, y 14 sería sumar los resultados, pero map no suma: devuelve un array.

### Intermedio · filter para quedarse con algunos elementos (`funciones-m2`)

**funciones-m2-v2** — ¿Qué imprime este código?

```swift
let palabras = ["sol", "estrella", "mar", "planeta"]
let largas = palabras.filter { $0.count > 3 }
print(largas)
```

- ✅ ["estrella", "planeta"]
- ❌ ["sol", "mar"]
- ❌ 2
- ❌ ["estrella", "mar", "planeta"]

*Pista:* filter se queda con los elementos para los que la condición es true.

*Explicación:* Solo estrella y planeta tienen más de 3 letras. sol y mar tienen exactamente 3, y 3 > 3 es false. filter devuelve un array, no la cantidad.

**funciones-m2-v3** — ¿Qué imprime este código?

```swift
let numeros = [3, 8, 11, 14, 20]
let pares = numeros.filter { $0 % 2 == 0 }
print(pares.count)
```

- ✅ 3
- ❌ 2
- ❌ [8, 14, 20]
- ❌ 5

*Pista:* Fíjate en que se imprime pares.count, no pares.

*Explicación:* filter se queda con 8, 14 y 20 (los que tienen residuo 0 al dividir entre 2), y count da 3. El array completo se imprimiría con print(pares).

### Difícil (jefe) · reduce para combinar (`funciones-h1`)

**funciones-h1-v2** — ¿Qué imprime este código?

```swift
let factores = [2, 3, 4]
let producto = factores.reduce(1) { $0 * $1 }
print(producto)
```

- ✅ 24
- ❌ 9
- ❌ 0
- ❌ 1

*Pista:* $0 es lo acumulado y empieza con el valor inicial, 1.

*Explicación:* Empieza en 1 y multiplica: 1 × 2 = 2, 2 × 3 = 6, 6 × 4 = 24. 9 sería sumar, y 0 sería empezar con 0, porque todo lo que se multiplica por 0 da 0.

**funciones-h1-v3** — ¿Qué imprime este código?

```swift
let gastos = [120, 80, 50]
let restante = gastos.reduce(500) { $0 - $1 }
print(restante)
```

- ✅ 250
- ❌ 750
- ❌ 500
- ❌ -250

*Pista:* Empieza en 500 y en cada paso resta el gasto actual.

*Explicación:* 500 - 120 = 380, 380 - 80 = 300, 300 - 50 = 250. 750 sería sumar y -250 sería empezar en 0.

### Difícil (jefe) · predecir el resultado de filter + map + reduce encadenados (`funciones-h2`)

**funciones-h2-v2** — ¿Qué imprime este código?

```swift
let precios = [50, 120, 80, 200]
let total = precios
    .filter { $0 >= 100 }
    .map { $0 / 2 }
    .reduce(0, +)
print(total)
```

- ✅ 160
- ❌ 320
- ❌ 225
- ❌ 65

*Pista:* Haz cada paso en orden: primero filter, luego map y al final reduce.

*Explicación:* filter deja [120, 200], map los divide entre 2: [60, 100], y reduce suma 160. 320 sería olvidar el map, 225 dividir todos sin filtrar y 65 quedarse con los menores de 100.

**funciones-h2-v3** — ¿Qué imprime este código?

```swift
let notas = [7, 10, 5, 9, 6]
let resultado = notas
    .filter { $0 >= 7 }
    .map { $0 + 1 }
    .reduce(0, +)
print(resultado)
```

- ✅ 29
- ❌ 26
- ❌ 42
- ❌ 21

*Pista:* >= 7 incluye al 7.

*Explicación:* filter deja [7, 10, 9], map suma 1 a cada uno: [8, 11, 10], y reduce da 29. 26 sería olvidar el map, 42 sumar 1 a todos sin filtrar y 21 dejar fuera al 7.

## Structs y clases (bloque 2)

### Documentación

**structs-clases-01** — Un struct crea un tipo propio que agrupa datos relacionados en propiedades: struct Libro { var titulo: String; var paginas: Int }. Cada propiedad lleva var o let, un nombre y un tipo, igual que una variable. Por convención, el nombre del tipo empieza con mayúscula (Libro) y el de las propiedades con minúscula (titulo).

**structs-clases-02** — Para crear una instancia de un struct usas el inicializador que Swift genera solo, con una etiqueta por propiedad: var libro = Libro(titulo: "Dune", paginas: 600). Las propiedades se leen con punto: libro.titulo es "Dune". Si la instancia es var puedes cambiarlas: libro.paginas = 650. Si la declaras con let, ninguna de sus propiedades se puede cambiar.

**structs-clases-03** — Un método es una función dentro de un tipo. En un struct, el método que cambia sus propias propiedades se marca con mutating: mutating func incrementar() { valor += 1 }. Sin mutating no compila, porque los métodos de un struct no pueden modificarlo por defecto. Un método mutating solo se puede llamar sobre una instancia declarada con var.

**structs-clases-04** — Una class también agrupa propiedades y métodos, pero Swift no le genera un init con sus propiedades. Si alguna propiedad no tiene valor inicial, tienes que escribir un init que les dé valor a todas: class Jugador { var nombre: String; init(nombre: String) { self.nombre = nombre } }. self.nombre es la propiedad y nombre es el parámetro. Los métodos de una class no usan mutating.

**structs-clases-05** — Los structs son tipos por valor y las clases son tipos por referencia. Al copiar un struct (var b = a) obtienes una copia independiente: cambiar b no cambia a. Al copiar una clase (let c2 = c1) las dos apuntan al mismo objeto: cambiar c2.saldo también cambia c1.saldo. Por eso, con let no puedes cambiar las propiedades de un struct, pero sí las propiedades var de una clase.

### Fácil · declarar un struct con propiedades (`structs-clases-e1`)

**structs-clases-e1-v2** — ¿Cuál es la forma correcta de declarar un struct Alumno con nombre y edad?

- ✅ struct Alumno { var nombre: String; var edad: Int }
- ❌ struct Alumno(nombre: String, edad: Int)
- ❌ struct Alumno { nombre: String, edad: Int }
- ❌ class Alumno = { var nombre: String; var edad: Int }

*Pista:* Las propiedades van dentro de llaves y cada una lleva var o let.

*Explicación:* Un struct se declara con llaves, y cada propiedad lleva var (o let), nombre y tipo. No lleva paréntesis como una función ni se asigna con =.

**structs-clases-e1-v3** — ¿Cuál de estas declaraciones compila?

- ✅ struct Punto { var x: Int; var y: Int }
- ❌ struct Punto { x: Int; y: Int }
- ❌ struct Punto(x: Int, y: Int)
- ❌ struct Punto { var x: Int, var y: Int }

*Pista:* Cada propiedad es como declarar una variable: var, nombre y tipo.

*Explicación:* Las propiedades se separan como líneas distintas (o con ;) y cada una necesita var o let. Sin var no compila, la forma con paréntesis no existe para structs, y la coma no puede separar dos var.

### Fácil · crear una instancia y acceder a sus propiedades (`structs-clases-e2`)

**structs-clases-e2-v2** — ¿Qué imprime este código?

```swift
struct Mascota {
    var nombre: String
    var edad: Int
}
let m = Mascota(nombre: "Toby", edad: 4)
print("\(m.nombre) tiene \(m.edad) años")
```

- ✅ Toby tiene 4 años
- ❌ nombre tiene edad años
- ❌ Mascota tiene 4 años
- ❌ Error: el struct no tiene init

*Pista:* m.nombre lee la propiedad nombre de la instancia m.

*Explicación:* Swift crea solo el init Mascota(nombre:edad:). m.nombre vale Toby y m.edad vale 4, y la interpolación pone esos valores.

**structs-clases-e2-v3** — ¿Qué imprime este código?

```swift
struct Producto {
    var nombre: String
    var precio: Int
}
var p = Producto(nombre: "Taza", precio: 80)
p.precio = 95
print(p.nombre, p.precio)
```

- ✅ Taza 95
- ❌ Taza 80
- ❌ Producto 95
- ❌ Error: no se puede cambiar una propiedad

*Pista:* p se declaró con var.

*Explicación:* Como p es var y precio es var, se puede cambiar: pasa de 80 a 95. p.nombre sigue siendo Taza; Producto es el nombre del tipo, no de la instancia.

### Intermedio · Un método que cambia el struct (`structs-clases-m1`)

**structs-clases-m1-v2** — Este struct no compila. ¿Cómo se arregla?

```swift
struct Termometro {
    var grados = 20
    func calentar() {
        grados += 5
    }
}
```

- ✅ Escribir mutating antes de func calentar()
- ❌ Cambiar var grados por let grados
- ❌ Escribir self.grados = 25 en lugar de grados += 5
- ❌ Agregar return grados al final del método

*Pista:* Un método que cambia una propiedad del struct necesita una palabra especial.

*Explicación:* En un struct, los métodos no pueden cambiar sus propiedades a menos que se marquen con mutating. Con let sería peor, y self.grados = 25 también cambia la propiedad, así que tampoco compila sin mutating.

**structs-clases-m1-v3** — ¿Qué imprime este código?

```swift
struct Marcador {
    var puntos = 0
    mutating func anotar(_ n: Int) {
        puntos += n
    }
}
var m = Marcador()
m.anotar(3)
m.anotar(2)
print(m.puntos)
```

- ✅ 5
- ❌ 0
- ❌ 2
- ❌ Error: un struct no puede cambiar

*Pista:* Cada llamada a anotar suma a puntos.

*Explicación:* anotar es mutating y m es var, así que cada llamada cambia puntos: 0 + 3 + 2 = 5. 2 sería quedarse solo con la última llamada.

### Intermedio · copiar un struct y modificar la copia (`structs-clases-m2`)

**structs-clases-m2-v2** — ¿Qué imprime este código?

```swift
struct Color {
    var nombre: String
}
let original = Color(nombre: "rojo")
var copia = original
copia.nombre = "azul"
print(original.nombre, copia.nombre)
```

- ✅ rojo azul
- ❌ azul azul
- ❌ rojo rojo
- ❌ azul rojo

*Pista:* Al copiar un struct obtienes un valor independiente.

*Explicación:* var copia = original crea una copia. Cambiar copia no toca a original, así que original sigue en rojo y copia queda en azul.

**structs-clases-m2-v3** — ¿Qué imprime este código?

```swift
struct Contador {
    var valor: Int
}
var a = Contador(valor: 10)
var b = a
a.valor += 1
b.valor += 5
print(a.valor, b.valor)
```

- ✅ 11 15
- ❌ 16 16
- ❌ 11 16
- ❌ 10 15

*Pista:* b es una copia de a en el momento de la asignación.

*Explicación:* b copia el 10. Después cada uno cambia por su lado: a queda en 11 y b en 15. Si fueran el mismo objeto (como con una clase), los dos valdrían 16.

### Intermedio · Una class que no compila (`structs-clases-m3`)

**structs-clases-m3-v2** — Esta clase no compila. ¿Por qué?

```swift
class Cuenta {
    var titular: String
    var saldo: Int
    init(titular: String) {
        self.titular = titular
    }
}
```

- ✅ El init no le da valor a saldo
- ❌ Una class no puede tener init
- ❌ Falta escribir mutating antes de init
- ❌ titular y saldo deberían ser let

*Pista:* Al terminar el init, todas las propiedades deben tener valor.

*Explicación:* El init solo asigna titular; saldo se queda sin valor y por eso no compila. Se arregla con self.saldo = 0 dentro del init o con var saldo = 0. Las clases sí tienen init y no usan mutating.

**structs-clases-m3-v3** — ¿Cuál de estas clases compila?

- ✅ class Gato { var nombre = "Michi" }
- ❌ class Gato { var nombre: String }
- ❌ class Gato { let nombre: String; init() {} }
- ❌ class Gato(nombre: String) {}

*Pista:* Si todas las propiedades ya tienen un valor inicial, la clase no necesita escribir un init.

*Explicación:* nombre tiene valor inicial, así que la clase compila sin init. Sin valor y sin init no compila, y un init vacío tampoco, porque deja nombre sin valor. Las clases no reciben parámetros entre paréntesis en su declaración.

### Difícil (jefe) · copiar una class y modificar la copia: qué valor queda (`structs-clases-h1`)

**structs-clases-h1-v2** — ¿Qué imprime este código?

```swift
class Caja {
    var objetos: Int
    init(objetos: Int) { self.objetos = objetos }
}
struct Bolsa {
    var objetos: Int
}
let caja1 = Caja(objetos: 2)
let caja2 = caja1
caja2.objetos += 3
let bolsa1 = Bolsa(objetos: 2)
var bolsa2 = bolsa1
bolsa2.objetos += 3
print(caja1.objetos, bolsa1.objetos)
```

- ✅ 5 2
- ❌ 2 2
- ❌ 5 5
- ❌ 2 5

*Pista:* Una class se comparte por referencia; un struct se copia.

*Explicación:* caja2 apunta al mismo objeto que caja1, así que sumar 3 en caja2 también cambia caja1: 5. bolsa2 es una copia independiente, así que bolsa1 sigue en 2.

**structs-clases-h1-v3** — ¿Qué imprime este código?

```swift
class Perfil {
    var seguidores = 0
}
let a = Perfil()
let b = a
let c = Perfil()
b.seguidores += 10
c.seguidores += 1
print(a.seguidores, b.seguidores, c.seguidores)
```

- ✅ 10 10 1
- ❌ 0 10 1
- ❌ 11 11 11
- ❌ 10 10 11

*Pista:* ¿Cuántos objetos Perfil distintos se crean?

*Explicación:* Se crean dos objetos: uno compartido por a y b, y otro en c. Sumar 10 en b cambia también a. c es un objeto aparte, así que solo tiene 1.

### Difícil (jefe) · let con struct vs let con class: cuál compila (`structs-clases-h2`)

**structs-clases-h2-v2** — ¿Qué pasa al compilar este código?

```swift
struct Config { var volumen = 5 }
class Ajustes { var volumen = 5 }
let config = Config()
let ajustes = Ajustes()
ajustes.volumen = 8   // línea A
config.volumen = 8    // línea B
```

- ✅ Falla la línea B; la línea A sí compila
- ❌ Fallan las dos líneas
- ❌ Compilan las dos líneas
- ❌ Falla la línea A; la línea B sí compila

*Pista:* let con un struct congela todo el valor; let con una clase solo fija a qué objeto apunta.

*Explicación:* config es un struct declarado con let, así que ninguna propiedad se puede cambiar: falla la línea B. ajustes es una clase: let no deja apuntar a otro objeto, pero sí cambiar sus propiedades var.

**structs-clases-h2-v3** — ¿Qué pasa al compilar este código?

```swift
struct Punto { var x = 0 }
class Nave { var x = 0 }
var p = Punto()
let n = Nave()
p.x = 3    // línea A
n.x = 3    // línea B
```

- ✅ Compilan las dos líneas
- ❌ Falla la línea A; la línea B sí compila
- ❌ Falla la línea B; la línea A sí compila
- ❌ Fallan las dos líneas

*Pista:* Fíjate con qué palabra se declaró cada uno.

*Explicación:* p es un struct declarado con var, así que sus propiedades se pueden cambiar. n es una clase: aunque sea let, sus propiedades var se pueden cambiar. Compilan las dos.

## Enums (bloque 2)

### Documentación

**enums-01** — Un enum define un tipo con un conjunto cerrado de casos: enum Estacion { case primavera, verano, otoño, invierno }. Los casos se escriben con case, en una línea separados por comas o uno por línea. Una variable de ese tipo solo puede valer uno de esos casos: var hoy = Estacion.verano. Así Swift evita valores inválidos, como un texto mal escrito.

**enums-02** — Cuando Swift ya sabe el tipo, puedes escribir solo .caso sin el nombre del enum: var rumbo: Direccion = .norte y después rumbo = .sur. Funciona porque rumbo ya es de tipo Direccion. Lo mismo pasa al comparar (if rumbo == .sur) y en los case de un switch. En cambio, let r = .sur no compila: Swift no sabe de qué enum es.

**enums-03** — switch es la forma natural de decidir según un enum: switch luz { case .rojo: print("Alto") case .amarillo: print("Precaución") case .verde: print("Avanza") }. El switch debe cubrir todos los casos; si falta uno y no hay default, no compila. Un case puede agrupar varios: case .sabado, .domingo. En Swift no se escribe break: al terminar un case, termina el switch.

**enums-04** — Un enum puede tener un valor bruto (rawValue) de tipo Int o String, que se indica después del nombre: enum Planeta: Int { case mercurio = 1, venus, tierra }. Con Int, los casos sin valor toman el siguiente número: venus es 2 y tierra es 3. Con String, si no escribes valor, el rawValue es el nombre del caso. Se lee con .rawValue: Planeta.tierra.rawValue es 3.

**enums-05** — Un caso puede llevar valores asociados, que cambian en cada instancia: enum Pago { case efectivo(Int); case tarjeta(cuotas: Int) }. Se crea con let p = Pago.efectivo(200). Para leer el valor se usa switch con let: case .efectivo(let monto): print(monto). Un enum también puede tener propiedades calculadas que usan switch self para devolver un valor distinto en cada caso, por ejemplo el precio de cada talla.

### Fácil · declarar un enum con casos (`enums-e1`)

**enums-e1-v2** — ¿Cuál es la forma correcta de declarar un enum con los tamaños de un café?

- ✅ enum Tamaño { case chico, mediano, grande }
- ❌ enum Tamaño { chico, mediano, grande }
- ❌ enum Tamaño = [chico, mediano, grande]
- ❌ enum Tamaño { var chico; var mediano; var grande }

*Pista:* Cada caso de un enum se declara con una palabra especial.

*Explicación:* Los casos se declaran con case, dentro de llaves. Sin case no compila, no se asigna con = ni con corchetes, y var sirve para propiedades, no para casos.

**enums-e1-v3** — ¿Cuál de estas declaraciones compila?

- ✅ enum Moneda { case peso; case dolar }
- ❌ enum Moneda { case "peso", "dolar" }
- ❌ enum Moneda: case peso, dolar
- ❌ enum Moneda() { case peso, dolar }

*Pista:* Los casos son nombres, no textos entre comillas.

*Explicación:* Se puede escribir un case por caso, separados por ; o en líneas distintas. Los casos no van entre comillas, necesitan llaves y el enum no lleva paréntesis.

### Fácil · Escribir .caso sin el nombre del enum (`enums-e2`)

**enums-e2-v2** — ¿Por qué la última línea puede escribir solo .lluvioso?

```swift
enum Clima {
    case soleado, nublado, lluvioso
}
var hoy = Clima.soleado
hoy = .lluvioso
```

- ✅ Porque hoy ya es de tipo Clima desde la línea anterior
- ❌ Porque .lluvioso es un String
- ❌ Porque el punto crea un caso nuevo
- ❌ Solo funciona con el último caso del enum

*Pista:* ¿Qué tipo infiere Swift para hoy en la línea 4?

*Explicación:* En la línea 4 Swift infiere que hoy es de tipo Clima. Por eso, al asignarle algo, sabe que .lluvioso es Clima.lluvioso. El punto no crea casos nuevos y funciona con cualquier caso.

**enums-e2-v3** — ¿Cuál de estas líneas no compila?

```swift
enum Color {
    case rojo, verde, azul
}
```

- ✅ let c = .rojo
- ❌ let c: Color = .rojo
- ❌ let c = Color.rojo
- ❌ var c = Color.verde; c = .azul

*Pista:* Para escribir solo .caso, Swift necesita saber de antemano de qué tipo es.

*Explicación:* En let c = .rojo nada dice que c sea Color, así que Swift no sabe de qué enum es .rojo. En las otras el tipo está escrito (c: Color o Color.rojo) o ya se conoce.

### Fácil · switch sobre un enum (`enums-e3`)

**enums-e3-v2** — ¿Qué imprime este código?

```swift
enum Moneda {
    case aguila, sol
}
let lanzamiento = Moneda.sol
switch lanzamiento {
case .aguila:
    print("Ganas")
case .sol:
    print("Pierdes")
}
```

- ✅ Pierdes
- ❌ Ganas
- ❌ Ganas / Pierdes
- ❌ Nada

*Pista:* Solo se ejecuta el case que coincide con el valor.

*Explicación:* lanzamiento vale .sol, así que solo se ejecuta ese case e imprime «Pierdes». El switch no sigue con los demás casos.

**enums-e3-v3** — ¿Qué imprime este código?

```swift
enum Dia {
    case lunes, martes, sabado, domingo
}
let hoy = Dia.sabado
switch hoy {
case .sabado, .domingo:
    print("Descanso")
default:
    print("Escuela")
}
```

- ✅ Descanso
- ❌ Escuela
- ❌ Descanso / Escuela
- ❌ No compila: falta el caso .domingo

*Pista:* Un case puede agrupar varios casos separados por comas.

*Explicación:* .sabado está en el primer case, así que imprime «Descanso». El default cubre lunes y martes, por eso el switch sí está completo y compila.

### Intermedio · Un switch que no compila (`enums-m1`)

**enums-m1-v2** — Este código no compila. ¿Por qué?

```swift
enum Estado {
    case pendiente, enviado, entregado
}
let e = Estado.enviado
switch e {
case .pendiente:
    print("En espera")
case .entregado:
    print("Recibido")
}
```

- ✅ El switch no cubre el caso .enviado
- ❌ Falta break al final de cada case
- ❌ e debería declararse con var
- ❌ No se puede hacer switch sobre un enum

*Pista:* Un switch tiene que contemplar todos los casos posibles.

*Explicación:* El enum tiene tres casos y el switch solo cubre dos. Sin case .enviado ni default, Swift no lo compila. En Swift no se usa break en cada case, y let está bien porque e no cambia.

**enums-m1-v3** — Este código no compila. ¿Qué cambio lo arregla?

```swift
enum Semaforo {
    case rojo, amarillo, verde
}
let luz = Semaforo.verde
switch luz {
case .rojo:
    print("Alto")
case .verde:
    print("Sigue")
}
```

- ✅ Agregar case .amarillo o un default al switch
- ❌ Agregar break después de cada print
- ❌ Cambiar let luz por var luz
- ❌ Quitar el case .rojo

*Pista:* Falta cubrir un caso del enum.

*Explicación:* El switch no contempla .amarillo. Se arregla agregando ese case o un default que cubra lo que falta. break y var no cambian nada, y quitar .rojo dejaría aún más casos sin cubrir.

### Intermedio · rawValue (`enums-m2`)

**enums-m2-v2** — ¿Qué imprime este código?

```swift
enum Nivel: Int {
    case bajo = 10, medio = 20, alto = 30
}
print(Nivel.medio.rawValue + Nivel.alto.rawValue)
```

- ✅ 50
- ❌ 5
- ❌ medioalto
- ❌ 30

*Pista:* rawValue es el número que se le asignó a cada caso.

*Explicación:* medio vale 20 y alto vale 30, así que la suma da 50. 5 sería usar las posiciones 2 + 3, pero aquí cada caso tiene su número escrito.

**enums-m2-v3** — ¿Qué imprime este código?

```swift
enum Talla: String {
    case chica = "S", mediana = "M", grande
}
print(Talla.chica.rawValue, Talla.grande.rawValue)
```

- ✅ S grande
- ❌ chica grande
- ❌ S L
- ❌ S nil

*Pista:* Con String, un caso sin valor usa su propio nombre.

*Explicación:* chica tiene el valor "S" escrito. grande no tiene valor, y en un enum de String el rawValue por defecto es el nombre del caso: "grande". Swift no inventa "L" ni lo deja en nil.

### Difícil (jefe) · valores asociados con case .x(let valor) (`enums-h1`)

**enums-h1-v2** — ¿Qué imprime este código?

```swift
enum Movimiento {
    case avanzar(Int)
    case girar(grados: Int)
}
let ruta: [Movimiento] = [.avanzar(5), .girar(grados: 90), .avanzar(3), .girar(grados: 90)]
var distancia = 0
var giros = 0
for m in ruta {
    switch m {
    case .avanzar(let pasos):
        distancia += pasos
    case .girar(let grados):
        giros += grados
    }
}
print(distancia, giros)
```

- ✅ 8 180
- ❌ 5 90
- ❌ 8 2
- ❌ 188 0

*Pista:* Cada case saca el valor asociado de ese movimiento.

*Explicación:* Los dos .avanzar suman 5 + 3 = 8 en distancia y los dos .girar suman 90 + 90 = 180 en giros. 8 2 sería contar los giros en lugar de sumar sus grados.

**enums-h1-v3** — ¿Qué imprime este código?

```swift
enum Resultado {
    case exito(puntos: Int)
    case error(String)
}
let partidas: [Resultado] = [.exito(puntos: 10), .error("sin red"), .exito(puntos: 25)]
var total = 0
var errores = 0
for p in partidas {
    switch p {
    case .exito(let puntos):
        total += puntos
    case .error:
        errores += 1
    }
}
print(total, errores)
```

- ✅ 35 1
- ❌ 10 1
- ❌ 35 0
- ❌ 25 1

*Pista:* case .error sin let también coincide, aunque no lea el texto.

*Explicación:* Los dos .exito suman 10 + 25 = 35. El .error coincide con case .error aunque no se lea su texto, así que errores vale 1.

### Difícil (jefe) · enum con propiedad calculada que usa switch (`enums-h2`)

**enums-h2-v2** — ¿Qué imprime este código?

```swift
enum Transporte {
    case bici, camion, auto
    var velocidad: Int {
        switch self {
        case .bici: return 15
        case .camion: return 40
        case .auto: return 60
        }
    }
}
let viajes: [Transporte] = [.bici, .auto, .bici]
var suma = 0
for v in viajes {
    suma += v.velocidad
}
print(suma)
```

- ✅ 90
- ❌ 115
- ❌ 75
- ❌ 30

*Pista:* La bici aparece dos veces en viajes.

*Explicación:* velocidad devuelve un número según el caso: 15 + 60 + 15 = 90. 115 sería sumar un viaje de cada transporte y 75 contar la bici una sola vez.

**enums-h2-v3** — ¿Qué imprime este código?

```swift
enum Figura {
    case cuadrado(lado: Int)
    case rectangulo(base: Int, altura: Int)
    var area: Int {
        switch self {
        case .cuadrado(let lado): return lado * lado
        case .rectangulo(let b, let h): return b * h
        }
    }
}
let figuras: [Figura] = [.cuadrado(lado: 3), .rectangulo(base: 2, altura: 5)]
print(figuras[0].area + figuras[1].area)
```

- ✅ 19
- ❌ 10
- ❌ 13
- ❌ 16

*Pista:* El área de un cuadrado es lado × lado.

*Explicación:* El cuadrado de lado 3 tiene área 9 y el rectángulo 2 × 5 tiene área 10: 9 + 10 = 19. 13 sería usar el lado sin multiplicarlo, y 16 sería calcular 3 × 2 en lugar de 3 × 3.
