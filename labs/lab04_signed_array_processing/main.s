.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
values:
    .byte 13, -10, 0, 14, -18, -9, 12, -19, 16

.text
.type main, %function
.thumb_func
main:
    ldr r0, =values       @ R0 = pointer to the first signed byte
    mov r1, #9            @ R1 = лічильник елементів, що залишилися
    mov r3, #0            @ R3 = підсумковий результат (обчислиться після циклу)
    mov r4, #0            @ R4 = changed_count (кількість від'ємних елементів)

loop:
    ldrsb r2, [r0]        @ R2 = поточний знаковий байт, розширений до 32 біт
    cmp r2, #0            @ Порівнюємо значення зі знаком із 0
    bge non_negative      @ Якщо R2 >= 0 (включно з 0), переходимо до подвоєння

    rsb r2, r2, #0        @ R2 = 0 - R2 (перетворюємо від'ємне число на додатне)
    add r4, r4, #1        @ Збільшуємо лічильник змінених від'ємних значень
    b store_elem          @ Переходимо до запису байта в пам'ять

non_negative:
    lsl r2, r2, #1        @ R2 = R2 * 2 (подвоюємо невід'ємне значення, включно з 0)

store_elem:
    strb r2, [r0]         @ Записуємо молодший байт назад за поточною адресою R0
    add r0, r0, #1        @ Зсуваємо покажчик на наступний байт (крок +1)
    subs r1, r1, #1       @ Зменшуємо лічильник і оновлюємо прапорці (Z, N, C, V)
    bne loop              @ Повторюємо, поки R1 != 0

    lsl r3, r4, #2        @ R3 = changed_count * 4 (фінальний результат)

stop:
    nop
    b stop
.size main, .-main
