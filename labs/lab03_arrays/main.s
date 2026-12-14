.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
.balign 4
numbers:
    .word 10, 20, 30, 40, 50
.balign 4
result:
    .space 12

.text
.type main, %function
.thumb_func
main:
    @ Вказівники на початок масивів
    ldr r0, =numbers    @ R0 = база масиву numbers
    ldr r1, =result     @ R1 = база масиву result

    @ Крок 1: result[0] = numbers[0] + numbers[1] (10 + 20 = 30)
    ldr r2, [r0, #0]    @ R2 = numbers[0] (зміщення 0 байтів)
    ldr r3, [r0, #4]    @ R3 = numbers[1] (зміщення 4 байти)
    add r4, r2, r3      @ R4 = 30 (0x1E)
    str r4, [r1, #0]    @ result[0] = 30 (зміщення 0 байтів)

    @ Крок 2: result[1] = numbers[2] + numbers[3] (30 + 40 = 70)
    ldr r2, [r0, #8]    @ R2 = numbers[2] (зміщення 8 байтів)
    ldr r3, [r0, #12]   @ R3 = numbers[3] (зміщення 12 байтів)
    add r5, r2, r3      @ R5 = 70 (0x46)
    str r5, [r1, #4]    @ result[1] = 70 (зміщення 4 байти)

    @ Крок 3: result[2] = numbers[4] (50 без змін)
    ldr r6, [r0, #16]   @ R6 = numbers[4] (зміщення 16 байтів)
    str r6, [r1, #8]    @ result[2] = 50 (зміщення 8 байтів)


stop:
    nop
    b stop
.size main, .-main
