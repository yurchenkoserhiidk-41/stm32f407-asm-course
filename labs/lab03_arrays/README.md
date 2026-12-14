# Practical Work 3 — Arrays and Block Data Transfer

Work in `labs/lab03_arrays/` on branch `lab03` in your personal fork.
Follow the [student workflow](../../docs/student-workflow.md).
Build from the repository root: `make PROJECT=labs/lab03_arrays`.
Complete Lab 2 first.

## Goal

Declare arrays, calculate element addresses, read and write elements, and walk
through a word array using post-indexed addressing. `LDM/STM` are an optional
extension after the required work.

## Array addressing

Array indices start at zero. The offset is measured in **bytes**:

```text
address(array[i]) = base_address + i × element_size
```

| Declaration | Element size | Offset of element 2 | Load / store |
|---|---:|---:|---|
| `.byte` | 1 byte | 2 | `LDRB / STRB` |
| `.hword` | 2 bytes | 4 | `LDRH / STRH` |
| `.word` | 4 bytes | 8 | `LDR / STR` |

Use `.balign 2` before halfword arrays and `.balign 4` before word arrays,
especially after byte arrays. For this lab, all elements are unsigned.

## Guided examples

Each listing is a complete, separately buildable project. Predict the results,
step through the code, and inspect both registers and memory. These examples
teach individual mechanisms; combine them into your own variant algorithm.

### Example 1 — Read a word array

Build: `make PROJECT=examples/array_word_read`. Step through each instruction.

```asm
.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
.balign 4
numbers:
    .word 10, 20, 30, 40, 50

.text
.type main, %function
.thumb_func
main:
    ldr r0, =numbers
    ldr r1, [r0, #8]   @ numbers[2] = 30

stop:
    nop
    b stop
.size main, .-main
```

R1 = 30. `numbers[2]` is eight bytes after the base, because each word occupies four bytes.

### Example 2 — Write an array element

Build: `make PROJECT=examples/array_word_write`. Step through each instruction.

```asm
.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
.balign 4
numbers:
    .word 10, 20, 30, 40, 50

.text
.type main, %function
.thumb_func
main:
    ldr r0, =numbers
    mov r1, #42
    str r1, [r0, #12]  @ numbers[3] = 42

stop:
    nop
    b stop
.size main, .-main
```

The array becomes `10, 20, 30, 42, 50`. Element 3 has byte offset 12.

### Example 3 — Read a byte array

Build: `make PROJECT=examples/array_byte_read`. Step through each instruction.

```asm
.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
.balign 4
bytes:
    .byte 10, 20, 30, 40, 50

.text
.type main, %function
.thumb_func
main:
    ldr r0, =bytes
    ldrb r1, [r0, #2]  @ bytes[2] = 30

stop:
    nop
    b stop
.size main, .-main
```

R1 = 30. Compare `numbers[2]` at offset 8 with `bytes[2]` at offset 2. Explain why the same index requires different offsets.

### Example 4 — Advance a pointer

Build: `make PROJECT=examples/array_pointer_iteration`. Step through each instruction.

```asm
.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
.balign 4
numbers:
    .word 10, 20, 30, 40, 50

.text
.type main, %function
.thumb_func
main:
    ldr r0, =numbers
    ldr r1, [r0], #4   @ R1 = 10; R0 = base + 4
    ldr r2, [r0], #4   @ R2 = 20; R0 = base + 8
    ldr r3, [r0], #4   @ R3 = 30; R0 = base + 12

stop:
    nop
    b stop
.size main, .-main
```

R1 = 10, R2 = 20, R3 = 30. Record R0 after each load. This is three unrolled steps of pointer iteration; no branch-based loop is required.

## Required tasks

Use your Lab 1 variant number (1–7). Each variant has a different memory
algorithm. All use the same five unsigned input values:

```text
A = 10, B = 20, C = 30, D = 40, E = 50
```

1. Declare the array or arrays specified by your variant in `.data`. Input
   arrays contain the five values above in that order. Reserve separate
   destinations with `.space`: four bytes per word or one byte per byte.
   Use `.balign 4` before each word array, especially after byte storage.
2. Before coding, describe your algorithm in 3–5 sentences and calculate the
   expected final contents of every array. Plan how original values will be
   preserved until their last use.
3. Calculate the byte offsets yourself, using zero-based indices. Complete
   the address table below for every element of every declared array. Include
   actual addresses from Cortex-Debug and identify which elements are accessed.
4. Complete `main.s` using ordinary `LDR/STR/LDRB/STRB` as specified below.
   Load the source values from RAM; do not replace loads with immediate values
   or preinitialize a destination with the answer. Use registers for temporary
   values. Keep useful data registers available for the final screenshot and
   explain their roles. Only Variant 4 needs arithmetic (`ADD`).
