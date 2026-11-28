# Compiladores-2026 — Compilador de Subconjunto de Python a MIPS32

Compilador completo de cuatro fases escrito en Python puro (sin librerías externas de análisis como PLY, ANTLR o Flex) para un subconjunto de Python basado en indentación, con generación de código intermedio (cuádruplos) y ensamblador MIPS32 ejecutable en **MARS 4.5**.

---

## 1. Resumen de las Fases y Arquitectura

| Fase | Módulo | Responsabilidad principal |
| :--- | :--- | :--- |
| **Fase 1: Análisis Léxico** | `lexer.py` | Escanea el código fuente mediante expresiones regulares y una pila de indentación (`NEWLINE`, `INDENT`, `DEDENT`). Detecta cadenas sin cerrar, errores de indentación y caracteres no reconocidos con línea y columna sin detener el análisis. |
| **Fase 2: Análisis Sintáctico** | `sintactico.py` | Analizador descendente recursivo acorde a `GRAMATICA.md`. Construye el AST (`def`, `if`/`elif`/`else`, `while`, `for ... in range(...)`, `return`, expresiones y llamadas) e implementa recuperación de errores en modo pánico. |
| **Fase 3: Análisis Semántico** | `semantico.py` | Administra la Tabla de Símbolos con ámbitos anidados (`global` y `funcion:<nombre>`), infiere y valida tipos (`int`, `float`, `string`, `void`, `any`), aplica las verificaciones semánticas obligatorias y decora el AST con el atributo `.type`. |
| **Fase 4A: Código Intermedio** | `intermedio.py` | Concreta los tipos de parámetros y retornos mediante inferencia de punto fijo y traduce el AST decorado a Código de Tres Direcciones (cuádruplos), insertando conversiones implícitas `int -> float` (`itof`). |
| **Fase 4B: Código Objeto MIPS32** | `mips.py` | Traduce los cuádruplos a ensamblador MIPS32 (`.asm`) para MARS 4.5. Soporta enteros (`int`), punto flotante (`double`), cadenas (`__concat`, `__strequal`), `imprimir`/`print`, recursión y control de errores en tiempo de ejecución. |
| **Orquestador CLI** | `main.py` | Punto de entrada único que ejecuta todas las fases en secuencia y expone las banderas `--tokens`, `--ast`, `--cuadruplos` y `--asm`. |

---

## 2. Manual de Uso

