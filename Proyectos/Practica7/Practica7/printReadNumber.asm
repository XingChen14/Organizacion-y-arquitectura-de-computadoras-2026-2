.386
.model flat, stdcall
.stack 4096
option casemap:none

includelib kernel32.lib
GetStdHandle PROTO STDCALL :DWORD
WriteConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ReadConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

STD_INPUT_HANDLE  equ -10
STD_OUTPUT_HANDLE equ -11

; Exportar las funciones para que puedan ser utilizadas desde otros archivos
PUBLIC LeerNumero
PUBLIC ImprimirNumero

.data
    ; Búferes y variables internas compartidas para las conversiones
    bufferTemp  db 32 dup(0)
    inputBuffer db 32 dup(0)
    rwCount     dd 0
    charTemp  db 0

.code

; ==============================================================================
; Función: LeerNumero
; Descripción: Lee una cadena numérica desde la consola, procesa el signo negativo,
;              convierte los caracteres ASCII a un entero de 32 bits con signo 
;              y devuelve el resultado numérico directamente en el registro EAX.
; ==============================================================================
LeerNumero PROC STDCALL
    LOCAL hStdInLoc:DWORD
    ;LOCAL charTemp:BYTE     ; Variable auxiliar para drenar el sobrante

    push ecx
    push edx
    push ebx
    push esi

    ; 1. Obtener el manejador de la entrada estándar
    push STD_INPUT_HANDLE
    call GetStdHandle
    mov hStdInLoc, eax      ; Guardar el manejador localmente
    
    ; 2. Capturar el texto ingresado por el usuario usando un límite
    push 0
    push offset rwCount
    push 10                 ; Límite estricto de caracteres 
    push offset inputBuffer
    push hStdInLoc          ; Manejador de entrada
    call ReadConsoleA
    
    mov ecx, rwCount        ; ECX = cantidad real de bytes leídos
    cmp ecx, 0
    je _fin_lectura

    ; 3. Verificar si se leyeron al menos 2 bytes para evaluar el CRLF (\r\n)
    cmp ecx, 2
    jl _no_crlf

    ; Apuntar al penúltimo byte para buscar el retorno de carro
    mov edx, offset inputBuffer
    add edx, ecx
    sub edx, 2

    cmp byte ptr [edx], 0Dh
    jne _restaurar_edx
    cmp byte ptr [edx+1], 0Ah
    jne _restaurar_edx

    ; Si terminó en Enter dentro del límite, cortamos ahí poniendo el terminador nulo (0)
    mov byte ptr [edx], 0
    jmp _iniciar_conversion

_restaurar_edx:
_no_crlf:
    ; Si no encontró CRLF, significa que llenó los 10 caracteres exactos o se pasó (Oversize)
    mov edx, offset inputBuffer
    add edx, ecx
    mov byte ptr [edx], 0   ; Asegurar el terminador nulo al límite de 10

    ; Comprobar si el último carácter leído fue justo un salto de línea (0Ah)
    movzx eax, byte ptr [inputBuffer + ecx - 1]
    cmp al, 0Ah
    je _iniciar_conversion  ; Si dio justo con el Enter, no hay que drenar nada

    ; 4. ¡Drenaje obligatorio! Si escribió más de 10 caracteres, consumimos y borramos 
    ; todo el sobrante del búfer de la consola hasta hallar el siguiente Enter (0Ah).
_vaciar_buffer:
    push 0
    push offset rwCount
    push 1                  ; Leer de 1 en 1 byte
    push offset charTemp
    push hStdInLoc
    call ReadConsoleA

    cmp eax, 0              ; Si ocurre un error, salir
    je _iniciar_conversion

    cmp byte ptr [charTemp], 0Ah ; ¿Llegamos al final de la línea escrita?
    jne _vaciar_buffer           ; Si no, seguir descartando el texto restante

