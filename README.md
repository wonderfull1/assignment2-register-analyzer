# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview

This assignment demonstrates core x86-64 architecture concepts using NASM assembly in the SASM IDE. The **Register and Memory Operations Analyzer** (`src/register_analyzer.asm`) investigates how overlapping CPU registers behave on partial writes, how x86-64 addressing modes compute effective memory addresses, how arithmetic instructions update processor flags in `RFLAGS`, and how bitwise instructions manipulate individual bits.

### Summary of Implemented Functionality
- Loaded 64-bit, 16-bit, and 8-bit variables from `.data` into general-purpose registers and verified partial register modifications across `RAX`, `EAX`, `AX`, and `AL`.
- Observed special-purpose registers (`RIP`, `RSP`, `RBP`, `RFLAGS`) across breakpoints in the SASM debugger.
- Demonstrated register, immediate, direct, register-indirect (`LEA`), based-indexed, and displacement-indexed addressing on a 5-element 64-bit array (`numbers`), storing all retrieved values in `.bss`.
- Triggered and verified the Zero Flag (`ZF`), Carry Flag (`CF`), Sign Flag (`SF`), and Overflow Flag (`OF`) with targeted arithmetic operations.
- Executed `AND`, `OR`, `XOR`, and `NOT` on 8-bit values (`0x3C` and `0x0F`) and saved every result in `.bss`.

---

## B. Register Organization

