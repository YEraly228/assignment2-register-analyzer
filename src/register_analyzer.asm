default rel

section .data
    ; Part 1A: General-purpose test data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; Part 2B: Array of five 64-bit integers (8 bytes each)
    numbers     dq 10, 20, 30, 40, 50

    ; Part 4: Bitwise operands (8-bit)
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    ; Stored register snapshots
    out_byte_data   resb 1
    out_word_data   resw 1
    out_rax_after_al  resq 1
    out_rax_after_ax  resq 1
    out_rax_after_eax resq 1

    ; Addressing mode results
    addr_direct     resq 1
    addr_indirect   resq 1
    addr_indexed    resq 1
    addr_elem1      resq 1
    addr_elem2      resq 1
    addr_elem4      resq 1

    ; Flag experiment results
    flag_zf_res     resq 1
    flag_cf_sf_res  resw 1
    flag_of_res     resb 1

    ; Bitwise results
    res_and         resb 1
    res_or          resb 1
    res_xor         resb 1
    res_not         resb 1

section .text
    global main

main:
    push rbp
    mov rbp, rsp

    ; =========================================================
    ; 1A. Task 1: Register Assignment
    ; =========================================================
    mov rax, [value_a]          ; RAX = 100
    mov rbx, [value_b]          ; RBX = 250
    mov rcx, [value_c]          ; RCX = 500
    mov al, [byte_data]         ; AL  = 0x3A (zeroes/keeps per assignment)
    mov dx, [word_data]         ; DX  = 0x1234
    mov [out_byte_data], al
    mov [out_word_data], dx

    ; =========================================================
    ; 1A. Task 2: Register Relationships (RAX / EAX / AX / AH / AL)
    ; =========================================================
    mov rax, 0x123456789ABCDEF0 ; Breakpoint 1: inspect RAX, EAX, AX, AH, AL
    mov al, 0x55                ; Modifies AL only; upper bits of RAX stay
    mov [out_rax_after_al], rax ; Breakpoint 2

    mov ax, 0x1122              ; Modifies AX (AL=0x22, AH=0x11); upper 48 stay
    mov [out_rax_after_ax], rax ; Breakpoint 3

    mov eax, 0xAABBCCDD         ; Writing 32-bit EAX zero-extends upper 32 bits of RAX
    mov [out_rax_after_eax], rax; Breakpoint 4

    ; =========================================================
    ; 2A. Register and Immediate Addressing
    ; =========================================================
    mov rax, rbx                ; Register-to-register
    mov rcx, 100                ; Immediate decimal
    mov rdx, 0x1234             ; Immediate hex

    ; =========================================================
    ; 2B. Memory Addressing Modes
    ; =========================================================
    ; Task 1: Direct
    mov rax, [numbers]
    mov [addr_direct], rax

    ; Task 2: Register indirect via LEA
    lea rbx, [numbers]
    mov rax, [rbx]
    mov [addr_indirect], rax

    ; Task 3: Based-indexed (base + index * scale)
    mov rcx, 2
    mov rax, [rbx + rcx*8]      ; numbers[2] = 30
    mov [addr_indexed], rax

    ; Task 4: Displacement + indexed (numbers[1], numbers[2], numbers[4])
    mov rcx, 1
    mov rax, [numbers + rcx*8]  ; 20
    mov [addr_elem1], rax

    mov rcx, 2
    mov rax, [numbers + rcx*8]  ; 30
    mov [addr_elem2], rax

    mov rcx, 4
    mov rax, [numbers + rcx*8]  ; 50
    mov [addr_elem4], rax

    ; =========================================================
    ; 3. Processor Flags (set breakpoints right after each op)
    ; =========================================================
    ; Part A: ZF (25 - 25 = 0 -> ZF=1, CF=0, SF=0, OF=0)
    mov rax, 25
    sub rax, 25
    mov [flag_zf_res], rax

    ; Parts B & C: CF and SF (3 - 5 in 16-bit AX = 0xFFFE -> CF=1, SF=1)
    mov ax, 3
    sub ax, 5
    mov [flag_cf_sf_res], ax

    ; Part D: OF (127 + 1 in 8-bit AL = 0x80 -> OF=1, SF=1, CF=0)
    mov al, 127
    add al, 1
    mov [flag_of_res], al

    ; =========================================================
    ; 4. Bitwise Operations (8-bit AL)
    ; =========================================================
    mov al, [bit_a]
    and al, [bit_b]             ; 0x3C & 0x0F = 0x0C
    mov [res_and], al

    mov al, [bit_a]
    or al, [bit_b]              ; 0x3C | 0x0F = 0x3F
    mov [res_or], al

    mov al, [bit_a]
    xor al, [bit_b]             ; 0x3C ^ 0x0F = 0x33
    mov [res_xor], al

    mov al, [bit_a]
    not al                      ; ~0x3C = 0xC3 (does not modify flags)
    mov [res_not], al

    xor eax, eax
    pop rbp
    ret