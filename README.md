# Compiladores-2026

Compilador de un subconjunto imperativo de Python a MIPS32. Está escrito en
Python y organiza el proceso en cuatro fases: análisis léxico, análisis
sintáctico, análisis semántico y generación de código intermedio y ensamblador.
El archivo `.asm` resultante se puede ejecutar en **MARS 4.5**.

## Integrantes

- Jennifer Tatiana Guerra Figueroa — `GF22-I04-002`
- Gilberto José Menéndez Pérez — `MP22-I04-001`
- Daniel Alexander Reyes Pérez — `RP22-I04-002`

## Manual de usuario

### Requisitos

- Python 3.8 o superior; no se requieren paquetes externos.
- Java (JRE/JDK) y Mars4_5.jar ubicado en la carpeta raíz del proyecto (descarga oficial: https://github.com/dpetersanderson/MARS/releases ).

### Compilar un programa

Desde la carpeta raíz del proyecto:

```bash
python main.py tests/caso_valido.txt
```

El compilador ejecuta las fases en orden y genera `tests/caso_valido.asm` junto
al archivo fuente cuando la compilación termina correctamente. Los errores se
informan en la consola y detienen las fases posteriores.

Opciones disponibles (se pueden combinar):

| Opción | Información adicional |
|---|---|
| `--tokens` | Imprime todos los tokens; sin esta opción solo muestra su cantidad. |
| `--ast` | Imprime el AST y, tras el análisis semántico, el AST decorado con tipos. |
| `--cuadruplos` | Imprime la tabla de cuádruplos, además del código intermedio. |
| `--asm` | Imprime en consola el ensamblador MIPS generado. |

El archivo `.asm` se genera en una compilación exitosa tanto si se especifica
`--asm` como si no.

### Ejecutar en MARS 4.5

Desde consola:

```bash
java -jar Mars4_5.jar nc tests/caso_valido.asm
```

En la interfaz gráfica, ejecutar `java -jar Mars4_5.jar`, abrir el archivo `.asm`
con **File > Open**, presiona **Assemble (F3)** y luego **Run (F5)**. La salida
del programa aparece en **Run I/O**.

## Estructura del proyecto

```text
main.py          Entrada de línea de comandos y orquestación de las fases
lexer.py         Fase 1: tokens, líneas y bloques por indentación
sintactico.py    Fase 2: parser descendente recursivo y construcción del AST
semantico.py     Fase 3: tabla de símbolos, ámbitos y comprobación de tipos
intermedio.py    Fase 4A: código de tres direcciones y cuádruplos
mips.py          Fase 4B: generación de ensamblador MIPS32 para MARS
GRAMATICA.md     Documento de gramática y precedencia
Mars4_5.jar      Simulador MARS 4.5 incluido
tests/
  caso_valido.txt
  caso_valido.asm
  caso_recursion.txt
  caso_recursion.asm
  caso_error_division.txt
  caso_error_div0.asm
  caso_error_recursion.txt
  caso_error_sin_return.txt
  caso_error_lexico.txt
  caso_error.txt
  caso_semantico_error.txt
  caso_semantico_valido.txt
  caso_semantico_valido.asm
  caso_funcion_anidada.txt
  caso_mips_completo.txt
  caso_mips_completo.asm
  capturas/
    caso_valido_mars.png
    caso_recursion_mars.png
    caso_error_division_mars.png
```

## Resumen de las fases

```
código fuente ──[lexer]──> tokens ──[parser]──> AST ──[semántico]──> AST tipado + símbolos
       ──[intermedio]──> cuádruplos ──[MIPS]──> archivo .asm ──> MARS
```

| Fase | Entrada | Salida | Responsabilidad |
|---|---|---|---|
| 1. Léxico | Texto fuente | Tokens | Reconoce lexemas, registra posiciones y genera `NEWLINE`, `INDENT` y `DEDENT`. |
| 2. Sintáctico | Tokens | AST | Comprueba la estructura y recupera errores para continuar analizando. |
| 3. Semántico | AST | AST con tipos y tabla de símbolos | Comprueba nombres, ámbitos, tipos, llamadas y retornos. |
| 4A. Intermedio | AST analizado | Cuádruplos | Emite código de tres direcciones y conversiones numéricas implícitas. |
| 4B. MIPS32 | Cuádruplos | Archivo `.asm` | Traduce operaciones, funciones y cadenas para MARS; incorpora comprobaciones de ejecución. |

Las fases posteriores no se ejecutan si una fase de análisis encuentra errores.

## Lenguaje implementado

El lenguaje usa sintaxis inspirada en Python, pero no implementa Python completo.
Los bloques se delimitan con dos puntos, salto de línea e indentación:

```python
def calcular(n):
    if n > 0:
        return n * 2
    else:
        return 0
```

El parser admite:

- Definiciones de función con parámetros, llamadas y `return`.
- `if`/`elif`/`else` y `while`.
- `for` sobre `range(...)` con uno, dos o tres argumentos.
- Asignaciones con `=`; las variables se crean al asignarles por primera vez.
- Literales enteros, flotantes y cadenas.
- Operadores unarios `-` y `not`; aritmética `+`, `-`, `*`, `/`, `%`;
  comparaciones `<`, `<=`, `>`, `>=`, `==`, `!=`.
- Las funciones predefinidas `imprimir(...)` y `print(...)`, que aceptan
  cualquier cantidad de argumentos y escriben una línea en la salida de MARS.

El lexer reconoce más elementos que los aceptados por el parser. En particular,
`True`, `False`, `None`, `and`, `or`, `is`, `**`, `//`, asignaciones
compuestas (`+=`, entre otras) y corchetes tienen tokens, pero no están
implementados como expresiones o sentencias. `in` sí se utiliza en el
encabezado de `for ... in range(...)`, pero no como operador de expresión.

## Fase 1: Análisis léxico

`lexer.py` combina los patrones de `TOKEN_SPECIFICATION` en una expresión
regular. `tokenize()` produce tokens con línea y columna y mantiene una pila
de indentación para emitir `INDENT` y `DEDENT`. Los comentarios `# ...` y los
espacios se ignoran.

| Categoría | Tokens principales |
|---|---|
| Palabras reservadas | `PR_DEF`, `PR_IF`, `PR_ELIF`, `PR_ELSE`, `PR_WHILE`, `PR_FOR`, `PR_RETURN` |
| Identificadores | `ID` |
| Literales | `INT_LITERAL`, `FLOAT_LITERAL`, `STRING_LITERAL` |
| Operadores | `OP_ARITH`, `OP_REL`, `OP_ASSIGN`, `OP_LOGIC` |
| Estructura | `NEWLINE`, `INDENT`, `DEDENT`; delimitadores `DELIM` |

Reporta caracteres no reconocidos, cadenas sin cerrar y errores de indentación
con su posición. El escaneo continúa para poder informar más de un error
léxico en una misma ejecución.

## Fase 2: Análisis sintáctico

`sintactico.py` implementa un parser descendente recursivo. Cada función de
análisis construye nodos `ASTNode`; el árbol se puede imprimir mediante
`pretty()`. Los operadores se analizan con precedencia: asignación,
igualdad, comparación, suma/resta, multiplicación/división/módulo y operadores
unarios.

Si encuentra un error, informa la posición y sincroniza el análisis hasta el
siguiente salto de línea, dedent o inicio reconocido de sentencia. Así puede
reportar varios errores sintácticos en una sola compilación.

## Fase 3: Análisis semántico

`semantico.py` recorre el AST y añade el atributo `.type` a los nodos
analizados. Las variables reciben su tipo a partir de su primera asignación;
los tipos disponibles son `int`, `float`, `string`, `void` y el tipo interno
`any`, utilizado cuando aún se debe inferir el tipo.

La tabla de símbolos mantiene el ámbito global y un ámbito para cada función.
Los bloques de control no crean un ámbito independiente. Las funciones se
registran antes de analizar sus cuerpos, lo que permite llamadas recursivas.
`imprimir` y `print` son funciones predefinidas variádicas de tipo `void`.

Reglas de tipos principales:

| Expresión u operación | Regla |
|---|---|
| `int` con `int` mediante `+`, `-`, `*` | Resultado `int`. |
| Operación numérica entre `int` y `float` | Promoción a `float`. |
| `/` entre valores numéricos | Resultado `float`. |
| `string + string` | Concatenación; resultado `string`. |
| Comparaciones numéricas | Resultado `int` (verdadero: 1; falso: 0). |
| Comparación de cadenas | Solo `==` y `!=`. |
| Asignar `int` a variable `float` | Permitido mediante promoción. |
| Asignar `float` a variable `int` | Error por incompatibilidad de tipos. |
| `range(inicio, fin, paso)` | Cada argumento debe ser `int`. |

También se detectan nombres no declarados, redeclaraciones de funciones o
parámetros, llamadas inválidas, condiciones no numéricas, uso incorrecto de
`return` y tipos de retorno incompatibles.

## Fase 4A: Código intermedio

`intermedio.py` genera cuádruplos `(op, arg1, arg2, resultado)` y su
representación legible de tres direcciones. Asigna temporales y etiquetas,
convierte `int` a `float` con `itof` cuando es necesario, y renombra variables
que ocultan otros nombres para mantener ubicaciones distintas en el código
generado. También concreta los tipos de parámetros y retornos de funciones a
partir de los tipos inferidos y las llamadas encontradas.

| Cuádruplo | Forma legible | Uso |
|---|---|---|
| `(=, a, -, x)` | `x = a` | Asignación o copia. |
| `(op, a, b, t)` | `t = a op b` | Aritmética, concatenación o comparación. |
| `(neg, a, -, t)` / `(not, a, -, t)` | `t = -a` / `t = not a` | Operadores unarios. |
| `(itof, a, -, t)` | `t = (float) a` | Conversión de entero a flotante. |
| `(label, -, -, L)` / `(goto, -, -, L)` | `L:` / `goto L` | Control de flujo. |
| `(if_false, a, -, L)` | `if_false a goto L` | Salto cuando la condición vale cero. |
| `(param, a, -, -)` / `(call, f, n, t)` | `param a` / `t = call f, n` | Argumentos e invocaciones. |
| `(return, a, -, -)` | `return a` | Retorno de función, con valor opcional. |
| `(func, f, params, -)` / `(end_func, -, -, -)` | `func f(...):` / `end_func` | Delimitan el código de una función. |
| `(halt, -, -, -)` | `halt` | Fin del programa. |

## Fase 4B: Código objeto MIPS32

`mips.py` traduce los cuádruplos a MIPS32 compatible con MARS y guarda el
resultado junto al fuente, con extensión `.asm`.

### Memoria y llamadas

- Las variables globales se reservan en `.data` con etiquetas `g_<nombre>`.
- Parámetros, variables locales y temporales se guardan en el registro de
  activación respecto a `$fp`. Cada ubicación ocupa 8 bytes para permitir
  valores `double`.
- Los parámetros se apilan en orden de evaluación; el llamador libera el
  espacio de argumentos después de la llamada.
- El prólogo guarda `$ra` y `$fp`; el epílogo restaura el marco y retorna.
- Los enteros y las direcciones de cadenas se retornan en `$v0`; los flotantes
  (`double`) en `$f0`.

Para una función con `n` parámetros, el parámetro `k` (empezando en cero) se
lee en `16 + 8*(n-1-k)($fp)`. Los locales y temporales se ubican en
`-8`, `-16`, etc. respecto a `$fp`.

### Operaciones y comprobaciones de ejecución

El backend soporta operaciones enteras y de punto flotante, comparaciones,
saltos, concatenación de cadenas (`__concat`) e igualdad de cadenas
(`__strequal`). `imprimir` y `print` escriben argumentos separados por espacios
y terminan con un salto de línea.

| Situación detectada en ejecución | Mensaje |
|---|---|
| División o módulo entre cero | `[ERROR DE EJECUCION] Division entre cero` |
| Más de 1000 llamadas anidadas | `[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas` |
| Función con retorno no `void` que termina sin retornar | `[ERROR DE EJECUCION] La funcion 'nombre' termino sin retornar un valor` |

## Casos de prueba

| Archivo | Qué comprueba |
|---|---|
| `tests/caso_valido.txt` | Funciones, cálculo con flotantes y ramas `if`/`elif`/`else`; cuenta con ensamblador y captura de MARS. |
| `tests/caso_recursion.txt` | Factorial, Fibonacci y ciclos `for`; cuenta con ensamblador y captura. |
| `tests/caso_mips_completo.txt` | Funciones, recursión, `if`/`elif`/`else`, `while`, `for`, aritmética, flotantes y cadenas. |
| `tests/caso_error_division.txt` | División entre cero en tiempo de ejecución. |
| `tests/caso_error_recursion.txt` | Desbordamiento del límite de llamadas anidadas. |
| `tests/caso_error_sin_return.txt` | Función que puede terminar sin ejecutar `return`. |
| `tests/caso_error_lexico.txt` | Caracteres no reconocidos y cadena sin cerrar. |
| `tests/caso_error.txt` | Recuperación ante varios errores sintácticos. |
| `tests/caso_semantico_error.txt` | Errores de nombres, tipos, argumentos, parámetros y retornos. |
| `tests/caso_semantico_valido.txt` | Inferencia de tipos, llamadas y variables globales desde funciones. |
| `tests/caso_funcion_anidada.txt` | Caso de prueba de una función definida dentro de otra. |

Las capturas disponibles están en `tests/capturas/` para los casos válido,
recursivo y de división entre cero.

## Documentación relacionada

`GRAMATICA.md` contiene la descripción EBNF y la precedencia de operadores.
Para conocer exactamente qué acepta la implementación actual, consultar también
la sección [Lenguaje implementado](#lenguaje-implementado): algunos elementos
que aparecen en el lexer o en la gramática todavía no están soportados por el
parser y las fases siguientes.
