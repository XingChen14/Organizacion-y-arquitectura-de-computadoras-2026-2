.386
.model flat, c
.stack 4096
option casemap:none

includelib kernel32.lib
GetStdHandle PROTO STDCALL :DWORD
WriteConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

STD_OUTPUT_HANDLE equ -11

PUBLIC ImprimirCadena

.code

; ==============================================================================
; void ImprimirCadena(const char* pCadena)
; ==============================================================================
ImprimirCadena PROC uses esi ecx, pCadena:PTR BYTE
    LOCAL caracteresEscritos:DWORD
    LOCAL hStdOut:DWORD

    push STD_OUTPUT_HANDLE
    call GetStdHandle
    mov hStdOut, eax

    mov esi, pCadena
    test esi, esi
    jz _salir

    xor ecx, ecx
_loop_calcular_longitud:
    mov al, byte ptr [esi]
    cmp al, 0
    je _fin_loop
    inc ecx
    inc esi
    jmp _loop_calcular_longitud

_fin_loop:
    cmp ecx, 0
    je _salir

    lea eax, caracteresEscritos
    push 0
    push eax
    push ecx
    push pCadena
    push hStdOut
    call WriteConsoleA

_salir:
    ret
ImprimirCadena ENDP

END