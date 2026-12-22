default rel

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    numbers     dq 10, 20, 30, 40, 50

    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    direct_val      resq 1
    indirect_val    resq 1
    indexed_val     resq 1
    disp_elem1      resq 1
    disp_elem2      resq 1
    disp_elem4      resq 1

    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
    global main

main:
    push rbp
    mov  rbp, rsp
    push rbx

    ; Part 1: Register operations and partial writes
    mov rax, qword [value_a]
    mov rbx, qword [value_b]
    mov rcx, qword [value_c]
    mov al,  byte  [byte_data]
    xor rdx, rdx
    mov dx,  word  [word_data]

    mov rax, 0x123456789ABCDEF0
    mov al,  0x55                   ; changes lowest 8 bits
    mov ax,  0x1122                 ; changes lowest 16 bits
    mov eax, 0xAABBCCDD             ; clears upper 32 bits of RAX

    ; Part 2: Addressing modes
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    mov rax, qword [numbers]        ; direct
    mov [direct_val], rax

    lea rbx, [numbers]              ; base address of array
    mov rax, qword [rbx]            ; register indirect
    mov [indirect_val], rax

    mov rcx, 2
    mov rax, qword [rbx + rcx*8]    ; based-indexed (numbers[2])
    mov [indexed_val], rax

    mov rax, qword [rbx + 8]        ; displacement (numbers[1])
    mov [disp_elem1], rax

    mov rcx, 1
    mov rax, qword [rbx + rcx*8 + 8] ; indexed + displacement (numbers[2])
    mov [disp_elem2], rax

    mov rax, qword [rbx + 32]       ; displacement (numbers[4])
    mov [disp_elem4], rax

    ; Part 3: Processor flags (ZF, CF, SF, OF)
    mov rax, 25
    sub rax, 25                     ; ZF = 1

    xor rax, rax
    mov ax, 3
    sub ax, 5                       ; CF = 1, SF = 1

    xor rax, rax
    mov al, 127
    add al, 1                       ; SF = 1, OF = 1

    ; Part 4: Bitwise operations
    xor rax, rax
    mov al, byte [bit_a]
    and al, byte [bit_b]
    mov [and_result], al

    xor rax, rax
    mov al, byte [bit_a]
    or  al, byte [bit_b]
    mov [or_result], al

    xor rax, rax
    mov al, byte [bit_a]
    xor al, byte [bit_b]
    mov [xor_result], al

    xor rax, rax
    mov al, byte [bit_a]
    not al                          ; does not change flags
    mov [not_result], al

    pop  rbx
    xor  rax, rax
    pop  rbp
    ret