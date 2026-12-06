.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
.balign 4
A:
    .space 4
B:
    .space 4
C:
    .space 4

.text
.type main, %function
.thumb_func
main:
    @ Зберігаємо X = 100 (0x64) у змінну A в RAM
    ldr r0, =A          @ R0 = адреса змінної A
    mov r1, #100        @ R1 = 100 (0x64)
    str r1, [r0]        @ Записуємо 100 у пам'ять за адресою A

    @ Зберігаємо Y = 37 (0x25) у змінну B в RAM
    ldr r0, =B          @ R0 = адреса змінної B
    mov r1, #37         @ R1 = 37 (0x25)
    str r1, [r0]        @ Записуємо 37 у пам'ять за адресою B

    @ Зчитуємо A та B з RAM, додаємо і зберігаємо результат у C
    ldr r0, =A          @ R0 = адреса A
    ldr r1, [r0]        @ R1 = вміст A (100)
    ldr r0, =B          @ R0 = адреса B
    ldr r2, [r0]        @ R2 = вміст B (37)
    add r3, r1, r2      @ R3 = 100 + 37 = 137 (0x89)
    ldr r0, =C          @ R0 = адреса C
    str r3, [r0]        @ Записуємо 137 у пам'ять за адресою C

stop:
    nop
    b stop
.size main, .-main