.386
.model flat, stdcall
.stack 4096

.data
	; === Variables Ejercicio 2 ===
    valorRef  DWORD 100

    ; === Variables Ejercicio 3 ===
    i         DWORD 0

    ; === Variables Ejercicio 6 ===
    cadena    BYTE "HOLA MUNDO", 0

    ; === Variables Ejercicio 7 ===
    arreglo   DWORD 5, 3, 8, 1, 9, 2, 7, 4, 6
    nArr      DWORD LENGTHOF arreglo

.code
main PROC
	; ==================================================================
    ; EJERCICIO 1: LOOP básico (5 iteraciones, incrementar en 1)
    ; ==================================================================
    MOV ECX, 5          ; contador de iteraciones
    MOV EAX, 0          ; registro a incrementar
LOOP_BASICO:
    INC EAX             ; incrementar eax en 1
    LOOP LOOP_BASICO    ; decrementar ecx y repetir si no es cero
    ; Al final: EAX = 5, ECX = 0

    ; ==================================================================
    ; EJERCICIO 2: Ciclo con salto condicional (duplicar y comparar)
    ; ==================================================================
    MOV EAX, 1               ; valor inicial
    MOV ECX, 5               ; 5 iteraciones

CICLO_CON_SALTO:
    SHL EAX, 1               ; Duplicar con Shift Left
    CMP EAX, valorRef        ; Comparar con la referencia
    JA  SALIR_CICLO          ; Salto condicional (si supera, sale inmediatamente)
    LOOP CICLO_CON_SALTO

SALIR_CICLO:
    NOP 

    ; ==================================================================
    ; EJERCICIO 3: for, while, do-while
    ; ==================================================================
    
    ; --- Ciclo FOR ---
    MOV i, 0                 ; inicialización
CICLO_FOR:
    CMP i, 5                 ; condición
    JGE FIN_FOR
    
    INC i                    ; incremento
    JMP CICLO_FOR
FIN_FOR:

    ; --- 3.2 Ciclo WHILE ---
    MOV i, 0                 ; inicialización
CICLO_WHILE:
    CMP i, 5                 ; condición al inicio
    JGE FIN_WHILE
    
    INC i
    JMP CICLO_WHILE
FIN_WHILE:

    ; --- 3.3 Ciclo DO-WHILE ---
    MOV i, 0
CICLO_DOWHILE:
    INC i
    CMP i, 5                 ; condición al final
    JL  CICLO_DOWHILE        ; repite mientras i < 5

    ; ==================================================================
    ; EJERCICIO 4: Factorial de 10
    ; ==================================================================
    MOV ECX, 10              ; ECX = 10 (contador)
    MOV EAX, 1               ; acumulador = 1
FACTORIAL_LOOP:
    MUL ECX                  ; EAX = EAX * ECX (EDX:EAX)
    LOOP FACTORIAL_LOOP      ; repite 10 veces
                             ; factorial = 3,628,800

    ; ==================================================================
    ; EJERCICIO 6: LOOP para manejo de arreglos (cadena)
    ; ==================================================================
    MOV ECX, LENGTHOF cadena - 1     ; -1 para excluir el terminador 0
    LEA ESI, cadena                  ; ESI apunta al inicio
CICLO_ARREGLO:
    MOVZX EAX, BYTE PTR [ESI]        ; carga el carácter en EAX
    INC ESI                          ; siguiente elemento
    LOOP CICLO_ARREGLO               ; repite LENGTHOF veces

    ; ==================================================================
    ; EJERCICIO 7: Ordenar arreglo ascendente  (burbuja)
    ; ==================================================================
    MOV ECX, nArr
    DEC ECX                  ; ECX = n - 1
LOOP_EXTERNA:
    PUSH ECX                 ; guarda contador externo
    LEA ESI, arreglo         ; ESI = inicio del arreglo 
    MOV EDX, ECX             ; EDX = comparaciones en esta pasada

COMPARAR:
    MOV EAX, [ESI]           ; elemento actual
    MOV EBX, [ESI+4]         ; siguiente elemento
    CMP EAX, EBX
    JLE NO_INTERCAMBIO       ; si actual <= siguiente, no cambia
    
    ; intercambio
    MOV [ESI], EBX
    MOV [ESI+4], EAX

NO_INTERCAMBIO:
    ADD ESI, 4               ; avanza al siguiente DWORD
    DEC EDX
    JNZ COMPARAR             ; repite comparaciones

    POP ECX
    LOOP LOOP_EXTERNA        ; siguiente pasada

	RET

main ENDP
END main