5. Write each transfer explicitly. Required variants do not use loops, `CMP`,
   conditional branches, signed processing, `LDRSB`, stack operations, functions,
   or `LDM/STM`. Retain the starter's `stop` loop for debugger inspection.
6. Build, debug, and compare final registers and all arrays with your predictions.
   Explain why your load/store sizes are correct, why word elements advance by
   four bytes and byte elements by one, and what the byte offset of element 3
   of a halfword array would be.

The table gives an example format, not the offsets for your variant. Add rows
for all input and destination elements, including those that stay unchanged.

| Array / element | Index | Size (bytes) | Offset (bytes) | Actual address | Read / written / unchanged |
|---|---:|---:|---:|---|---|
| | | | | | |

## Variants

The following load/store counts refer to data accesses, excluding address
loads such as `ldr r0, =numbers`. Each variant needs 3–5 loads and 3–5 stores.
The required work uses one or two arrays and does not need a loop.

Indices in the pseudocode below identify elements, not byte offsets. Calculate
the byte offsets yourself. The final arrays are shown using A–E; substitute
the input values and predict the numeric results before debugging.

### Variant 1 — Swap elements

Declare `numbers` as five words and `bytes` as five bytes, both containing
A, B, C, D, E. Swap elements 1 and 3 in both arrays.

Pseudocode:

```text
swap numbers[1] with numbers[3]
swap bytes[1] with bytes[3]
```

Final arrays:

```text
numbers = [A, D, C, B, E]
bytes   = [A, D, C, B, E]
```

Save both original values in temporary registers before overwriting either
location. Use `LDR/STR` for words and `LDRB/STRB` for bytes. All other elements
stay unchanged. Data accesses: four loads and four stores.

### Variant 2 — Reverse into a new array

Declare five-word `numbers` containing A, B, C, D, E. Reserve a separate
five-word `result` using `.space`. Copy the values in reverse order.

Pseudocode:

```text
result[0] = numbers[4]
result[1] = numbers[3]
result[2] = numbers[2]
result[3] = numbers[1]
result[4] = numbers[0]
```

Final destination:

```text
result = [E, D, C, B, A]
```

Keep `numbers` unchanged. Use five `LDR` and five `STR` instructions; do not
preinitialize the destination with the answer.

### Variant 3 — Copy alternating elements

Declare five-word `numbers` containing A, B, C, D, E. Reserve a separate
three-word `result`. Copy every other source element, starting with element 0.

Pseudocode:

```text
result[0] = numbers[0]
result[1] = numbers[2]
result[2] = numbers[4]
```

Final destination:

```text
result = [A, C, E]
```

Keep `numbers` unchanged. Use three `LDR` and three `STR` instructions.

### Variant 4 — Pairwise sums

Declare five-word `numbers` containing A, B, C, D, E. Reserve a separate
three-word `result`. Add the first pair, add the second pair, and copy the
last element unchanged.

Pseudocode:

```text
result[0] = numbers[0] + numbers[1]
result[1] = numbers[2] + numbers[3]
result[2] = numbers[4]
```

Final destination:

```text
result = [A + B, C + D, E]
```

Read the operands from RAM, calculate each sum using `ADD`, then store it.
Keep `numbers` unchanged. Data accesses: five `LDR` and three `STR` instructions.

### Variant 5 — Rotate right by one

Declare one five-word `numbers` containing A, B, C, D, E. Move the last element
to the front and shift the others one position right. Do not create a second
array.

Pseudocode (perform these steps in this order):

```text
saved_last = numbers[4]
numbers[4] = numbers[3]
numbers[3] = numbers[2]
numbers[2] = numbers[1]
numbers[1] = numbers[0]
numbers[0] = saved_last
```

Final array:

```text
numbers = [E, A, B, C, D]
```

Keep `saved_last` in a register. Moving from the end toward the beginning
preserves values before they are reused. Explain this in your report.
Use five `LDR` and five `STR` instructions.

### Variant 6 — Word-to-byte selection

Declare five-word `numbers` containing A, B, C, D, E. Reserve a separate
**three-byte** `result`. Select source elements 1, 3, and 4.

Pseudocode:

```text
result[0] = low byte of numbers[1]
result[1] = low byte of numbers[3]
result[2] = low byte of numbers[4]
```

Final byte destination:

```text
result = [B, D, E]
```

Keep `numbers` unchanged. Use three `LDR` and three `STRB` instructions.
Source offsets use word size; destination offsets use byte size. All input
values fit in a byte. `STRB` writes only bits 7:0 and leaves neighboring bytes
unchanged; `STR` would write four bytes and exceed this destination's size.