### General-Purpose Registers and Register Relationships
General-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI`, `R8`–`R15`) are high-speed CPU storage locations used for arithmetic, logic, counters, and memory addressing. The four legacy registers share overlapping sub-registers at 64-bit, 32-bit, 16-bit, and 8-bit widths:

| 64-bit | 32-bit (Lower) | 16-bit (Lower) | High 8-bit (Bits 8–15) | Low 8-bit (Bits 0–7) |
| :---: | :---: | :---: | :---: | :---: |
| `RAX` | `EAX` | `AX` | `AH` | `AL` |
| `RBX` | `EBX` | `BX` | `BH` | `BL` |
| `RCX` | `ECX` | `CX` | `CH` | `CL` |
| `RDX` | `EDX` | `DX` | `DH` | `DL` |

### Partial Register Modification Experiment (`RAX`)

| Step | Instruction | Resulting `RAX` Value (Hex) | Effect on Upper Bits |
| :---: | :--- | :---: | :--- |
| 1 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | Full 64-bit value loaded |
| 2 | `mov al, 0x55` | `0x123456789ABCDE55` | Only bits 0–7 changed; upper 56 bits preserved |
| 3 | `mov ax, 0x1122` | `0x123456789ABC1122` | Only bits 0–15 changed; upper 48 bits preserved |
| 4 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | **Upper 32 bits automatically cleared to `0`** |

**Why writing to `EAX` clears the upper 32 bits of `RAX`:** In x86-64 architecture, every 32-bit write to a 32-bit register (`EAX`, `EBX`, etc.) implicitly zero-extends the value into the full 64-bit register. This eliminates false hardware dependencies on old upper bits and improves out-of-order CPU execution. Writes to 8-bit (`AL`) and 16-bit (`AX`) sub-registers preserve upper bits for backward compatibility.

### Special-Purpose Registers
Unlike general-purpose registers (`RAX`–`RDX`, `RSI`, `RDI`, `R8`–`R15`) used for general calculations, the following registers manage instruction flow, stack frames, status flags, and segmentation:

| Register | Category | Purpose |
| :---: | :--- | :--- |
| `RIP` | Special-Purpose | **Instruction Pointer:** holds the memory address of the next instruction to execute. |
| `RFLAGS` | Special-Purpose | **Processor Flags:** stores condition bits (`ZF`, `CF`, `SF`, `OF`, etc.) updated by arithmetic and logic operations. |
| `RSP` | Special-Purpose | **Stack Pointer:** points to the current top of the stack (observed at `0x60fe58`). |
| `RBP` | Special-Purpose | **Base Pointer:** marks the base of the current stack frame (observed at `0x60fe60`). |
| `CS` | Segment | **Code Segment:** segment selector for executable code (managed by the OS in 64-bit mode). |
| `DS` | Segment | **Data Segment:** legacy data segment selector (flat 0 base in x86-64). |
| `SS` | Segment | **Stack Segment:** segment selector associated with the stack. |
| `ES` | Segment | **Extra Segment:** auxiliary legacy segment selector historically used in string operations. |

**How `RIP` changes during execution:** After fetching each instruction, the CPU advances `RIP` by that instruction's byte length so it points to the next instruction in memory. In SASM, `RIP` progressed sequentially across breakpoints from `0x401514 <main+52>` (`[BP 1]`) to `0x40151c <main+60>` (`[BP 3]`), `0x401522 <main+66>` (`[BP 4]`), and `0x4015fc <main+284>` (`[BP 9]`).

### Register Verification Screenshots (SASM)

**1. Initial 64-bit load (`RAX = 0x123456789ABCDEF0`, `RIP = 0x401514`, `RSP = 0x60fe58`):**
![Initial Register State](docs/screenshots/reg_initial.png)

**2. After modifying `AL` (`0x55`) and `AX` (`0x1122`) — upper 48 bits preserved (`RAX = 0x123456789ABC1122`):**
![After AX Modification](docs/screenshots/reg_after_ax.png)

**3. After modifying `EAX` (`0xAABBCCDD`) — upper 32 bits cleared to zero (`RAX = 0x00000000AABBCCDD`):**
![After EAX Modification](docs/screenshots/reg_after_eax.png)

---

## C. Addressing Modes

### Register and Immediate Addressing
- `mov rax, rbx` — **Register addressing**: destination is `RAX`, source is `RBX`. Both operands are CPU registers.
- `mov rcx, 100` — **Immediate addressing**: destination is `RCX`, source is the constant `100`.
- `mov rdx, 0x1234` — **Immediate addressing**: destination is `RDX`, source is the hexadecimal constant `0x1234`.

**Difference:** A **register operand** accesses data stored inside a CPU register, while an **immediate operand** is a constant literal encoded directly in the instruction itself (it can only serve as a source, never as a destination).

### Memory Addressing Modes and Effective Address Calculation
The 64-bit array `numbers dq 10, 20, 30, 40, 50` starts at base address `0x40302b` (loaded into `RBX` via `lea rbx, [numbers]`). Because each `dq` element occupies **8 bytes**, element indices are scaled by 8 using the x86-64 effective address formula:

**Effective Address = Base + (Index * Scale) + Displacement**

- **Base:** register holding the starting address of the array (`RBX`).
- **Index:** register holding the element index (`RCX`).
- **Scale:** element size multiplier (`1`, `2`, `4`, or `8`; here `8` bytes per 64-bit integer).
- **Displacement:** constant byte offset added to the address (`+8` for `numbers[1]`, `+32` for `numbers[4]`).

| Addressing Mode | Instruction | Effective Address | Element | Stored Variable | Result |
| :--- | :--- | :--- | :---: | :--- | :---: |
| Direct Memory | `mov rax, qword [numbers]` | `numbers` (`0x40302b`) | `numbers[0]` | `direct_val` | `10` |
| Register Indirect | `mov rax, qword [rbx]` | `RBX` (`0x40302b`) | `numbers[0]` | `indirect_val` | `10` |
| Based-Indexed | `mov rax, qword [rbx + rcx*8]` (`rcx=2`) | `0x40302b + 2*8` (`+16`) | `numbers[2]` | `indexed_val` | `30` |
| Displacement | `mov rax, qword [rbx + 8]` | `0x40302b + 8` | `numbers[1]` | `disp_elem1` | `20` |
| Base + Index*Scale + Disp | `mov rax, qword [rbx + rcx*8 + 8]` (`rcx=1`) | `0x40302b + 1*8 + 8` (`+16`) | `numbers[2]` | `disp_elem2` | `30` |
| Displacement | `mov rax, qword [rbx + 32]` | `0x40302b + 32` | `numbers[4]` | `disp_elem4` | `50` |

### Addressing Verification Screenshot (SASM)
![Memory Addressing Results](docs/screenshots/addressing_memory.png)

---

## D. Processor Flags

Arithmetic instructions update condition bits inside `RFLAGS` (`eflags` in SASM):
- **Zero Flag (`ZF`):** set to `1` when the result of an operation is `0`.
- **Carry Flag (`CF`):** set to `1` when an unsigned addition carries out of the top bit or an unsigned subtraction requires a borrow.
- **Sign Flag (`SF`):** equals the most significant bit (MSB) of the result (`1` for negative values in two's complement, `0` for non-negative).
- **Overflow Flag (`OF`):** set to `1` when a signed arithmetic operation produces a result outside the representable signed range.

### Flag Experiments Summary

| Operation | Width | Result (Hex) | `eflags` (SASM) | ZF | CF | SF | OF |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :---: |
| `25 - 25` | 64-bit (`RAX`) | `0x0` (`0`) | `0x246 [ PF ZF IF ]` | `1` | `0` | `0` | `0` |
| `3 - 5` | 16-bit (`AX`) | `0xFFFE` (`-2` signed / `65534` unsigned) | `0x293 [ CF AF SF IF ]` | `0` | `1` | `1` | `0` |
| `127 + 1` | 8-bit (`AL`) | `0x80` (`-128` signed / `128` unsigned) | `0xa92 [ AF SF IF OF ]` | `0` | `0` | `1` | `1` |

### Flag Analysis
- **Part A (`25 - 25`):** Every bit of `RAX` becomes `0`, setting `ZF = 1`. No borrow, negative MSB, or signed overflow occurs (`CF = 0`, `SF = 0`, `OF = 0`).
- **Part B & C (`3 - 5` in 16-bit `AX`):** Subtracting `5` from `3` in unsigned arithmetic requires a borrow past bit 15, setting `CF = 1`. The 16-bit result is `0xFFFE` (`1111 1111 1111 1110` in binary), whose MSB (bit 15) is `1`, so `SF = 1`. As a signed 16-bit value, `-2` is well within `[-32768, 32767]`, so `OF = 0`.
- **Part D (`127 + 1` in