.386
.model flat, stdcall
.stack 4096

ExitProcess PROTO, dwExitCode:DWORD

.data
    contador  WORD 5
    direccion WORD 1      ; 1=subir, 0=bajar
    ultimo    WORD 0
    resultado WORD 0
    numero    WORD 7

.code
main PROC

; ============================================================
; EJERCICIO 2: Saltos condicionales
; ============================================================
MOV EBX, 0

     ; --- JE / JZ  (Salta si igual | ZR=1) ---
    MOV AX, 8
    CMP AX, 8               ; iguales
    JE  je_si               ; SI SALTA
    MOV BX, 1
je_si:
    MOV AX, 8
    CMP AX, 20              ; distintos
    JZ  jz_no               ; NO SALTA
    MOV BX, 2
jz_no:

    ; --- JNE / JNZ  (Salta si no igual | ZR=0) ---
    MOV AX, 8
    CMP AX, 20              ; ZR=0
    JNE jne_si              ; SI SALTA
    MOV BX, 3
jne_si:
    MOV AX, 8
    CMP AX, 8               ; ZR=1
    JNZ jnz_no              ; NO SALTA
    MOV BX, 4
jnz_no:

    ; --- JS  (Salta si negativo | PL=1) ---
    MOV AX, -12
    CMP AX, 0               ; PL=1
    JS  js_si               ; SI SALTA
    MOV BX, 5
js_si:
    MOV AX, 12
    CMP AX, 0               ; PL=0
    JS  js_no               ; NO SALTA
    MOV BX, 6
js_no:

    ; --- JNS  (Salta si no negativo | PL=0) ---
    MOV AX, 12
    CMP AX, 0               ; PL=0
    JNS jns_si              ; SI SALTA
    MOV BX, 7
jns_si:
    MOV AX, -12
    CMP AX, 0               ; PL=1
    JNS jns_no              ; NO SALTA
    MOV BX, 8
jns_no:

    ; --- JP / JPE  (Salta si paridad par | PE=1) ---
    MOV AL, 5               ; 00000101b -> dos bits en 1 -> PE=1
    TEST AL, AL
    JP  jp_si               ; SI SALTA
    MOV BX, 9
jp_si:
    MOV AL, 11              ; 00001011b -> impar -> PE=0
    TEST AL, AL
    JPE jpe_no              ; NO SALTA
    MOV BX, 10
jpe_no:

    ; --- JNP / JPO  (Salta si paridad impar | PE=0) ---
    MOV AL, 11              ; 00001011b -> 3 bits en 1 -> PE=0
    TEST AL, AL
    JNP jnp_si              ; SI SALTA
    MOV BX, 11
jnp_si:
    MOV AL, 5               ; 00000101b -> par -> PE=1
    TEST AL, AL
    JPO jpo_no              ; NO SALTA
    MOV BX, 12
jpo_no:

    ; --- JO  (Salta si overflow | OV=1) ---
    MOV AX, 32767           ; 0x7FFF: máximo positivo 16 bits
    ADD AX, 1               ; 32767+1 = 32768 -> overflow
    JO  jo_si               ; SI SALTA
    MOV BX, 13
jo_si:
    MOV AL, 60
    ADD AL, 20              ; 60+20 = 80, sin overflow
    JO  jo_no               ; NO SALTA
    MOV BX, 14
jo_no:

    ; --- JNO  (Salta si no overflow | OV=0) ---
    MOV AL, 60
    ADD AL, 20              ; OV=0
    JNO jno_si              ; SI SALTA
    MOV BX, 15
jno_si:
    MOV AL, 127             ; 0x7F: máximo positivo 8 bits
    ADD AL, 1               ; 127+1 = 128 -> overflow
    JNO jno_no              ; NO SALTA
    MOV BX, 16
jno_no:

    ; === Saltos SIN SIGNO (unsigned) ===

    ; --- JB / JNAE  (Salta si abajo | CY=1) ---
    MOV AX, 2
    CMP AX, 9               ; 2 < 9 -> CY=1
    JB  jb_si               ; SI SALTA
    MOV BX, 17
jb_si:
    MOV AX, 9
    CMP AX, 2               ; 9 >= 2 -> CY=0
    JNAE jnae_no            ; NO SALTA
    MOV BX, 18
jnae_no:

    ; --- JNB / JAE  (Salta si no abajo | CY=0) ---
    MOV AX, 9
    CMP AX, 2               ; CY=0
    JNB jnb_si              ; SI SALTA
    MOV BX, 19