_iniciar_conversion:
    ; 5. Inicializar variables para la conversión de texto a entero
    xor eax, eax            ; EAX almacenará el resultado numérico acumulado
    xor ecx, ecx            ; ECX funcionará como índice del búfer
    mov ebx, 10             ; Base decimal 10 para las multiplicaciones
    
    mov esi, 1              ; ESI almacenará el signo (1 = positivo, -1 = negativo)
    cmp byte ptr [inputBuffer], '-' ; ¿El primer carácter es un signo menos?
    jne _ciclo              
    
    mov esi, -1             ; Marcar el número como negativo
    inc ecx                 ; Saltar el carácter '-' para iniciar la conversión de dígitos

_ciclo:
    ; Cargar el siguiente byte/carácter de la cadena de entrada
    movzx edx, byte ptr [inputBuffer + ecx]
    
    cmp dl, 0               ; ¿Llegamos al terminador nulo (fin de cadena)?
    je _fin_conversion

    sub dl, 48              ; Convertir de carácter ASCII a valor numérico (ej. '5' -> 5)
    
    ; Algoritmo de conversión: Acumulador = (Acumulador * 10) + Dígito actual
    push edx                ; Guardar el dígito actual en la pila
    mul ebx                 ; EAX = EAX * 10
    pop edx                 ; Recuperar el dígito en EDX
    add eax, edx            ; EAX = EAX + Dígito
    
    inc ecx                 ; Avanzar al siguiente carácter
    jmp _ciclo

_fin_conversion:
    ; Aplicar el signo correspondiente guardado en ESI (-1 o 1)
    imul eax, esi

_fin_lectura:
    ; Restaurar registros en orden inverso y retornar con el valor en EAX
    pop esi
    pop ebx
    pop edx
    pop ecx
    ret
LeerNumero ENDP


; ==============================================================================
; Función: ImprimirNumero
; Descripción: Toma un número entero de 32 bits con signo desde el parámetro,
;              lo convierte dinámicamente a cadena de caracteres (manejando 
;              números negativos con '-') y lo imprime en consola con WriteConsoleA.
; ==============================================================================
ImprimirNumero PROC STDCALL, valor:SDWORD
    LOCAL hStdOutLoc:DWORD  ;
    
    push eax
    push ebx
    push ecx
    push edx

    ; Obtener el manejador de la consola de salida estándar
    push STD_OUTPUT_HANDLE
    call GetStdHandle
    mov hStdOutLoc, eax

    mov eax, valor          ; Cargar el número a procesar
    
    ; Evaluar si el número es positivo o negativo
    cmp eax, 0
    jge _es_positivo
    
    ; Si es negativo, guardarlo temporalmente e imprimir el signo '-' primero
    push eax
    
    mov byte ptr [bufferTemp], '-'
    push 0
    push offset rwCount
    push 1                  ; Longitud 1 (el carácter '-')
    push offset bufferTemp
    push hStdOutLoc
    call WriteConsoleA
    
    pop eax
    neg eax                 ; Convertir temporalmente a positivo para extraer sus dígitos

_es_positivo:
    mov ebx, 10             ; Divisor para extracciones sucesivas en base 10
    xor ecx, ecx            ; ECX contará cuántos dígitos extraemos

_loop_dividir:
    xor edx, edx
    div ebx                 ; EAX = Cociente, EDX = Residuo (dígito actual de derecha a izquierda)
    
    add dl, 48              ; Convertir residuo numérico a su representación ASCII
    push dx                 ; Guardar el dígito en la pila temporalmente
    inc ecx                 ; Incrementar contador de dígitos
    
    test eax, eax           ; ¿El cociente es cero?
    jnz _loop_dividir       ; Si aún hay dígitos, repetir

_loop_imprimir:
    ; Extraer los dígitos en orden correcto (de izquierda a derecha) desde la pila
    pop dx
    mov byte ptr [bufferTemp], dl
    
    push ecx                ; Respaldar contador de bucle
    
    push 0
    push offset rwCount
    push 1                  ; Imprimir carácter por carácter
    push offset bufferTemp
    push hStdOutLoc
    call WriteConsoleA
    
    pop ecx                 ; Restaurar contador de bucle
    
    dec ecx
    cmp ecx, 0
    jg _loop_imprimir

    ; Restaurar registros de uso general
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
ImprimirNumero ENDP

END