%include "io64.inc"

section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234

    ; Part 2
    numbers        dq 10, 20, 30, 40, 50
    direct_value   dq 0
    indirect_value dq 0
    indexed_value  dq 0
    element1       dq 0
    element2       dq 0
    element4       dq 0
    
    ; Part 4
    bit_a      db 0x3C
    bit_b      db 0x0F
    and_result db 0
    or_result  db 0
    xor_result db 0
    not_result db 0

section .text
global main

main:
    mov rbp, rsp                    ; for correct debugging in SASM
    push rbx                        ; rbx must be restored before ret

    ; Part 1
    mov rax, [value_a]              ; rax = 100
    mov rbx, [value_b]              ; rbx = 250
    mov rcx, [value_c]              ; rcx = 500
    nop                             ; BREAKPOINT 1
    mov al, [byte_data]
    mov dx, [word_data]
    nop                             ; BREAKPOINT 2

    ; RAX experiment
    mov rax, 0x123456789ABCDEF0
    nop                             ; BREAKPOINT 3: initial RAX
    mov al, 0x55
    nop                             ; BREAKPOINT 4: after AL
    mov ax, 0x1122
    nop                             ; BREAKPOINT 5: after AX
    mov eax, 0xAABBCCDD             ; writing EAX clears upper 32 bits of RAX
    nop                             ; BREAKPOINT 6: after EAX

    ; Other registers
    mov rbx, 0x123456789ABCDEF0
    mov bh, 0x11                    ; bits 8-15 of rbx
    mov bl, 0x22                    ; bits 0-7 of rbx
    mov rcx, 0x123456789ABCDEF0
    mov cx, 0x3344                  ; bits 0-15 of rcx
    mov rdx, 0x123456789ABCDEF0
    mov edx, 0x55667788             ; upper half of rdx becomes 0
    nop                             ; BREAKPOINT 7: rbx, rcx, rdx

    ; Part 2: register and immediate addressing
    mov rax, rbx                    ; register: source is rbx
    mov rcx, 100                    ; immediate: value is inside the instruction
    mov rdx, 0x1234
    nop                             ; BREAKPOINT 8

    ; Direct addressing
    mov rax, [numbers]
    mov [direct_value], rax

    ; Register-indirect addressing
    lea rbx, [numbers]              ; lea loads the address
    mov rax, [rbx]
    mov [indirect_value], rax
    nop                             ; BREAKPOINT 9

    ; Based-indexed addressing
    mov rcx, 2
    mov rax, [rbx + rcx*8]          ; numbers[2]
    mov [indexed_value], rax
    nop                             ; BREAKPOINT 10

    ; Displacement and indexed addressing
    mov rax, [rbx + 8]              ; numbers[1]
    mov [element1], rax
    mov rax, [rbx + rcx*8]          ; numbers[2]
    mov [element2], rax
    mov rax, [rbx + rcx*8 + 16]     ; numbers[4]
    mov [element4], rax
    nop                             ; BREAKPOINT 11

    ; Part 3: processor flags
    mov rax, 25
    sub rax, 25                     ; 25 - 25 = 0, sets ZF
    nop                             ; BREAKPOINT 12

    mov ax, 3
    sub ax, 5                       ; needs a borrow: sets CF and SF
    nop                             ; BREAKPOINT 13

    mov al, 127
    add al, 1                       ; 127 is the signed maximum: sets OF and SF
    nop                             ; BREAKPOINT 14
    
    ; Part 4: bitwise operations
    mov al, [bit_a]
    and al, [bit_b]                 ; keeps bits set in both values
    mov [and_result], al
    nop                             ; BREAKPOINT 15

    mov al, [bit_a]
    or al, [bit_b]                  ; keeps bits set in either value
    mov [or_result], al
    nop                             ; BREAKPOINT 16

    mov al, [bit_a]
    xor al, [bit_b]                 ; keeps bits that are different
    mov [xor_result], al
    nop                             ; BREAKPOINT 17

    mov al, [bit_a]
    not al                          ; inverts every bit, flags do not change
    mov [not_result], al
    nop                             ; BREAKPOINT 18
    pop rbx
    xor rax, rax                    ; return 0
    ret
