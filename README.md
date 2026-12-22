\# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations



\## A. Project Overview



This assignment explores core low-level x86-64 architecture concepts using NASM assembly in the SASM IDE. The \*\*Register and Memory Operations Analyzer\*\* (`src/register\_analyzer.asm`) demonstrates how CPU registers of different widths overlap, how effective memory addresses are computed using x86-64 addressing modes, how arithmetic instructions modify processor flags in `RFLAGS`, and how bitwise instructions manipulate individual bits.



\### Summary of Implemented Functionality

\- Loaded variables of 64-bit, 16-bit, and 8-bit sizes into general-purpose registers and verified partial register writes across `RAX`, `EAX`, `AX`, and `AL`.

\- Observed special-purpose registers (`RIP`, `RSP`, `RBP`, `RFLAGS`) step-by-step in the SASM debugger.

\- Demonstrated register, immediate, direct, register-indirect (`LEA`), based-indexed, and displacement-indexed memory addressing over a 5-element 64-bit array (`numbers`).

\- Triggered and verified the Zero Flag (`ZF`), Carry Flag (`CF`), Sign Flag (`SF`), and Overflow Flag (`OF`) using targeted arithmetic operations.

\- Implemented `AND`, `OR`, `XOR`, and `NOT` on 8-bit operands (`0x3C` and `0x0F`) and stored all results in `.bss`.



\---



\## B. Register Organization



\### General-Purpose Registers and Register Relationships

