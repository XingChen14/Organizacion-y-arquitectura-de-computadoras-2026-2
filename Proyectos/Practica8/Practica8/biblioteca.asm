.386
.model flat, c
.stack 4096
option casemap:none

MAX_TITULO   equ 100
MAX_AUTOR    equ 80
MAX_LIBROS   equ 64

OFF_TITULO   equ 0
OFF_AUTOR    equ 100
OFF_ANIO     equ 180
OFF_CANTIDAD equ 184
SIZEOF_LIBRO equ 188

Libro struct
    titulo   db MAX_TITULO dup(0)
    autor    db MAX_AUTOR dup(0)
    anio     dd 0
    cantidad dd 0
Libro ends

; Tus funciones de consola en MASM
extern ImprimirCadena : proc
extern ImprimirNumero : proc

public agregar_libro
public prestar_libro
public devolver_libro
public buscar_libro
public listar_libros
public obtener_libro
public limpiar_catalogo

.data
    libros      Libro MAX_LIBROS dup(<>)
    num_libros  dd 0

    ; Etiquetas de formato para listar_libros en MASM
    str_cor_a   db "[", 0
    str_cor_c   db "] ", 22h, 0
    str_autor   db 22h, " | Autor: ", 0
    str_anio    db " | Ano: ", 0
    str_cant    db " | Ejemplares disponibles: ", 0
    str_nl      db 0Dh, 0Ah, 0
    str_vacio   db "(No hay libros registrados en la biblioteca)", 0Dh, 0Ah, 0

.code

; ---------------------------------------------------------------------------
; Auxiliar interno: copiar cadena acotada
; ---------------------------------------------------------------------------
copiar_cadena_segura proc uses esi edi ecx, dst:ptr byte, src:ptr byte, max_len:sdword
    mov edi, dst
    mov esi, src
    mov ecx, max_len

    test edi, edi
    jz fin_copia
    test esi, esi
    jz poner_nulo
    cmp ecx, 1
    jle poner_nulo

    dec ecx
bucle_copia:
    mov al, [esi]
    test al, al
    jz poner_nulo
    mov [edi], al
    inc esi
    inc edi
    dec ecx
    jnz bucle_copia

poner_nulo:
    mov byte ptr [edi], 0

fin_copia:
    ret
copiar_cadena_segura endp

; ---------------------------------------------------------------------------
; Auxiliar interno: comparar dos cadenas (1 si iguales, 0 si distintas)
; ---------------------------------------------------------------------------
cadenas_iguales proc uses esi edi, str_a:ptr byte, str_b:ptr byte
    mov esi, str_a
    mov edi, str_b

    test esi, esi
    jz no_iguales
    test edi, edi
    jz no_iguales

bucle_cmp:
    mov al, [esi]
    mov ah, [edi]
    cmp al, ah
    jne no_iguales
    test al, al
    jz son_iguales
    inc esi
    inc edi
    jmp bucle_cmp

son_iguales:
    mov eax, 1
    ret

no_iguales:
    xor eax, eax
    ret
cadenas_iguales endp

; ---------------------------------------------------------------------------
; Auxiliar interno: busca indice de un libro por titulo (-1 si no existe)
; ---------------------------------------------------------------------------
buscar_indice_por_titulo proc uses ebx ecx esi, titulo:ptr byte
    mov ecx, 0
    mov ebx, num_libros

bucle_busqueda:
    cmp ecx, ebx
    jge no_encontrado

    mov eax, ecx
    imul eax, SIZEOF_LIBRO
    lea esi, libros[eax + OFF_TITULO]

    push ecx
    push ebx
    push esi
    push titulo
    call cadenas_iguales
    add esp, 8
    pop ebx
    pop ecx

    test eax, eax
    jnz encontrado

    inc ecx
    jmp bucle_busqueda

encontrado:
    mov eax, ecx
    ret

no_encontrado:
    mov eax, -1
    ret
buscar_indice_por_titulo endp

; ---------------------------------------------------------------------------
; 1. int agregar_libro(const char* titulo, const char* autor, int anio,
;                      int cantidad, int permitir_duplicado)
; Retorna: 1 = ok, 0 = error, -2 = titulo repetido (cuando permitir_duplicado == 0)
; ---------------------------------------------------------------------------
agregar_libro proc uses ebx edi, titulo:ptr byte, autor:ptr byte,
                              anio:sdword, cantidad:sdword,
                              permitir_duplicado:sdword
    cmp cantidad, 0
    jl fallo_agregar

    mov eax, num_libros
    cmp eax, MAX_LIBROS
    jge fallo_agregar

    push titulo
    call buscar_indice_por_titulo
    add esp, 4

    cmp eax, -1
    je proceder_a_agregar

    cmp permitir_duplicado, 0
    jne proceder_a_agregar

    mov eax, -2
    ret

