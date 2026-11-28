.386
.model flat, c
.stack 4096
option casemap:none

includelib kernel32.lib
GetStdHandle PROTO STDCALL :DWORD
WriteConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

STD_OUTPUT_HANDLE equ -11

PUBLIC ImprimirNumero

.data
    bufferTemp db 32 dup(0)
    rwCount    dd 0

.code

; ==============================================================================
; void ImprimirNumero(int valor)
; ==============================================================================
ImprimirNumero PROC uses eax ebx ecx edx, valor:SDWORD
    LOCAL hStdOutLoc:DWORD

    push STD_OUTPUT_HANDLE
    call GetStdHandle
    mov hStdOutLoc, eax

    mov eax, valor
    cmp eax, 0
    jge _es_positivo

    push eax
    mov byte ptr [bufferTemp], '-'
    push 0
    push offset rwCount
    push 1
    push offset bufferTemp
    push hStdOutLoc
    call WriteConsoleA
    pop eax
    neg eax

_es_positivo:
    mov ebx, 10
    xor ecx, ecx

_loop_dividir:
    xor edx, edx
    div ebx
    add dl, '0'
    push dx
    inc ecx
    test eax, eax
    jnz _loop_dividir

_loop_imprimir:
    pop dx
    mov byte ptr [bufferTemp], dl
    push ecx

    push 0
    push offset rwCount
    push 1
    push offset bufferTemp
    push hStdOutLoc
    call WriteConsoleA

    pop ecx
    dec ecx
    cmp ecx, 0
    jg _loop_imprimir

    ret
ImprimirNumero ENDP

END