default rel

section .data
    ; Part 1: Register Operations
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; Part 2: Memory Addressing Array (5 x 8-byte integers)
    numbers     dq 10, 20, 30, 40, 50

    ; Part 4: Bitwise Operations
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    ; Part 2: Retrieved array elements
    direct_val      resq 1
    indirect_val    resq 1
    indexed_val     resq 1
    disp_elem1      resq 1
    disp_elem2      resq 1
    disp_elem4      resq 1

    ; Part 4: Bitwise results (1 byte each)
    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
    global main

main:
    push rbp
    mov  rbp, rsp
    push rbx                        ; Save callee-saved RBX

    ; ==========================================================
    ; 1. REGISTER OPERATIONS AND ORGANIZATION
    ; ==========================================================
    ; Task 1: Register Assignment
    mov rax, qword [value_a]        ; RAX = 100
    mov rbx, qword [value_b]        ; RBX = 250
    mov rcx, qword [value_c]        ; RCX = 500
    mov al,  byte  [byte_data]      ; AL  = 0x3A
    xor rdx, rdx
    mov dx,  word  [word_data]      ; DX  = 0x1234

    ; Task 2: Register Relationships (RAX / EAX / AX / AH / AL)
    mov rax, 0x123456789ABCDEF0     ; Initial 64-bit value
    nop                             ; [BP 1] -> reg_initial.png (RAX = 0x123456789ABCDEF0)

    mov al, 0x55                    ; Modify AL (lowest 8 bits)
    nop                             ; [BP 2] -> check RAX = 0x123456789ABCDE55

    mov ax, 0x1122                  ; Modify AX (lowest 16 bits)
    nop                             ; [BP 3] -> reg_after_ax.png (RAX = 0x123456789ABC1122)

    mov eax, 0xAABBCCDD             ; Modify EAX (clears upper 32 bits of RAX!)
        nop                             ; [BP 4] -> reg_after_eax.png (RAX = 0x00000000AABBCCDD)

    ; ==========================================================
    ; 2. ADDRESSING MODES
    ; ==========================================================
    ; Part A: Register and Immediate Addressing
    mov rax, rbx                    ; Register addressing (RAX = 250)
    mov rcx, 100                    ; Immediate addressing (RCX = 100)
    mov rdx, 0x1234                 ; Immediate addressing (RDX = 0x1234)

    ; Part B: Memory Addressing
    ; Task 1: Direct Memory Addressing -> numbers[0] = 10
    mov rax, qword [numbers]
    mov [direct_val], rax

    ; Task 2: Register Indirect Addressing -> numbers[0] = 10
    lea rbx, [numbers]              ; Load base address of numbers into RBX
    mov rax, qword [rbx]
    mov [indirect_val], rax

    ; Task 3: Based-Indexed Addressing -> numbers[2] = 30
    lea rbx, [numbers]
    mov rcx, 2
    mov rax, qword [rbx + rcx*8]    ; Base + Index * Scale (2 * 8 = 16 bytes)
    mov [indexed_val], rax

    ; Task 4: Displacement and Indexed Addressing
    ; numbers[1] = 20 (base + displacement 8)
    mov rax, qword [rbx + 8]
    mov [disp_elem1], rax

    ; numbers[2] = 30 (base + index*scale + displacement: 1*8 + 8 = 16)
    mov rcx, 1
    mov rax, qword [rbx + rcx*8 + 8]
    mov [disp_elem2], rax

    ; numbers[4] = 50 (base + displacement 32)
    mov rax, qword [rbx + 32]
    mov [disp_elem4], rax
    nop                             ; [BP 5] -> addressing_memory.png

    ; ==========================================================
    ; 3. PROCESSOR FLAGS (ZF, CF, SF, OF)
    ; ==========================================================
    ; Part A: Zero Flag (25 - 25 = 0 -> ZF=1)
    mov rax, 25
    sub rax, 25
    nop                             ; [BP 6] -> flags_zf.png

    ; Part B & C: Carry Flag & Sign Flag (3 - 5 = 0xFFFE -> CF=1, SF=1)
    xor rax, rax
    mov ax, 3
    sub ax, 5
    nop                             ; [BP 7] -> flags_cf_sf.png

    ; Part D: Overflow Flag (127 + 1 = 0x80 -> SF=1, OF=1)
    xor rax, rax
    mov al, 127
    add al, 1
    nop                             ; [BP 8] -> flags_of.png

    ; ==========================================================
    ; 4. BITWISE OPERATIONS (bit_a = 0x3C, bit_b = 0x0F)
    ; ==========================================================
    ; Part A: AND -> 0x0C
    xor rax, rax
    mov al, byte [bit_a]
    and al, byte [bit_b]
    mov [and_result], al

    ; Part B: OR -> 0x3F
    xor rax, rax
    mov al, byte [bit_a]
    or  al, byte [bit_b]
    mov [or_result], al

    ; Part C: XOR -> 0x33
    xor rax, rax
    mov al, byte [bit_a]
    xor al, byte [bit_b]
    mov [xor_result], al

    ; Part D: NOT -> 0xC3 (does not modify flags)
    xor rax, rax
    mov al, byte [bit_a]
    not al
    mov [not_result], al
    nop                             ; [BP 9] -> bitwise_results.png

    ; Clean exit (return 0)
    pop  rbx
    xor  rax, rax
    pop  rbp
    ret