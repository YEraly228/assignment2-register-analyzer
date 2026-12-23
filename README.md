# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

**Repository:** `assignment2-register-analyzer`  
**Source File:** `src/register_analyzer.asm`  
**Architecture:** x86-64 (NASM)  
**Environment:** SASM (x64 mode, NASM assembler)

---

## A. Project Overview

The **Register and Memory Operations Analyzer** is an x86-64 NASM assembly program designed to inspect how data moves through processor registers, memory addressing structures, CPU status flags, and bitwise logic units. Instead of relying on console output alone, execution is verified inside the SASM debugger using breakpoints placed right after key instructions so that register states, `.bss` memory snapshots, and `RFLAGS` transitions can be observed before later instructions overwrite them.

Implemented functionality:
- **Register organization & sub-register relationships:** Loading `value_a`, `value_b`, `value_c`, `byte_data`, and `word_data`, and observing how modifications to `AL`, `AX`, and `EAX` interact with `RAX`.
- **Special-purpose & segment register inspection:** Documenting `RIP`, `RFLAGS`, `RSP`, `RBP`, and segment selectors (`CS`, `DS`, `SS`, `ES`) alongside debugger observations.
- **Addressing modes:** Demonstrating register, immediate, direct, register-indirect (`LEA`), based-indexed, and displacement-indexed accesses across a 5-element 64-bit array (`numbers`).
- **Processor flags:** Triggering and verifying `ZF`, `CF`, `SF`, and `OF` across subtraction and addition edge cases.
- **Bitwise operations:** Executing 8-bit `AND`, `OR`, `XOR`, and `NOT` operations on `0x3C` and `0x0F` and storing results in `.bss`.

---

## B. Register Organization

### General-Purpose Registers and Size Hierarchy
In x86-64, general-purpose registers are 64 bits wide and provide backward-compatible views into narrower slices:

| 64-bit | 32-bit | 16-bit | 8-bit High | 8-bit Low |
| :--- | :--- | :--- | :--- | :--- |
| `RAX` | `EAX` | `AX` | `AH` | `AL` |
| `RBX` | `EBX` | `BX` | `BH` | `BL` |
| `RCX` | `ECX` | `CX` | `CH` | `CL` |
| `RDX` | `EDX` | `DX` | `DH` | `DL` |

#### Sub-Register Modification Experiment (`0x123456789ABCDEF0`)
1. **Initial load:** `mov rax, 0x123456789ABCDEF0` sets `RAX` to `0x123456789ABCDEF0` (`EAX = 0x9ABCDEF0`, `AX = 0xDEF0`, `AH = 0xDE`, `AL = 0xF0`).
2. **Modify `AL` (`0x55`):** Affects only the lowest 8 bits (`RAX` becomes `0x123456789ABCDF55`); bits `8..63` remain unchanged.
3. **Modify `AX` (`0x1122`):** Updates both `AL` (`0x22`) and `AH` (`0x11`), yielding `0x123456789ABC1122`; bits `16..63` stay preserved.
4. **Modify `EAX` (`0xAABBCCDD`):** In x86-64 long mode, writing to a 32-bit general-purpose register **automatically zero-extends** the result into the full 64-bit register, clearing bits `32..63` to `0` (`RAX` becomes `0x00000000AABBCCDD`).

### Special-Purpose and Segment Registers
- **`RIP` (Instruction Pointer):** Points to the next instruction to be fetched and executed. During sequential execution it advances by the encoded instruction length; branches, calls, and returns jump it to a target address.
- **`RFLAGS` (Processor Flags):** Holds status flags (`ZF`, `CF`, `SF`, `OF`, `PF`, `AF`), direction/interrupt controls, and system flags.
- **`RSP` (Stack Pointer):** Tracks the current top of the stack; moves downward on `push`/`call` and upward on `pop`/`ret`.
- **`RBP` (Base Pointer):** Conventional frame anchor used in debugging and stack-frame layout (`push rbp` / `mov rbp, rsp`).
- **Segment Registers (`CS`, `DS`, `SS`, `ES`):** Retained for architectural compatibility and descriptor selection; user-space x86-64 programs use a flat address model and should not manually overwrite segment registers.

### Register Screenshots
- `docs/screenshots/registers_initial.png` — `RAX`, `RBX`, `RCX`, `RDX`, `RIP`, `RSP`, and `RFLAGS` after initial loads.
- `docs/screenshots/registers_rax_hierarchy.png` — Before/after captures for `AL`, `AX`, and `EAX` modifications.

---

## C. Addressing Modes

### Register and Immediate Addressing
- `mov rax, rbx` — **Register addressing** (source: `RBX`, destination: `RAX`; both operands reside in CPU registers).
- `mov rcx, 100` — **Immediate addressing** (source: decimal constant `100`, destination: `RCX`).
- `mov rdx, 0x1234` — **Immediate addressing** (source: hexadecimal constant `0x1234`, destination: `RDX`).

### Memory Addressing Over `numbers dq 10, 20, 30, 40, 50`
Each element in `numbers` is a 64-bit quadword (**8 bytes**), so indexing element `i` uses a scale factor of `8`:

$$\text{EA} = \text{Base} + (\text{Index} \times \text{Scale}) + \text{Displacement}$$