proceder_a_agregar:
    mov eax, num_libros
    imul eax, SIZEOF_LIBRO
    lea edi, libros[eax]

    push MAX_TITULO
    push titulo
    lea eax, [edi + OFF_TITULO]
    push eax
    call copiar_cadena_segura
    add esp, 12

    push MAX_AUTOR
    push autor
    lea eax, [edi + OFF_AUTOR]
    push eax
    call copiar_cadena_segura
    add esp, 12

    mov eax, anio
    mov [edi + OFF_ANIO], eax

    mov eax, cantidad
    mov [edi + OFF_CANTIDAD], eax

    inc num_libros
    mov eax, 1
    ret

fallo_agregar:
    xor eax, eax
    ret
agregar_libro endp

; ---------------------------------------------------------------------------
; 2. int prestar_libro(const char* titulo)
; Retorna: 1 = prestado, 0 = sin ejemplares, -1 = no encontrado
; ---------------------------------------------------------------------------
prestar_libro proc uses ebx, titulo:ptr byte
    push titulo
    call buscar_indice_por_titulo
    add esp, 4

    cmp eax, -1
    je no_encontrado_prestar

    imul eax, SIZEOF_LIBRO
    lea ebx, libros[eax]

    mov ecx, [ebx + OFF_CANTIDAD]
    cmp ecx, 0
    jle sin_ejemplares

    dec ecx
    mov [ebx + OFF_CANTIDAD], ecx
    mov eax, 1
    ret

sin_ejemplares:
    xor eax, eax
    ret

no_encontrado_prestar:
    mov eax, -1
    ret
prestar_libro endp

; ---------------------------------------------------------------------------
; 3. int devolver_libro(const char* titulo)
; Retorna: 1 = devuelto, -1 = no encontrado
; ---------------------------------------------------------------------------
devolver_libro proc uses ebx, titulo:ptr byte
    push titulo
    call buscar_indice_por_titulo
    add esp, 4

    cmp eax, -1
    je no_encontrado_devolver

    imul eax, SIZEOF_LIBRO
    lea ebx, libros[eax]

    mov ecx, [ebx + OFF_CANTIDAD]
    inc ecx
    mov [ebx + OFF_CANTIDAD], ecx

    mov eax, 1
    ret

no_encontrado_devolver:
    mov eax, -1
    ret
devolver_libro endp

; ---------------------------------------------------------------------------
; 4. Libro* buscar_libro(const char* titulo)
; ---------------------------------------------------------------------------
buscar_libro proc, titulo:ptr byte
    push titulo
    call buscar_indice_por_titulo
    add esp, 4

    cmp eax, -1
    je no_hallado

    imul eax, SIZEOF_LIBRO
    lea eax, libros[eax]
    ret

no_hallado:
    xor eax, eax
    ret
buscar_libro endp

; ---------------------------------------------------------------------------
; 5. void listar_libros(void)
; Imprime todo el catalogo usando ImprimirCadena e ImprimirNumero
; ---------------------------------------------------------------------------
listar_libros proc uses ebx ecx esi
    mov ebx, num_libros
    cmp ebx, 0
    jg tiene_libros

    push offset str_vacio
    call ImprimirCadena
    add esp, 4
    ret

tiene_libros:
    mov ecx, 0

bucle_listar:
    cmp ecx, ebx
    jge fin_listar

    mov eax, ecx
    imul eax, SIZEOF_LIBRO
    lea esi, libros[eax]

    push ecx
    push ebx

    ; "[" + (indice + 1) + "] \""
    push offset str_cor_a
    call ImprimirCadena
    add esp, 4

    mov eax, [esp + 4]          ; recuperar ecx (indice)
    inc eax
    push eax
    call ImprimirNumero
    add esp, 4

    push offset str_cor_c
    call ImprimirCadena
    add esp, 4

    ; titulo
    lea eax, [esi + OFF_TITULO]
    push eax
    call ImprimirCadena
    add esp, 4

    ; "\" | Autor: " + autor
    push offset str_autor
    call ImprimirCadena
    add esp, 4

    lea eax, [esi + OFF_AUTOR]
    push eax
    call ImprimirCadena
    add esp, 4

    ; " | Ano: " + anio
    push offset str_anio
    call ImprimirCadena
    add esp, 4

    push dword ptr [esi + OFF_ANIO]
    call ImprimirNumero
    add esp, 4

    ; " | Ejemplares disponibles: " + cantidad + "\r\n"
    push offset str_cant
    call ImprimirCadena
    add esp, 4

    push dword ptr [esi + OFF_CANTIDAD]
    call ImprimirNumero
    add esp, 4

    push offset str_nl
    call ImprimirCadena
    add esp, 4

    pop ebx
    pop ecx

    inc ecx
    jmp bucle_listar

fin_listar:
    ret
listar_libros endp

; ---------------------------------------------------------------------------
; Auxiliares para persistencia CSV desde C
; ---------------------------------------------------------------------------
obtener_libro proc, indice:sdword
    mov eax, indice
    cmp eax, 0
    jl fuera_rango
    cmp eax, num_libros
    jge fuera_rango

    imul eax, SIZEOF_LIBRO
    lea eax, libros[eax]
    ret

fuera_rango:
    xor eax, eax
    ret
obtener_libro endp

limpiar_catalogo proc
    mov num_libros, 0
    ret
limpiar_catalogo endp

END