from __future__ import annotations

import argparse
import os

from intermedio import IntermediateCodeGenerator, format_code, format_quads
from lexer import Lexer
from mips import MipsGenerator
from semantico import SemanticAnalyzer, format_table
from sintactico import Parser


def build_cli() -> argparse.ArgumentParser:
    cli = argparse.ArgumentParser(
        description="Compilador de subconjunto de Python a MIPS32 (MARS 4.5)."
    )
    cli.add_argument("archivo", help="Ruta del archivo fuente a compilar.")
    cli.add_argument(
        "--tokens",
        action="store_true",
        help="Muestra la lista completa de tokens detectados en la Fase 1.",
    )
    cli.add_argument(
        "--ast",
        action="store_true",
        help="Muestra el AST en la Fase 2 y el AST decorado con tipos en la Fase 3.",
    )
    cli.add_argument(
        "--cuadruplos",
        action="store_true",
        help="Muestra la tabla de cuádruplos de la Fase 4A.",
    )
    cli.add_argument(
        "--asm",
        action="store_true",
        help="Muestra en consola el código ensamblador MIPS32 generado en la Fase 4B.",
    )
    return cli


def main():
    args = build_cli().parse_args()
    ruta_archivo = args.archivo

    try:
        with open(ruta_archivo, "r", encoding="utf-8") as archivo:
            codigo = archivo.read()
    except OSError as error:
        print(f"Error al leer el archivo: {error}")
        return

    print("-----FASE 1: ANÁLISIS LÉXICO-----")

    lexer = Lexer(codigo)
    tokens, errores = lexer.tokenize()

    if args.tokens:
        for token in tokens:
            print(
                f"[TOKEN] Tipo: {token.type:15} | "
                f"Lexema: '{token.value}' | "
                f"Posición: [Línea {token.line}, Col {token.column}]"
            )
    else:
        print(f"Tokens reconocidos: {len(tokens)}")

    for error in errores:
        print(
            f"[ERROR LÉXICO] {error.message} '{error.char}' "
            f"en Posición: [Línea {error.line}, Col {error.column}]"
        )

    if errores:
        print(f"Errores léxicos: {len(errores)}")
        print("Resultado: COMPILACIÓN CON ERRORES LÉXICOS")
        return

    print("Análisis léxico completado sin errores.")

    print("\n-----FASE 2: ANÁLISIS SINTÁCTICO-----")

    parser = Parser(tokens)
    ast, errores_sintacticos = parser.parse()

    if errores_sintacticos:
        for error in errores_sintacticos:
            print(
                f"[ERROR SINTÁCTICO] {error.message} "
                f"en Posición: [Línea {error.line}, Col {error.column}]"
            )
        print(f"Errores sintácticos: {len(errores_sintacticos)}")
        print("Resultado: COMPILACIÓN CON ERRORES SINTÁCTICOS")
        return

    print("Análisis sintáctico completado sin errores.")
    if args.ast:
        print(ast.pretty())
    print("Errores sintácticos: 0")

    print("\n-----FASE 3: ANÁLISIS SEMÁNTICO-----")
    semantic = SemanticAnalyzer()
    tabla, errores_semanticos = semantic.analyze(ast)

    print("\n-----TABLA DE SÍMBOLOS-----")
    print(format_table(tabla))

    if args.ast:
        print("\n-----AST DECORADO-----")
        print(ast.pretty(show_types=True))

    if errores_semanticos:
        for error in errores_semanticos:
            print(
                f"[ERROR SEMÁNTICO] {error.message} "
                f"en Posición: [Línea {error.line}, Col {error.column}]"
            )
        print(f"Errores semánticos: {len(errores_semanticos)}")
        print("Resultado: COMPILACIÓN CON ERRORES SEMÁNTICOS")
        return

    print("Análisis semántico completado sin errores.")
    print("Errores semánticos: 0")

    print("\n-----FASE 4A: CÓDIGO INTERMEDIO-----")
    ir_gen = IntermediateCodeGenerator()
    cuadruplos = ir_gen.generate(ast)
    print(format_code(cuadruplos))

    if args.cuadruplos:
        print("\n-----TABLA DE CUÁDRUPLOS-----")
        print(format_quads(cuadruplos))

    print("\n-----FASE 4B: GENERACIÓN DE CÓDIGO MIPS-----")
    try:
        mips_gen = MipsGenerator(cuadruplos, ir_gen.types, ir_gen.return_types)
        codigo_mips = mips_gen.generate()
    except NotImplementedError as error:
        print(f"[PENDIENTE EN MIPS] {error}")
        return

    ruta_salida = os.path.splitext(ruta_archivo)[0] + ".asm"
    try:
        with open(ruta_salida, "w", encoding="utf-8") as salida:
            salida.write(codigo_mips)
    except OSError as error:
        print(f"Error al escribir el archivo MIPS: {error}")
        return

    if args.asm:
        print("\n-----CÓDIGO ENSAMBLADOR MIPS32-----")
        print(codigo_mips)

    print(f"Archivo MIPS generado en: {ruta_salida}")
    print("Resultado: COMPILACIÓN EXITOSA")


if __name__ == "__main__":
    main()