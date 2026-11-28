.386
.model flat, stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD
includelib kernel32.lib

.data
    ;Ejercicio 3
    var1 SDWORD 10
    var2 SDWORD -20
    var3 SDWORD 5
    
    ;Ejercicio 4
    valByte BYTE 14h    ; 14h = 20d
    valSByte SBYTE -5
    valWord WORD 64h    ; 64h = 100d

    ;Ejercicio 6
    Xval SDWORD 25
    Yval SDWORD 50
    Zval SDWORD 112
    Rval SDWORD ?       ;variable para almacenar resultados
    RvalByte BYTE ?

.code
main PROC
    ; -------------------------------------------------------------
    ; Modos de Direccionamiento con MOV
    ; -------------------------------------------------------------
    mov eax, 10             ; Inmediato a registro          
                            ; EAX = 0000000Ah

    mov var1, 50            ; Inmediato a memoria

    mov ebx, eax            ; Directo registro a registro   
                            ; EBX = 0000000Ah

    mov ecx, var1           ; Directo memoria a registro    
                            ; ECX = 00000032h = 50

    mov var2, eax           ; Directo registro a memoria    
                            ; AX = 000Ah
                            ; var2 originalmente = -20 = FFFFFFECh
                            ; Se reemplazan solamente los 16 bits bajos por 000Ah.
                            ; var2 queda = 0000000Ah = 10
    
    mov esi, OFFSET var3    ; Cargar dirección de memoria
                            ; ESI = dirección de memoria de var3

    mov edx, [esi]          ; Indirecto por registro
                            ; EDX = 00000005h = 5

    ; -------------------------------------------------------------
    ; Instrucciones de variables
    ; -------------------------------------------------------------
    
    ; =============================================================
    ;Instrucciones de Transferencia
    ; =============================================================
    movzx eax, valByte      ; MOVZX: Extensión con ceros (8 bits a 32 bits)
                            ; valByte = 14h = 20
                            ; MOVZX extiende con ceros:
                            ; EAX = 00000014h = 20

    movsx ebx, valSByte     ; MOVSX: Extensión con signo (8 bits a 32 bits)
                            ; valSByte = -5 = FBh
                            ; MOVSX extiende conservando el signo:
                            ; EBX = FFFFFFFBh = -5

    mov eax, var1           ; EAX = 00000032h = 50
    mov ebx, var2           ; EBX = 0000000Ah = 10
    xchg eax, ebx           ; XCHG: Intercambiar valores entre registros
                            ; EAX = 0000000Ah, EBX = 00000032h

    ; =============================================================
    ; Instrucciones Aritméticas Básicas
    ; =============================================================
    inc eax                 ; Incrementa EAX en 1, EAX = 0000000Bh
    dec ebx                 ; Decrementa EBX en 1, EBX = 00000031h
    add eax, 15             ; EAX = EAX + 15     , EAX = 0000001Ah
    sub ebx, 5              ; EBX = EBX - 5      , EBX = 0000002Ch
    neg eax                 ; Cambia el signo    , EAX = FFFFFFE6h

    ; =============================================================
    ; Instrucciones de Multiplicación y División
    ; =============================================================

    mov eax, 12
    mov ebx, 4
    imul eax, ebx           ; IMUL: EAX = 12 * 4, EAX = 00000030h

    mov eax, var1           ; EAX = 00000032h = 50
    cdq                     ; Extiende el signo de EAX a EDX:EAX para división
                            ; EDX:EAX = 00000000:00000032

    mov ebx, var3           ; EBX = 00000005h = 5
    idiv ebx                ; IDIV: EAX = EAX / var3 (Cociente en EAX, Residuo en EDX)
                            ; EAX = 0000000Ah = 10 (Cociente)
                            ; EDX = 00000000h = 0 (Residuo)

    ; -------------------------------------------------------------
    ; Expresiones Aritméticas, Donde Xval=25, Yval=50 y Zval=112
    ; -------------------------------------------------------------

    ; =============================================================
    ; Rval = -Xval - (Yval + Zval)
    ; =============================================================
    mov eax, Yval
    add eax, Zval       ; EAX = Yval + Zval (50 + 112 = 162)
                        ; EAX = 000000A2h
    
    mov ebx, Xval  
    neg ebx             ; EBX = -Xval (-25)
                        ; EBX = FFFFFFE7h
    
    sub ebx, eax        ; EBX = -25 - 162 = -187
                        ; EBX = FFFFFF45h
    mov Rval, ebx       ; Rval = -187
                        ; Rval = FFFFFF45h


    ; =============================================================
    ; Rval = (-Xval / Zval) * Yval
    ; =============================================================
    mov eax, Xval
    neg eax             ; EAX = -Xval (-25) = FFFFFFE7h
    cdq                 ; Prepara EDX:EAX para la división con signo
                        ; EDX = FFFFFFFFh, EDX:EAX
    
    mov ebx, Zval
    idiv ebx            ; EAX = -25 / 112 = 0 (División entera)
                        ; EAX = 0 (cociente), EDX = -25 (residuo)
    
    imul eax, Yval      ; EAX = 0 * 50 = 0
    mov Rval, eax       ; Rval = 0


    ; =============================================================
    ; Rval = (Zval * Xval) / (Xval - Yval)
    ; =============================================================
    mov eax, Zval
    imul eax, Xval      ; EAX = Zval * Xval (112 * 25 = 2800)
                        ; EAX = 00000AF0h
    
    mov ebx, Xval
    sub ebx, Yval       ; EBX = Xval - Yval (25 - 50 = -25)
                        ; EBX = FFFFFFE7h
    
    cdq                 ; Prepara EDX:EAX para división de 32 bits
    idiv ebx            ; EAX = 2800 / -25 = -112 = FFFFFF90h
    mov Rval, eax       ; Rval = -112

    ; -------------------------------------------------------------
    ; Expresiones Lógicas
    ; -------------------------------------------------------------

    ; =============================================================
    ; Rval = !(10100111b) + (11100010b)
    ; =============================================================
    mov al, 10100111b       ; AL = 10100111b = A7h
    not al                  ; AL = 01011000b = 58h = 88 decimal
    or al, 11100010b       ; AL = 01011000b + 11100010b = 00111010b ///////and a or
                            ; AL = 00111010b = 3Ah = 58 decimal
    mov RvalByte, al        ; RvalByte = 3Ah = 58
    movzx eax, al           ; EAX = 0000003Ah = 58
    mov Rval, eax           ; Rval = 58


    ; =============================================================
    ; Rval = !((11101101b) AND (10101010b) OR (10111101b))
    ; =============================================================
    mov al, 11101101b       ; AL = 11101101b = EDh
    and al, 10101010b       ; AL = (11101101b AND 10101010b)
                            ; AL = 10101000b = A8h
    or  al, 10111101b       ; AL = (10101000b OR 10111101b)
                            ; AL = 10111101b = BDh      
    not al                  ; AL = 01000010b = 42h = 66 decimal
    mov RvalByte, al        ; RvalByte = 42h = 66
    movzx eax, al           ; EAX = 00000042h = 66
    mov Rval, eax           ; Rval = 66

    INVOKE ExitProcess, 0
main ENDP
END main