jnb_si:
    MOV AX, 2
    CMP AX, 9               ; CY=1
    JAE jae_no              ; NO SALTA
    MOV BX, 20
jae_no:

    ; --- JBE / JNA  (Salta si abajo o igual | CY=1 o ZR=1) ---
    MOV AX, 7
    CMP AX, 7               ; ZR=1
    JBE jbe_si              ; SI SALTA
    MOV BX, 21
jbe_si:
    MOV AX, 15
    CMP AX, 7               ; CY=0, ZR=0
    JNA jna_no              ; NO SALTA
    MOV BX, 22
jna_no:

    ; --- JNBE / JA  (Salta si no abajo ni igual | CY=0 y ZR=0) ---
    MOV AX, 15
    CMP AX, 7               ; CY=0, ZR=0
    JNBE jnbe_si            ; SI SALTA
    MOV BX, 23
jnbe_si:
    MOV AX, 7
    CMP AX, 7               ; ZR=1
    JA  ja_no               ; NO SALTA
    MOV BX, 24
ja_no:

    ; === Saltos CON SIGNO (signed) ===

    ; --- JL / JNGE  (Salta si menor | PL!=OV) ---
    MOV AX, -8
    CMP AX, 6               ; -8 < 6
    JL  jl_si               ; SI SALTA
    MOV BX, 25
jl_si:
    MOV AX, 8
    CMP AX, 6               ; 8 >= 6
    JNGE jnge_no            ; NO SALTA
    MOV BX, 26
jnge_no:

    ; --- JNL / JGE  (Salta si no menor | PL=OV) ---
    MOV AX, 8
    CMP AX, 6               ; PL=OV
    JNL jnl_si              ; SI SALTA
    MOV BX, 27
jnl_si:
    MOV AX, -8
    CMP AX, 6               ; PL!=OV
    JGE jge_no              ; NO SALTA
    MOV BX, 28
jge_no:

    ; --- JLE / JNG  (Salta si menor o igual | ZR=1 o PL!=OV) ---
    MOV AX, -8
    CMP AX, 6               ; PL!=OV
    JLE jle_si              ; SI SALTA
    MOV BX, 29
jle_si:
    MOV AX, 20
    CMP AX, 6               ; ZR=0, PL=OV
    JNG jng_no              ; NO SALTA
    MOV BX, 30
jng_no:

    ; --- JNLE / JG  (Salta si no menor ni igual | ZR=0 y PL=OV) ---
    MOV AX, 20
    CMP AX, 6               ; ZR=0, PL=OV
    JNLE jnle_si            ; SI SALTA
    MOV BX, 31
jnle_si:
    MOV AX, -8
    CMP AX, 6               ; PL!=OV
    JG  jg_no               ; NO SALTA
    MOV BX, 32
jg_no:

; ============================================================
; EJERCICIO 4: Par o Impar
; ============================================================
    MOV AX, numero  ; AX = 7
    SUB DX, DX      ; DX = 0
    MOV BX, 2       ; BX = 2 (divisor)
    DIV BX          ; DX:AX / BX  ->  cociente en AX, residuo en DX
                    ; AX = 3, DX = 1
    CMP DX, 0       ; compara el DX con 0
    JNE impar       ; Si el residuo NO es 0 -> salta a "impar"
par:
    MOV CX, 1
    JMP guardar
impar:
    MOV CX, 0
guardar:
    MOV resultado, CX

    

; ============================================================
; EJERCICIO 3: Contador 5 -> 10 -> 5
;              Direccion -> 1=subir, 0=bajar
; ============================================================
    ; Mostrar valor inicial
    MOV AX, contador
    MOV ultimo, AX

ciclo:
    CMP direccion, 1    ;comparar si es 1
    JNE bajar           ;Salta si no igual | ZR=0

subir:
    ADD contador, 1
    CMP contador, 10    ;comparar
    JNE mostrar         ;Salta si no igual | ZR=0
    MOV direccion, 0    
    JMP mostrar

bajar:
    SUB contador, 1
    CMP contador, 5     ;comparar
    JNE mostrar         ;Salta si no igual | ZR=0
    MOV direccion, 1

mostrar:
    MOV AX, contador    ;AX += 1
    MOV ultimo, AX
    JMP ciclo           ; ciclo infinito

    ; --- Salida ---
    INVOKE ExitProcess, 0
main ENDP
END main