In x86-64, general-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI`, `R8`–`R15`) are fast on-chip storage locations used for arithmetic, data movement, counters, and memory addressing. The legacy registers (`RAX`–`RDX`) can be accessed at four overlapping widths:



| 64-bit | 32-bit (Lower) | 16-bit (Lower) | High 8-bit (Bits 8–15) | Low 8-bit (Bits 0–7) |

| :---: | :---: | :---: | :---: | :---: |

| `RAX` | `EAX` | `AX` | `AH` | `AL` |

| `RBX` | `EBX` | `BX` | `BH` | `BL` |

| `RCX` | `ECX` | `CX` | `CH` | `CL` |

| `RDX` | `EDX` | `DX` | `DH` | `DL` |



\### Partial Register Modification Experiment (`RAX`)



| Step | Instruction | Resulting `RAX` Value (Hex) | Effect on Upper Bits |

| :---: | :--- | :---: | :--- |

| 1 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | Full 64-bit register loaded |

| 2 | `mov al, 0x55` | `0x123456789ABCDE55` | Only lowest 8 bits changed; upper 56 bits preserved |

| 3 | `mov ax, 0x1122` | `0x123456789ABC1122` | Only lowest 16 bits changed; upper 48 bits preserved |

| 4 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | \*\*Upper 32 bits automatically zero-extended to `0`\*\* |



\*\*Why writing to `EAX` clears the upper 32 bits of `RAX`:\*\* By architectural design in x86-64, any 32-bit operation targeting a 32-bit register (`EAX`, `EBX`, etc.) implicitly zero-extends the result into the full 64-bit register. This avoids false hardware dependencies on stale upper-half values and simplifies superscalar out-of-order execution. In contrast, 8-bit (`AL`) and 16-bit (`AX`) writes preserve the upper bits for legacy compatibility.



\### Special-Purpose Registers

While `RAX`–`RDX`, `RSI`, `RDI`, and `R8`–`R15` handle general-purpose calculations, the following registers control execution, stack management, status flags, and memory segmentation:



| Register | Category | Purpose |

| :---: | :--- | :--- |

| `RIP` | Special-Purpose | \*\*Instruction Pointer:\*\* holds the memory address of the next instruction to fetch and execute. |

| `RFLAGS` | Special-Purpose | \*\*Processor Flags:\*\* stores status bits (`ZF`, `CF`, `SF`, `OF`, etc.) updated by arithmetic/logic instructions. |

| `RSP` | Special-Purpose | \*\*Stack Pointer:\*\* points to the current top of the call stack (observed at `0x60fe58`). |

| `RBP` | Special-Purpose | \*\*Base Pointer:\*\* marks the base of the current stack frame (observed at `0x60fe60`). |

| `CS` | Segment | \*\*Code Segment:\*\* defines the segment selector for executable code (managed by the OS in x86-64). |

| `DS` | Segment | \*\*Data Segment:\*\* historically referenced the default data segment (flat 0 base in 64-bit mode). |

| `SS` | Segment | \*\*Stack Segment:\*\* defines the segment selector for stack operations. |

| `ES` | Segment | \*\*Extra Segment:\*\* auxiliary segment selector used historically for string operations. |



\*\*How `RIP` changes during execution:\*\* As each instruction executes, the CPU automatically increments `RIP` by the byte length of that instruction so it points to the next instruction in memory. In SASM, `RIP` advanced sequentially across breakpoints from `0x401514 <main+52>` (`\[BP 1]`) to `0x40151c <main+60>` (`\[BP 3]`), `0x401522 <main+66>` (`\[BP 4]`), and up to `0x4015fc <main+284>` (`\[BP 9]`).



\### Register Verification Screenshots (SASM)



\*\*1. Initial 64-bit load (`RAX = 0x123456789ABCDEF0`, `RIP = 0x401514`, `RSP = 0x60fe58`):\*\*

!\[Initial Register State](docs/screenshots/reg\_initial.png)



\*\*2. After modifying `AL` (`0x55`) and `AX` (`0x1122`) — upper 48 bits preserved (`RAX = 0x123456789ABC1122`):\*\*

!\[After AX Modification](docs/screenshots/reg\_after\_ax.png)



\*\*3. After modifying `EAX` (`0xAABBCCDD`) — upper 32 bits automatically cleared (`RAX = 0x00000000AABBCCDD`):\*\*

!\[After EAX Modification](docs/screenshots/reg\_after\_eax.png)



\---



\## C. Addressing Modes



\### Register and Immediate Addressing

\- `mov rax, rbx` — \*\*Register addressing\*\*: Destination is `RAX`, source is `RBX`. Both operands reside inside CPU registers.

\- `mov rcx, 100` — \*\*Immediate addressing\*\*: Destination is `RCX`, source is the constant `100`.

\- `mov rdx, 0x1234` — \*\*Immediate addressing\*\*: Destination is `RDX`, source is the hexadecimal constant `0x1234`.



\*\*Difference:\*\* A \*\*register operand\*\* reads or writes data stored inside a CPU register, whereas an \*\*immediate operand\*\* is a literal constant encoded directly inside the machine instruction itself and can only be used as a source, never as a destination.



\### Memory Addressing Modes and Effective Address Calculation

For the 64-bit integer array `numbers dq 10, 20, 30, 40, 50` (base address observed in `RBX = 0x40302b`), each element occupies \*\*8 bytes\*\*. x86-64 calculates memory addresses using the general formula:



$$\\text{Effective Address} = \\text{Base} + (\\text{Index} \\times \\text{Scale}) + \\text{Displacement}$$



\- \*\*Base:\*\* a register holding the starting address of the array (`RBX`, loaded via `lea rbx, \[numbers]`).

\- \*\*Index:\*\* a register holding the element position (`RCX`).

\- \*\*Scale:\*\* element size multiplier (`1`, `2`, `4`, or `8`; here `8` because each `dq` element is 8 bytes).

\- \*\*Displacement:\*\* a fixed constant byte offset added to the address (e.g., `+8` for element 1, `+32` for element 4).



| Addressing Mode | Instruction | Effective Address Formula | Target Element | Stored Variable | Result |

| :--- | :--- | :--- | :---: | :--- | :---: |

| Direct Memory | `mov rax, qword \[numbers]` | `numbers` (`0x40302b`) | `numbers\[0]` | `direct\_val` | `10` |

| Register Indirect | `mov rax, qword \[rbx]` | `RBX` (`0x40302b`) | `numbers\[0]` | `indirect\_val` | `10` |

| Based-Indexed | `mov rax, qword \[rbx + rcx\*8]` (`rcx=2`) | `0x40302b + 2\*8` (`+16`) | `numbers\[2]` | `indexed\_val` | `30` |

| Displacement | `mov rax, qword \[rbx + 8]` | `0x40302b + 8` | `numbers\[1]` | `disp\_elem1` | `20` |

| Base + Index\*Scale + Disp | `mov rax, qword \[rbx + rcx\*8 + 8]` (`rcx=1`) | `0x40302b + 1\*8 + 8` (`+16`) | `numbers\[2]` | `disp\_elem2` | `30` |

| Displacement | `mov rax, qword \[rbx + 32]` | `0x40302b + 32` | `numbers\[4]` | `disp\_elem4` | `50` |



\### Addressing Verification Screenshot (SASM)

!\[Memory Addressing Results](docs/screenshots/addressing\_memory.png)



\---



\## D. Processor Flags



Arithmetic instructions update individual condition bits inside the `RFLAGS` (`eflags`) register:

\- \*\*Zero Flag (`ZF`):\*\* set to `1` when the arithmetic result equals `0`.

\- \*\*Carry Flag (`CF`):\*\* set to `1` when an unsigned addition generates a carry out of the most significant bit, or when an unsigned subtraction requires a borrow.

\- \*\*Sign Flag (`SF`):\*\* mirrors the most significant bit (MSB) of the result (`1` if negative in two's complement, `0` if non-negative).

\- \*\*Overflow Flag (`OF`):\*\* set to `1` when a signed arithmetic operation produces a result outside the representable signed range for that bit width.



\### Flag Experiments Summary



| Operation | Width | Result (Hex) | `eflags` (SASM) | ZF | CF | SF | OF |

| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :---: |

| `25 - 25` | 64-bit (`RAX`) | `0x0` (`0`) | `0x246 \[ PF ZF IF ]` | `1` | `0` | `0` | `0` |

| `3 - 5` | 16-bit (`AX`) | `0xFFFE` (`-2` signed / `65534` unsigned) | `0x293 \[ CF AF SF IF ]` | `0` | `1` | `1` | `0` |

| `127 + 1` | 8-bit (`AL`) | `0x80` (`-128` signed / `128` unsigned) | `0xa92 \[ AF SF IF OF ]` | `0` | `0` | `1` | `1` |



\### Flag Analysis

\- \*\*Part A (`25 - 25`):\*\* Every bit of `RAX` becomes `0`, so `ZF = 1`. There is no borrow, no negative MSB, and no signed overflow (`CF = 0`, `SF = 0`, `OF = 0`).

\- \*\*Part B \& C (`3 - 5` in 16-bit `AX`):\*\* In unsigned arithmetic, subtracting `5` from `3` requires a borrow from beyond bit 15, setting `CF = 1`. The 16-bit result is `0xFFFE` (`1111 1111 1111 1110₂`); because its MSB (bit 15) is `1`, `SF = 1`. In signed arithmetic, `3 - 5 = -2` fits cleanly within `\[-32768, 32767]`, so `OF = 0`.

\- \*\*Part D (`127 + 1` in 8-bit `AL`):\*\* The maximum positive 8-bit signed integer is `+127` (`0x7F = 01111111₂`). Adding `1` produces `0x80` (`10000000₂`), which flips the sign bit from `0` to `1` and wraps around to `-128` in signed two's complement—triggering `OF = 1` and `SF = 1`. Because `128` still fits inside the unsigned 8-bit range `\[0, 255]`, no unsigned carry occurs (`CF = 0`).

\- \*\*Signed Overflow (`OF`) vs. Unsigned Carry (`CF`):\*\* `CF` detects when an \*\*unsigned\*\* value exceeds `\[0, 2ⁿ - 1]` or borrows below `0`, while `OF` detects when a \*\*signed\*\* value crosses the sign boundary outside `\[-2ⁿ⁻¹, 2ⁿ⁻¹ - 1]`.



\### Processor Flag Screenshots (SASM)



\*\*1. Zero Flag (`25 - 25 = 0` → `ZF = 1`):\*\*

!\[Zero Flag](docs/screenshots/flags\_zf.png)



\*\*2. Carry and Sign Flags (`3 - 5 = 0xFFFE` → `CF = 1`, `SF = 1`):\*\*

!\[Carry and Sign Flags](docs/screenshots/flags\_cf\_sf.png)



\*\*3. Overflow and Sign Flags (`127 + 1 = 0x80` → `SF = 1`, `OF = 1`):\*\*

!\[Overflow Flag](docs/screenshots/flags\_of.png)



\---



\## E. Bitwise Operations



Bitwise instructions operate independently on each bit position of 8-bit operands (`bit\_a = 0x3C = 00111100₂`, `bit\_b = 0x0F = 00001111₂`):



| Operation | Operand A (Hex / Binary) | Operand B (Hex / Binary) | Result (Hex) | Result (8-bit Binary) |

| :---: | :---: | :---: | :---: | :---: |

| `AND` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x0C` | `00001100` |

