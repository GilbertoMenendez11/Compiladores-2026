# Gramática del Lenguaje — Compiladores-2026

El lenguaje implementado es un subconjunto imperativo con sintaxis inspirada en Python y bloques delimitados por indentación (`INDENT` / `DEDENT`). El analizador sintáctico (`sintactico.py`) es descendente recursivo con recuperación de errores en modo pánico.

## 1. Convenciones Léxicas y de Bloques

- **Bloques (`bloque`):** Se abren tras `:` y `NEWLINE` mediante un token `INDENT`, contienen una o más sentencias y se cierran con `DEDENT`.
- **Fin de sentencia:** `NEWLINE`, o bien `DEDENT` / `EOF` al cierre de un bloque o archivo.
- **Identificadores y literales:** `ID` (`[a-zA-Z_][a-zA-Z0-9_]*`), `INT_LITERAL` (`Entero`), `FLOAT_LITERAL` (`Flotante`) y `STRING_LITERAL` (`Cadena`).
- **Operadores y palabras reservadas:** El lexer reconoce `def`, `if`, `elif`, `else`, `while`, `for`, `in`, `return`, `True`, `False`, `None`, operadores lógicos (`and`, `or`, `not`, `is`, `in`), relacionales, de asignación y aritméticos (`+`, `-`, `*`, `/`, `%`, `//`, `**`).

## 2. Reglas Sintácticas (EBNF)

```ebnf
programa          ::= { NEWLINE | sentencia } EOF

sentencia         ::= declaracion_funcion
                    | sentencia_if
                    | sentencia_while
                    | sentencia_for
                    | sentencia_return
                    | sentencia_expresion

declaracion_funcion
                  ::= "def" ID "(" [ parametros ] ")" ":" bloque

parametros        ::= ID { "," ID }

sentencia_if      ::= "if" expresion ":" bloque
                      { "elif" expresion ":" bloque }
                      [ "else" ":" bloque ]

sentencia_while   ::= "while" expresion ":" bloque

sentencia_for     ::= "for" ID "in" "range" "(" argumentos ")" ":" bloque

sentencia_return  ::= "return" [ expresion ] ( NEWLINE | DEDENT | EOF )

sentencia_expresion
                  ::= expresion ( NEWLINE | DEDENT | EOF )

bloque            ::= NEWLINE { NEWLINE } INDENT { NEWLINE | sentencia } DEDENT

expresion         ::= asignacion

asignacion        ::= igualdad [ "=" asignacion ]

igualdad          ::= relacional { ( "==" | "!=" ) relacional }

relacional        ::= aditiva { ( "<" | "<=" | ">" | ">=" ) aditiva }

aditiva           ::= multiplicativa { ( "+" | "-" ) multiplicativa }

multiplicativa    ::= unaria { ( "*" | "/" | "%" ) unaria }

unaria            ::= ( "not" | "-" ) unaria
                    | primaria

primaria          ::= INT_LITERAL
                    | FLOAT_LITERAL
                    | STRING_LITERAL
                    | ID [ "(" [ argumentos ] ")" ]
                    | "(" expresion ")"

argumentos        ::= expresion { "," expresion }