### Variant 7 — Copy using post-indexed addressing

Declare five-word `source` containing A, B, C, D, E. Reserve a separate
**four-word** `destination`. Copy only the first four words in order.

Pseudocode:

```text
destination[0] = source[0]
destination[1] = source[1]
destination[2] = source[2]
destination[3] = source[3]
```

Final destination:

```text
destination = [A, B, C, D]
```

Keep all five source elements unchanged; E is not transferred. Use R0 as the
source pointer and R1 as the destination pointer. Implement four explicit
load/store pairs with post-indexed addressing (choose a data register):

```asm
    ldr rX, [r0], #4
    str rX, [r1], #4
```

Each access uses the old pointer, then advances only its own base register.
Record both pointers after each load and each store. Do not use a processing
loop or fixed-offset transfers. Data accesses: four `LDR` and four `STR`
instructions.

## Optional advanced task — `LDM/STM`

### Example 5 — Block data transfer

Build: `make PROJECT=examples/array_block_transfer`. Step through each instruction.

```asm
.syntax unified
.cpu cortex-m4
.thumb
.global main

.data
.balign 4
numbers:
    .word 10, 20, 30, 40, 50
copy:
    .space 16

.text
.type main, %function
.thumb_func
main:
    ldr r0, =numbers
    ldm r0, {r1-r3}    @ R1 = 10, R2 = 20, R3 = 30; no write-back
    ldm r0, {r1-r4}    @ R4 = 40; R0 still equals base
    ldr r0, =copy
    stm r0, {r1-r4}    @ Copy four words; R0 stays unchanged

stop:
    nop
    b stop
.size main, .-main
```

The first `LDM` loads the same three words as Example 4, but leaves R0 unchanged. The second loads four words, which `STM` writes to `copy`. Registers are mapped in increasing register-number order to increasing word addresses. Use aligned word addresses; these instructions do not transfer byte or halfword elements. With `ldm r0!, {r1-r4}` or `stm r0!, {r1-r4}`, R0 advances by 16 bytes. Keep the base register out of the transfer list when using write-back.

Compare `ldm r0, {r1-r4}` with four `LDR` instructions using offsets 0, 4, 8,
and 12, and `stm r0, {r1-r4}` with four corresponding `STR` instructions.
Then compare the write-back versions with four post-indexed loads/stores.
Record final register values, destination words, and base-pointer values.
The required array tasks must work without `LDM/STM`.

## Debugging and submission

Build from the repository root: `make PROJECT=labs/lab03_arrays`.
Press **F5**, select `labs/lab03_arrays`, and pause at `main`. The starter
assembles but does not implement a variant. After loading each base address,
open a Memory View at that address. Set a breakpoint on the `nop` at `stop`
and inspect the final registers and array contents there.

Display 20 bytes for a five-word array, 12 bytes for a three-word destination,
16 bytes for a four-word destination, five bytes for a five-byte array, or
three bytes for the byte destination in Variant 6. Inspect byte order as well
as values. For example, `x/5uw &numbers` displays five unsigned decimal words
and `x/5ub &bytes` displays five unsigned decimal bytes. Use your variant's
labels and element counts; prefix GDB commands with `-exec` in the Cortex-Debug
Debug Console. Restart the debug session before rerunning to restore initial
array contents.

Complete the following tables with all arrays and the relevant registers.
For word arrays, also show one word's four bytes in little endian order.

| Array | Initial contents | Expected final contents | Observed final contents |
|---|---|---|---|
| | | | |

| Register | Role | Expected value | Debugger value |
|---|---|---|---|
| | | | |

Submit commented `main.s` and append a **Student report** to this README with:

- name, GitHub username, and variant number;
- initial array contents and a 3–5 sentence description of your algorithm;
- expected and observed final contents of every array;
- calculated offsets, element sizes, and actual addresses in the address table;
- relevant register roles and expected/observed values;
- an explanation of why the selected load/store sizes are correct, answers to
  the element-size questions, and guided-example observations;
- for Variant 5, an explanation of how original values survive the updates;
- for Variant 7, both pointers after every post-indexed load and store;
- a 2–3 sentence conclusion comparing your predictions with the debugger.

Preserve the instructions. Include and reference
`screenshots/debug_registers.png` and `screenshots/debug_memory.png`.
The memory screenshot must clearly show the final modified or destination
array. For every variant with two arrays, show **both arrays** in Memory View,
including the unchanged source where applicable. Add a second memory screenshot
if needed to make both readable. Identify any optional work separately.

Open a PR from `lab03` to `master` in your own fork and send the instructor its
URL. Merge only after instructor approval, following the student workflow.
Do not commit generated build files.