### Requisitos
- **Python 3.8 o superior** (solo biblioteca estándar).
- **Java (JRE/JDK)** y **`Mars4_5.jar`** ubicado en la carpeta raíz del proyecto (descarga oficial: https://github.com/dpetersanderson/MARS/releases).

### Compilación
Desde la carpeta raíz del repositorio:

```bash
# Compilación estándar (genera el archivo .asm junto al archivo fuente)
python main.py tests/caso_valido.txt

# Mostrar la lista completa de tokens (Fase 1)
python main.py tests/caso_valido.txt --tokens

# Mostrar el AST (Fase 2) y el AST decorado con tipos (Fase 3)
python main.py tests/caso_valido.txt --ast

# Mostrar la tabla de cuádruplos (Fase 4A)
python main.py tests/caso_valido.txt --cuadruplos

# Imprimir en consola el código MIPS32 generado (Fase 4B)
python main.py tests/caso_valido.txt --asm

# Combinar todas las opciones en una sola corrida
python main.py tests/caso_valido.txt --tokens --ast --cuadruplos --asm
```

### Ejecución en MARS 4.5

**Desde consola:**
```bash
java -jar Mars4_5.jar nc tests/caso_valido.asm
```

**Desde la interfaz gráfica (GUI):**
1. Ejecutar `java -jar Mars4_5.jar`.
2. Abrir el archivo `.asm` en `File -> Open...`.
3. Presionar **Assemble** (`F3`) y luego **Run** (`F5`).
4. Revisar la salida del programa en el panel **Run I/O**.

---

## 3. Instrucciones del Código Intermedio (Cuádruplos)

Cada instrucción del código intermedio se almacena como un cuádruplo `(op, arg1, arg2, result)`:

| Operación (`op`) | Formato impreso | Descripción |
| :--- | :--- | :--- |
| `=` | `r = a1` | Asignación o copia de valor hacia una variable o temporal. |
| `+`, `-`, `*`, `/`, `%` | `r = a1 op a2` | Operación aritmética o concatenación de cadenas (`+`). |
| `<`, `<=`, `>`, `>=`, `==`, `!=` | `r = a1 op a2` | Comparación relacional o de igualdad (produce `1` o `0`). |
| `neg`, `not` | `r = -a1` / `r = not a1` | Negación aritmética o lógica unaria. |
| `itof` | `r = (float) a1` | Conversión implícita de entero (`int`) a punto flotante (`double`). |
| `label` | `L1:` | Etiqueta de destino para saltos de control. |
| `goto` | `goto L1` | Salto incondicional a una etiqueta. |
| `if_false` | `if_false a1 goto L1` | Salto condicional si `a1` equivale a `0` (`0.0` para `float`). |
| `param` | `param a1` | Apila un argumento en la pila antes de invocar una función. |
| `call` | `r = call f, n` / `call f, n` | Invoca la función `f` con `n` argumentos (guardando o descartando el retorno). |
| `return` | `return a1` / `return` | Carga el valor de retorno (`$v0` o `$f0`) y salta al epílogo de la función. |
| `func` / `end_func` | `func f(p1, p2):` / `end_func` | Delimitan el prólogo y epílogo de una función. |
| `halt` | `halt` | Detiene la ejecución del programa (`syscall 10`). |

### Ejemplo comentado (`calcular_promedio` en `tests/caso_valido.txt`)

Código fuente:
```python
def calcular_promedio(n1, n2, n3):
    suma = sumar_tres(n1, n2, n3)
    promedio = suma / 3
    return promedio
```

Código de tres direcciones generado:
```text
func calcular_promedio(n1, n2, n3):   # Prólogo: reserva espacio en pila para locales y temporales
    param n1                          # Apila el 1er parámetro (double de 8 bytes)
    param n2                          # Apila el 2do parámetro (double de 8 bytes)
    param n3                          # Apila el 3er parámetro (double de 8 bytes)
    t3 = call sumar_tres, 3           # Llama a sumar_tres y guarda el retorno ($f0) en t3
    suma = t3                         # Inicializa la variable local 'suma'
    t4 = (float) 3                    # Conversión implícita int -> float (itof) para '/'
    t5 = suma / t4                    # División flotante (div.d con validación de divisor != 0.0)
    promedio = t5                     # Almacena el resultado en la variable local 'promedio'
    return promedio                   # Carga 'promedio' en $f0 y salta a f_calcular_promedio_ret
end_func                              # Epílogo: decrementa __depth, restaura $fp/$ra y retorna
```

---

## 4. Diagrama del Registro de Activación (MIPS32)

Todas las variables, parámetros y temporales ocupan **8 bytes** para garantizar alineación de 8 bytes requerida por los `double` en MIPS32. Las variables globales residen en `.data` con el prefijo `g_<nombre>`, mientras que parámetros, locales y temporales se direccionan respecto a `$fp`.

```text
Direcciones altas
+--------------------------------------------------+
|  Parámetro 1 (p_0)             16 + 8*(n-1)($fp) |  <- Apilado por el llamador
|  ...                                             |
|  Parámetro n (p_{n-1})                  16($fp)  |  <- Último argumento apilado
+==================================================+  <- $sp antes del prólogo
|  [4 bytes de relleno de alineación]     12($fp)  |
|  Dirección de retorno ($ra guardado)     8($fp)  |  <- Prólogo fijo (16 bytes)
|  [4 bytes de relleno de alineación]      4($fp)  |
|  Marco anterior ($fp guardado)           0($fp)  |  <- $fp actual apunta aquí
+==================================================+
|  Local / Temporal 1                     -8($fp)  |  <- Reservados por frame_size
|  Local / Temporal 2                    -16($fp)  |
|  ...                                             |
|  Local / Temporal m                   -8*m($fp)  |  <- $sp actual apunta aquí
+--------------------------------------------------+
Direcciones bajas (la pila crece hacia abajo)
```

### Convenciones y protecciones en tiempo de ejecución (`runtime`)
- **Registros de retorno:** valores `int` y direcciones de `string` se devuelven en `$v0`; valores `float` (`double`) se devuelven en `$f0`.
- **División entre cero (`__err_div`):** verifica divisor igual a `0` o `0.0` antes de `/`, `%` y `div.d`.
- **Desbordamiento de pila (`__err_stack`):** controla la profundidad de llamadas mediante `__depth` con un límite de `1000` llamadas anidadas.
- **Función sin `return` (`__noret_<func>`):** si una función no `void` alcanza `end_func` sin ejecutar `return`, imprime el error y termina con `syscall 10`.
- **Manejo de cadenas:** rutinas `__concat` (reserva dinámica con `sbrk`, `syscall 9`) y `__strequal` (comparación carácter por carácter).

---

## 5. Pruebas Incluidas (`/tests`)

| Archivo | Propósito | Salida / comportamiento esperado |
| :--- | :--- | :--- |
| `tests/caso_valido.txt` + `tests/caso_valido.asm` | Promedio de 3 notas con funciones y `if`/`elif`/`else`. | Imprime `Notas: 8.5 9.0 8.0`, `Promedio: 8.5` y `Estado: Aprobado` en MARS. |
| `tests/caso_recursion.txt` | Funciones recursivas (`factorial`, `fibonacci`) y ciclos `for`. | Imprime factoriales del 1 al 6 y Fibonacci del 0 al 7 en MARS. |
| `tests/caso_error_division.txt` | Error en tiempo de ejecución: división entre cero. | `[ERROR DE EJECUCION] Division entre cero`. |
| `tests/caso_error_recursion.txt` | Error en tiempo de ejecución: recursión infinita. | `[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas`. |
| `tests/caso_error_sin_return.txt` | Error en tiempo de ejecución: función que termina sin `return`. | `[ERROR DE EJECUCION] La funcion 'buscar' termino sin retornar un valor`. |
| `tests/caso_mips_completo.txt` | Caso integral de defensa (funciones, `if`/`elif`/`else`, `while`, `for`, recursión, `float`, `string`, `-`, `not`). | Ejecuta todas las construcciones y muestra 9 líneas de salida en MARS. |
| `tests/caso_error_lexico.txt` | Caracteres inválidos (`&`, `@`) y cadena sin cerrar. | Reporta los errores léxicos con línea y columna y continúa el escaneo. |
| `tests/caso_error.txt` | Múltiples errores sintácticos en una sola corrida. | Modo pánico reporta todos los errores sintácticos sin detenerse en el primero. |
| `tests/caso_semantico_error.txt` | Las 6 verificaciones semánticas obligatorias en una sola ejecución. | Reporta todos los errores semánticos con su posición. |
| `tests/caso_semantico_valido.txt` y `tests/caso_funcion_anidada.txt` | Pruebas de regresión de fases anteriores. | Compilan y ejecutan limpiamente en MARS (`7.5` y terminación sin errores). |

### Capturas de MARS 4.5
Las capturas de los tres casos principales ejecutándose en MARS 4.5 se guardan en `tests/capturas/`:
- `tests/capturas/caso_valido_mars.png`
- `tests/capturas/caso_recursion_mars.png`
- `tests/capturas/caso_error_division_mars.png`

---

## 6. Reglas del Lenguaje y Documentación Adicional

- La especificación EBNF completa y la tabla de precedencia de operadores se encuentran en [`GRAMATICA.md`](GRAMATICA.md).
- Bloques estructurados por indentación (`def`, `if`/`elif`/`else`, `while`, `for ... in range(...)`, `return`).
- Funciones predefinidas variádicas `imprimir(...)` y `print(...)`.