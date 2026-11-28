.data
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
__noret_sumar_tres: .asciiz "[ERROR DE EJECUCION] La funcion 'sumar_tres' termino sin retornar un valor"
__noret_calcular_promedio: .asciiz "[ERROR DE EJECUCION] La funcion 'calcular_promedio' termino sin retornar un valor"
.align 3
dbl1: .double 8.5
.align 3
dbl2: .double 9.0
.align 3
dbl3: .double 8.0
str1: .asciiz "Notas:"
str2: .asciiz "Promedio:"
.align 3
dbl4: .double 7.0
str3: .asciiz "Estado: Aprobado"
.align 3
dbl5: .double 6.0
str4: .asciiz "Estado: Reposicion"
str5: .asciiz "Estado: Reprobado"

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # call main, 0
    jal f_main
    # halt
    li $v0, 10
    syscall
    # func sumar_tres(n1, n2, n3):
f_sumar_tres:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -16
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # t1 = n1 + n2
    l.d $f0, 32($fp)
    l.d $f2, 24($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -8($fp)
    # t2 = t1 + n3
    l.d $f0, -8($fp)
    l.d $f2, 16($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -16($fp)
    # return t2
    l.d $f0, -16($fp)
    j f_sumar_tres_ret
    # end_func
    la $a0, __noret_sumar_tres
    j __error
f_sumar_tres_ret:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func calcular_promedio(n1, n2, n3):
f_calcular_promedio:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -40
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # param n1
    addi $sp, $sp, -8
    l.d $f0, 32($fp)
    s.d $f0, 0($sp)
    # param n2
    addi $sp, $sp, -8
    l.d $f0, 24($fp)
    s.d $f0, 0($sp)
    # param n3
    addi $sp, $sp, -8
    l.d $f0, 16($fp)
    s.d $f0, 0($sp)
    # t3 = call sumar_tres, 3
    jal f_sumar_tres
    addi $sp, $sp, 24           # saca los argumentos
    s.d $f0, -8($fp)
    # suma = t3
    l.d $f0, -8($fp)
    s.d $f0, -16($fp)
    # t4 = (float) 3
    li $t0, 3
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -24($fp)
    # t5 = suma / t4
    l.d $f0, -16($fp)
    l.d $f2, -24($fp)
    mtc1 $zero, $f4
    cvt.d.w $f4, $f4
    c.eq.d $f2, $f4
    bc1t __err_div
    div.d $f0, $f0, $f2
    s.d $f0, -32($fp)
    # promedio = t5
    l.d $f0, -32($fp)
    s.d $f0, -40($fp)
    # return promedio
    l.d $f0, -40($fp)
    j f_calcular_promedio_ret
    # end_func
    la $a0, __noret_calcular_promedio
    j __error
f_calcular_promedio_ret:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func main():
f_main:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -56
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # nota1 = 8.5
    la $t9, dbl1
    l.d $f0, 0($t9)
    s.d $f0, -8($fp)
    # nota2 = 9.0
    la $t9, dbl2
    l.d $f0, 0($t9)
    s.d $f0, -16($fp)
    # nota3 = 8.0
    la $t9, dbl3
    l.d $f0, 0($t9)
    s.d $f0, -24($fp)
    # param nota1
    addi $sp, $sp, -8
    l.d $f0, -8($fp)
    s.d $f0, 0($sp)
    # param nota2
    addi $sp, $sp, -8
    l.d $f0, -16($fp)
    s.d $f0, 0($sp)
    # param nota3
    addi $sp, $sp, -8
    l.d $f0, -24($fp)
    s.d $f0, 0($sp)
    # t6 = call calcular_promedio, 3
    jal f_calcular_promedio
    addi $sp, $sp, 24           # saca los argumentos
    s.d $f0, -32($fp)
    # prom = t6
    l.d $f0, -32($fp)
    s.d $f0, -40($fp)
    # param "Notas:"
    addi $sp, $sp, -8
    la $t0, str1
    sw $t0, 0($sp)
    # param nota1
    addi $sp, $sp, -8
    l.d $f0, -8($fp)
    s.d $f0, 0($sp)
    # param nota2
    addi $sp, $sp, -8
    l.d $f0, -16($fp)
    s.d $f0, 0($sp)
    # param nota3
    addi $sp, $sp, -8
    l.d $f0, -24($fp)
    s.d $f0, 0($sp)
    # call imprimir, 4
    lw $a0, 24($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 16($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 8($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 0($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 32           # saca los argumentos
    # param "Promedio:"
    addi $sp, $sp, -8
    la $t0, str2
    sw $t0, 0($sp)
    # param prom
    addi $sp, $sp, -8
    l.d $f0, -40($fp)
    s.d $f0, 0($sp)
    # call imprimir, 2
    lw $a0, 8($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 0($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 16           # saca los argumentos
    # t7 = prom >= 7.0
    l.d $f0, -40($fp)
    la $t9, dbl4
    l.d $f2, 0($t9)
    li $t0, 1
    c.le.d $f2, $f0
    bc1t __fcmp_1
    li $t0, 0
__fcmp_1:
    sw $t0, -48($fp)
    # if_false t7 goto L1
    lw $t0, -48($fp)
    beq $t0, $zero, L1
    # param "Estado: Aprobado"
    addi $sp, $sp, -8
    la $t0, str3
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # goto L2
    j L2
    # L1:
L1:
    # t8 = prom >= 6.0
    l.d $f0, -40($fp)
    la $t9, dbl5
    l.d $f2, 0($t9)
    li $t0, 1
    c.le.d $f2, $f0
    bc1t __fcmp_2
    li $t0, 0
__fcmp_2:
    sw $t0, -56($fp)
    # if_false t8 goto L3
    lw $t0, -56($fp)
    beq $t0, $zero, L3
    # param "Estado: Reposicion"
    addi $sp, $sp, -8
    la $t0, str4
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # goto L4
    j L4
    # L3:
L3:
    # param "Estado: Reprobado"
    addi $sp, $sp, -8
    la $t0, str5
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # L4:
L4:
    # L2:
L2:
    # return
    j f_main_ret
    # end_func
f_main_ret:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra

# ------------------------------ RUNTIME 
# __concat: $a0 = s1, $a1 = s2  ->  $v0 = nueva cadena s1 + s2 (memoria con sbrk)
__concat:
    move $t4, $a0
    move $t5, $a1
    li $t6, 0
    move $t0, $t4
__cc_len1:
    lb $t1, 0($t0)
    beqz $t1, __cc_len2s
    addi $t6, $t6, 1
    addi $t0, $t0, 1
    j __cc_len1
__cc_len2s:
    move $t0, $t5
__cc_len2:
    lb $t1, 0($t0)
    beqz $t1, __cc_alloc
    addi $t6, $t6, 1
    addi $t0, $t0, 1
    j __cc_len2
__cc_alloc:
    addi $a0, $t6, 1
    li $v0, 9
    syscall
    move $t7, $v0
    move $t0, $v0
__cc_cp1:
    lb $t1, 0($t4)
    beqz $t1, __cc_cp2
    sb $t1, 0($t0)
    addi $t0, $t0, 1
    addi $t4, $t4, 1
    j __cc_cp1
__cc_cp2:
    lb $t1, 0($t5)
    sb $t1, 0($t0)
    beqz $t1, __cc_done
    addi $t0, $t0, 1
    addi $t5, $t5, 1
    j __cc_cp2
__cc_done:
    move $v0, $t7
    jr $ra

# __strequal: $a0, $a1  ->  $v0 = 1 si son iguales, 0 si no
__strequal:
    lb $t0, 0($a0)
    lb $t1, 0($a1)
    bne $t0, $t1, __se_no
    beqz $t0, __se_yes
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j __strequal
__se_yes:
    li $v0, 1
    jr $ra
__se_no:
    li $v0, 0
    jr $ra

# Errores de ejecución: imprimen el mensaje y terminan el programa.
__err_div:
    la $a0, __err_div_msg
    j __error
__err_stack:
    la $a0, __err_stack_msg
    j __error
__error:
    li $v0, 4
    syscall
    li $a0, 10
    li $v0, 11
    syscall
    li $v0, 10
    syscall
