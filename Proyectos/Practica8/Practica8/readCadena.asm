.386
.model flat, c
.stack 4096
option casemap:none

includelib kernel32.lib
GetStdHandle PROTO STDCALL :DWORD
ReadConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

STD_INPUT_HANDLE equ -10

PUBLIC LeerCadena

.data
    leidos   dd 0
    charTemp db 0

.code

; ==============================================================================
; void LeerCadena(char* pBuffer, int maxLen)
; Lee hasta (maxLen - 1) caracteres, elimina \r\n y drena excedente
; ==============================================================================
LeerCadena PROC uses eax ecx edx, pBuffer:PTR BYTE, maxLen:SDWORD
    LOCAL hStdIn:DWORD
    LOCAL limiteLectura:DWORD

    mov edx, pBuffer
    test edx, edx
    jz fin_funcion

    mov eax, maxLen
    cmp eax, 1
    jle solo_nulo
    dec eax
    mov limiteLectura, eax

    push STD_INPUT_HANDLE
    call GetStdHandle
    mov hStdIn, eax

    push 0
    push offset leidos
    push limiteLectura
    push pBuffer
    push hStdIn
    call ReadConsoleA

    mov eax, leidos
    cmp eax, 0
    je solo_nulo

    mov edx, pBuffer

    cmp eax, 2
    jl no_crlf

    push edx
    add edx, eax
    sub edx, 2

    cmp byte ptr [edx], 0Dh
    jne restaurar_edx
    cmp byte ptr [edx+1], 0Ah
    jne restaurar_edx

    mov byte ptr [edx], 0
    pop edx
    jmp fin_funcion

restaurar_edx:
    pop edx

no_crlf:
    mov edx, pBuffer
    add edx, eax
    mov byte ptr [edx], 0

    movzx ecx, byte ptr [edx - 1]
    cmp cl, 0Ah
    jne _vaciar_buffer
    mov byte ptr [edx - 1], 0
    jmp fin_funcion

_vaciar_buffer:
    push 0
    push offset leidos
    push 1
    push offset charTemp
    push hStdIn
    call ReadConsoleA

    cmp eax, 0
    je fin_funcion
    cmp byte ptr [charTemp], 0Ah
    jne _vaciar_buffer
    jmp fin_funcion

solo_nulo:
    mov edx, pBuffer
    mov byte ptr [edx], 0

fin_funcion:
    ret
LeerCadena ENDP

END