## Student report

* **Name:** Yurchenko Serhii
* **GitHub username:** yurchenkoserhiidk-41
* **Variant:** 4

### Initial array contents and algorithm

Initial `numbers` array in RAM is `[10, 20, 30, 40, 50]` (five 32-bit words), and `result` reserves 12 bytes (three 32-bit words). The program loads `R0 = numbers` and `R1 = result`, reads `numbers[0]` and `numbers[1]` from RAM, adds them into `R4` (`30`), and stores the sum into `result[0]`. Next, it reads `numbers[2]` and `numbers[3]`, adds them into `R5` (`70`), and stores the sum into `result[1]`. Finally, it loads `numbers[4]` into `R6` (`50`) and stores it into `result[2]` while leaving `numbers` unchanged.

### Expected and observed final contents

* `numbers`: initial `[10, 20, 30, 40, 50]`, expected final `[10, 20, 30, 40, 50]`, observed `[10, 20, 30, 40, 50]` (e.g., `numbers[0] = 10` is `0A 00 00 00` in little-endian byte order).
* `result`: initial `[0, 0, 0]`, expected final `[30, 70, 50]`, observed `[30, 70, 50]` (e.g., `result[1] = 70 = 0x00000046` is `46 00 00 00` in little-endian byte order).

### Address and offset table

| Array / element | Index | Size (bytes) | Offset (bytes) | Actual address | Read / written / unchanged |
|---|---:|---:|---:|---|---|
| `numbers[0]` | 0 | 4 | 0 | `0x20000000` | Read |
| `numbers[1]` | 1 | 4 | 4 | `0x20000004` | Read |
| `numbers[2]` | 2 | 4 | 8 | `0x20000008` | Read |
| `numbers[3]` | 3 | 4 | 12 | `0x2000000C` | Read |
| `numbers[4]` | 4 | 4 | 16 | `0x20000010` | Read |
| `result[0]` | 0 | 4 | 0 | `0x20000014` | Written |
| `result[1]` | 1 | 4 | 4 | `0x20000018` | Written |
| `result[2]` | 2 | 4 | 8 | `0x2000001C` | Written |

### Registers

| Register | Role | Expected value | Debugger value |
|---|---|---|---|
| `R0` | Base address of `numbers` | `0x20000000` | `0x20000000` |
| `R1` | Base address of `result` | `0x20000014` | `0x20000014` |
| `R4` | Sum `numbers[0] + numbers[1]` | `30` (`0x0000001E`) | `0x1e` |
| `R5` | Sum `numbers[2] + numbers[3]` | `70` (`0x00000046`) | `0x46` |
| `R6` | Copied `numbers[4]` | `50` (`0x00000032`) | `0x32` |

### Load/store sizes, element questions, and guided examples

* **Load/store sizes:** Both `numbers` and `result` hold 32-bit word elements (4 bytes each), so `LDR` and `STR` transfer full 32-bit words without truncation.
* **Word vs. byte step and halfword index 3:** Because memory is byte-addressed and `address = base + index * element_size`, word elements advance by 4 bytes (`0, 4, 8, 12, 16`) and byte elements advance by 1 byte (`0, 1, 2, ...`). For a halfword array (`.hword`, 2 bytes per element), index `3` has byte offset `3 * 2 = 6`.
* **Guided examples observations:**
  * *Example 1:* `ldr r1, [r0, #8]` reads `numbers[2] = 30` at byte offset 8.
  * *Example 2:* `str r1, [r0, #12]` writes `42` into `numbers[3]` at byte offset 12, updating the array to `[10, 20, 30, 42, 50]`.
  * *Example 3:* `ldrb r1, [r0, #2]` reads `bytes[2] = 30` at byte offset 2 because each byte element is 1 byte wide rather than 4 bytes.
  * *Example 4:* Sequential post-indexed loads `ldr r1..r3, [r0], #4` load `10, 20, 30` while advancing `R0` by `+4` bytes after each access (`base + 4`, `base + 8`, `base + 12`).

### Screenshots

![Debug Registers](screenshots/debug_registers.png)
![Debug Memory](screenshots/debug_memory.png)

### Conclusion

Stepping through Variant 4 on STM32F411 confirmed that explicit word loads and stores compute `result = [30, 70, 50]` while leaving `numbers` intact at `[10, 20, 30, 40, 50]`. Memory inspection verified little-endian byte ordering and matched the predicted byte offsets (`0, 4, 8, 12, 16` for `numbers` and `0, 4, 8` for `result`). Using separate registers (`R4`, `R5`, `R6`) kept intermediate and final results clear at the `stop` breakpoint.