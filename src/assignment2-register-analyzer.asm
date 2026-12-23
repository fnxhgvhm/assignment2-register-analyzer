%include "io64.inc"

section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234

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
    mov bh, 0x11
    mov bl, 0x22
    mov rcx, 0x123456789ABCDEF0
    mov cx, 0x3344                  ; bits 0-15 of rcx
    mov rdx, 0x123456789ABCDEF0
    mov edx, 0x55667788             ; upper half of rdx becomes 0
    nop                             ; BREAKPOINT 7: rbx, rcx, rdx

    pop rbx
    xor rax, rax                    ; return 0
    ret
