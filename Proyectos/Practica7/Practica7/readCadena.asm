.386
.model flat, stdcall
.stack 4096
option casemap:none

includelib kernel32.lib
GetStdHandle PROTO STDCALL :DWORD
ReadConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

STD_INPUT_HANDLE equ -10

; Exportar la función para que otros archivos la puedan usar
PUBLIC LeerCadena

.data
    leidos    dd 0
    charTemp  db 0           ; Variable de 1 byte para drenar caracteres sobrantes

.code

; ==============================================================================
; Función: LeerCadena
; Descripción: Lee hasta 30 caracteres, corta el excedente y limpia la consola.
; ==============================================================================
LeerCadena PROC STDCALL, pBuffer:DWORD
    LOCAL hStdIn:DWORD
    
    push EAX
    push ECX
    push EDX

    push STD_INPUT_HANDLE
    call GetStdHandle
    mov hStdIn, eax

    ; 1. Leer hasta 100 caracteres como máximo
    push 0                  
    push offset leidos 
    push 10                 ; Límite estricto de letras
    push pBuffer            
    push hStdIn             
    call ReadConsoleA
    
    mov eax, leidos         ; EAX = cantidad real de bytes leídos
    cmp eax, 0
    je fin_funcion

    mov edx, pBuffer

    ; 2. Verificar si se leyeron al menos 2 bytes para evaluar el CRLF (\r\n)
    cmp eax, 2
    jl no_crlf

    ; Apuntar al penúltimo byte para buscar el retorno de carro
    push edx
    add edx, eax
    sub edx, 2

    cmp byte ptr [edx], 0Dh
    jne restaurar_edx
    cmp byte ptr [edx+1], 0Ah
    jne restaurar_edx

    ; Si el usuario presionó Enter dentro de los 30 caracteres, cortamos ahí poniendo el 0
    mov byte ptr [edx], 0
    pop edx
    jmp fin_funcion

restaurar_edx:
    pop edx

no_crlf:
    ; 3. Si no encontró CRLF, significa que llenó los 30 caracteres exactos o se pasó (Oversize)
    mov edx, pBuffer
    add edx, eax
    mov byte ptr [edx], 0   ; Asegurar el terminador nulo al límite de 30

    ; Comprobar si el último carácter leído fue justo un salto de línea (0Ah)
    movzx ecx, byte ptr [edx - 1]
    cmp cl, 0Ah
    je fin_funcion          ; Si terminó justo con el Enter, no hay que drenar nada

    ; 4. ¡Drenaje obligatorio! Si escribió más de 30 caracteres, consumimos y borramos 
    ; todo el sobrante del búfer de la consola hasta hallar el siguiente Enter (0Ah).
_vaciar_buffer:
    push 0
    push offset leidos
    push 1                  ; Leer de 1 en 1 byte
    push offset charTemp
    push hStdIn
    call ReadConsoleA

    cmp eax, 0              ; Si ocurre un error de lectura, salir
    je fin_funcion

    cmp byte ptr [charTemp], 0Ah ; ¿Llegamos al final de la línea escrita?
    jne _vaciar_buffer           ; Si no, seguir descartando el texto restante

fin_funcion:
    pop edx
    pop ecx
    pop eax
    ret
LeerCadena ENDP

END