.386
.model flat, c
.stack 4096
option casemap:none

includelib kernel32.lib
GetStdHandle PROTO STDCALL :DWORD
ReadConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

STD_INPUT_HANDLE equ -10

PUBLIC LeerNumero

.data
    inputBuffer db 32 dup(0)
    rwCount     dd 0
    charTemp    db 0

.code

; ==============================================================================
; int LeerNumero(void) -> retorna entero de 32 bits con signo en EAX
; ==============================================================================
LeerNumero PROC uses ebx ecx edx esi
    LOCAL hStdInLoc:DWORD

    push STD_INPUT_HANDLE
    call GetStdHandle
    mov hStdInLoc, eax

    push 0
    push offset rwCount
    push 15
    push offset inputBuffer
    push hStdInLoc
    call ReadConsoleA

    mov ecx, rwCount
    cmp ecx, 0
    je _fin_lectura

    cmp ecx, 2
    jl _no_crlf

    mov edx, offset inputBuffer
    add edx, ecx
    sub edx, 2

    cmp byte ptr [edx], 0Dh
    jne _no_crlf
    cmp byte ptr [edx+1], 0Ah
    jne _no_crlf

    mov byte ptr [edx], 0
    jmp _iniciar_conversion

_no_crlf:
    mov edx, offset inputBuffer
    add edx, ecx
    mov byte ptr [edx], 0

    movzx eax, byte ptr [inputBuffer + ecx - 1]
    cmp al, 0Ah
    je _iniciar_conversion

_vaciar_buffer:
    push 0
    push offset rwCount
    push 1
    push offset charTemp
    push hStdInLoc
    call ReadConsoleA

    cmp eax, 0
    je _iniciar_conversion
    cmp byte ptr [charTemp], 0Ah
    jne _vaciar_buffer

_iniciar_conversion:
    xor eax, eax
    xor ecx, ecx
    mov ebx, 10
    mov esi, 1

    cmp byte ptr [inputBuffer], '-'
    jne _ciclo
    mov esi, -1
    inc ecx

_ciclo:
    movzx edx, byte ptr [inputBuffer + ecx]
    cmp dl, 0
    je _fin_conversion

    cmp dl, '0'
    jl _siguiente_char
    cmp dl, '9'
    jg _siguiente_char

    sub dl, '0'
    push edx
    mul ebx
    pop edx
    add eax, edx

_siguiente_char:
    inc ecx
    jmp _ciclo

_fin_conversion:
    imul eax, esi

_fin_lectura:
    ret
LeerNumero ENDP

END