| `OR` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x3F` | `00111111` |

| `XOR` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x33` | `00110011` |

| `NOT` | `0x3C` (`00111100`) | — | `0xC3` | `11000011` |



\### Operation Details

\- \*\*`AND` (`0x0C`):\*\* Outputs `1` only where \*\*both\*\* corresponding bits are `1`. Only bits 2 and 3 remain set (`00001100₂`), making `AND` ideal for masking and clearing bits.

\- \*\*`OR` (`0x3F`):\*\* Outputs `1` where \*\*at least one\*\* corresponding bit is `1`. Bits 0 through 5 are set (`00111111₂`), making `OR` useful for turning specific flag bits on.

\- \*\*`XOR` (`0x33`):\*\* Outputs `1` only where the two bits \*\*differ\*\*. Bits 0, 1, 4, and 5 differ between `0x3C` and `0x0F`, giving `00110011₂`; `XOR` is widely used for toggling bits and zeroing registers (`xor rax, rax`).

\- \*\*`NOT` (`0xC3`):\*\* Unary one's complement that flips every `0` to `1` and every `1` to `0` (`00111100₂` → `11000011₂`).

\- \*\*Why `NOT` does not modify processor flags:\*\* By x86 architecture specification, `NOT` leaves `RFLAGS` completely untouched (unlike `AND`, `OR`, and `XOR`, which update `ZF`/`SF`/`PF` and clear `CF`/`OF`). This allows programs to invert bit masks between conditional operations without overwriting flags set by a prior comparison or arithmetic instruction—verified in SASM where `eflags` remained `0x246 \[ PF ZF IF ]` from the preceding `xor rax, rax`.