| Mode | Example in `register_analyzer.asm` | Effective Address Logic | Target Value | Saved Variable |
| :--- | :--- | :--- | :---: | :--- |
| Direct | `mov rax, [numbers]` | Address of label `numbers` | `10` | `addr_direct` |
| Register Indirect (`LEA`) | `lea rbx, [numbers]` then `mov rax, [rbx]` | `RBX` holds `&numbers`; dereference `[RBX]` | `10` | `addr_indirect` |
| Based-Indexed | `mov rcx, 2` / `mov rax, [rbx + rcx*8]` | `RBX + 2 * 8` | `30` | `addr_indexed` |
| Displacement + Indexed | `mov rcx, 1` / `mov rax, [numbers + rcx*8]` | `&numbers + 1 * 8` | `20` | `addr_elem1` |
| Displacement + Indexed | `mov rcx, 2` / `mov rax, [numbers + rcx*8]` | `&numbers + 2 * 8` | `30` | `addr_elem2` |
| Displacement + Indexed | `mov rcx, 4` / `mov rax, [numbers + rcx*8]` | `&numbers + 4 * 8` | `50` | `addr_elem4` |

### Memory Screenshots
- `docs/screenshots/memory_addressing.png` — Registers and `.bss` memory variables confirming `10`, `20`, `30`, `50`.

---

## D. Processor Flags

Key status flags in `RFLAGS`:
- **`ZF` (Zero Flag):** `1` when the arithmetic/logical result equals `0`.
- **`CF` (Carry Flag):** `1` when an unsigned operation produces a carry-out or borrow.
- **`SF` (Sign Flag):** Mirrors the most significant bit (MSB) of the result (`1` if negative in two's complement).
- **`OF` (Overflow Flag):** `1` when signed two's complement arithmetic overflows the destination width.

| Operation | Result | `ZF` | `CF` | `SF` | `OF` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `25 - 25` | `0` | `1` | `0` | `0` | `0` |
| `3 - 5` (16-bit `AX`) | `0xFFFE` | `0` | `1` | `1` | `0` |
| `127 + 1` (8-bit `AL`) | `0x80` | `0` | `0` | `1` | `1` |

### Signed Overflow vs. Unsigned Carry
- **Unsigned carry (`CF`)** tracks whether unsigned arithmetic wrapped past the representable range (for example, `3 - 5` in 16-bit `AX` borrows and wraps to `0xFFFE`, setting `CF = 1`).
- **Signed overflow (`OF`)** tracks whether the sign bit flipped invalidly for signed numbers (for example, adding `1` to signed 8-bit max `+127` (`0x7F`) produces `0x80` (`-128`), so `OF = 1` and `SF = 1`, while `CF = 0` because no unsigned carry-out occurred).

### Flag Screenshots
- `docs/screenshots/flags_zf.png` — `RFLAGS` right after `sub rax, 25`.
- `docs/screenshots/flags_cf_sf.png` — `RFLAGS` right after `sub ax, 5`.
- `docs/screenshots/flags_of.png` — `RFLAGS` right after `add al, 1`.

---

## E. Bitwise Operations

Using `bit_a = 0x3C` (`00111100` in binary) and `bit_b = 0x0F` (`00001111` in binary) in 8-bit `AL`:

| Operation | Operand A | Operand B | Result | Binary Representation | Notes |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `AND` | `0x3C` | `0x0F` | `0x0C` | `00111100 & 00001111 = 00001100` | Keeps bits set in both operands (bit masking). |
| `OR` | `0x3C` | `0x0F` | `0x3F` | `00111100 | 00001111 = 00111111` | Sets bits present in either operand. |
| `XOR` | `0x3C` | `0x0F` | `0x33` | `00111100 ^ 00001111 = 00110011` | Highlights bits that differ between operands. |
| `NOT` | `0x3C` | — | `0xC3` | `~00111100 = 11000011` | One's complement; **does not modify `RFLAGS`**. |

### Bitwise Screenshots
- `docs/screenshots/bitwise_operations.png` — `AL` and `.bss` values (`res_and`, `res_or`, `res_xor`, `res_not`).

---

## F. Instructions to Compile and Run

1. **Environment:** Install SASM configured for **x64** with **NASM** as the assembler.
2. **Open Project:** Open `src/register_analyzer.asm` inside SASM.
3. **Assemble:** Press **Build** (`F9`) to verify zero NASM/linker errors.
4. **Debug & Verify:** Set breakpoints immediately after the register, addressing, flag, and bitwise blocks, then run **Debug** (`F8`) to inspect `Registers`, `RFLAGS`, and `.bss` memory.

---

## G. Reflection

Working on `register_analyzer.asm` made the hardware model behind high-level variables much more concrete. Seeing `RAX`, `EAX`, `AX`, `AH`, and `AL` overlap—and especially watching `mov eax, 0xAABBCCDD` zero-extend the upper half of `RAX`—clarified why mixing register widths without care causes subtle bugs. Working with `LEA` and scale-by-8 addressing also reinforced how arrays are just contiguous byte addresses under the hood.

Inspecting `RFLAGS` with breakpoints was the most valuable debugging habit from this assignment. Because `MOV` instructions preserve arithmetic flags while subsequent math overwrites them, placing breakpoints directly after `SUB` and `ADD` was essential to separate `CF` from `OF`. In practice, bitwise operations are foundational for hardware masks, permissions, protocol parsing, and fast register idioms, and the main challenge was keeping debugger snapshots aligned with the exact instruction being evaluated.