\### Bitwise Operations Screenshot (SASM)

!\[Bitwise Operations Results](docs/screenshots/bitwise\_results.png)



\---



\## F. Instructions to Compile and Run



1\. Open \*\*SASM (SimpleASM)\*\*.

2\. Go to \*\*Settings → Build\*\* and verify:

&#x20;  - \*\*Assembler:\*\* `NASM`

&#x20;  - \*\*Mode:\*\* `x64`

3\. Open the source file `src/register\_analyzer.asm`.

4\. Assemble and link with \*\*Build → Build this\*\* (`Ctrl+F9`).

5\. Place breakpoints on the labeled `nop` lines (`\[BP 1]` through `\[BP 9]`).

6\. Launch debugging via \*\*Debug → Debug\*\* (`F5`), open \*\*Debug → Show registers\*\* and \*\*Debug → Show memory\*\*, and press `F5` to step through each checkpoint and inspect `RAX`, `RIP`, `RSP`, `eflags`, and the `.bss` variables.



\---



\## G. Reflection



Completing this assignment gave me a clear, hands-on view of how the x86-64 CPU actually manages registers, memory addresses, status flags, and individual bits during execution. Watching `RAX` change in SASM as I wrote to `AL`, `AX`, and `EAX` made partial register behavior immediately concrete—especially seeing upper bits stay intact on 8-bit and 16-bit writes while a 32-bit write to `EAX` automatically zeroed the upper half of `RAX`. Working through the array `numbers` also showed how high-level indexing like `numbers\[i]` translates directly into hardware address math (`base + index \* scale + displacement`), where every 64-bit element requires scaling the index by 8 bytes.



Tracing `RFLAGS` right after each arithmetic instruction highlighted why processor flags are essential for control flow: the CPU performs the same binary addition or subtraction regardless of signedness, and flags like `ZF`, `CF`, `SF`, and `OF` are what tell subsequent instructions whether a result was zero, borrowed, negative, or overflowed. Implementing `AND`, `OR`, `XOR`, and `NOT` also reinforced how bitwise logic powers real-world tasks like bitmasking, toggling hardware flags, permission checks, and fast register clearing. The main challenges were placing breakpoints immediately after each arithmetic instruction so later commands would not overwrite `RFLAGS`, remembering to use `LEA` instead of `MOV` to obtain the array's base address, and configuring the right element widths (`qword` vs. `byte`) in the SASM memory inspector.

