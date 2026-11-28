#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_TITULO  100
#define MAX_AUTOR   80
#define ARCHIVO_CSV "libros.csv"

typedef struct {
    char titulo[MAX_TITULO];
    char autor[MAX_AUTOR];
    int anio;
    int cantidad;
} Libro;

/* Funciones de consola en MASM (printCadena, printReadNumber, readCadena) */
extern void ImprimirCadena(const char* pCadena);
extern void ImprimirNumero(int valor);
extern void LeerCadena(char* pBuffer, int maxLen);
extern int  LeerNumero(void);

/* Funciones de logica en MASM (biblioteca_logic) */
extern int    agregar_libro(const char* titulo, const char* autor, int anio,
    int cantidad, int permitir_duplicado);
extern int    prestar_libro(const char* titulo);
extern int    devolver_libro(const char* titulo);
extern Libro* buscar_libro(const char* titulo);
extern void   listar_libros(void);
extern Libro* obtener_libro(int indice);
extern void   limpiar_catalogo(void);

/* --- Utilidades CSV --- */
static void escribir_campo_csv(FILE* f, const char* s) {
    fputc('"', f);
    for (const char* p = s; *p; ++p) {
        if (*p == '"') fputc('"', f);
        fputc(*p, f);
    }
    fputc('"', f);
}

static const char* parsear_campo_csv(const char* p, char* out, size_t max_len) {
    size_t idx = 0;
    while (*p == ' ' || *p == '\t') p++;

    if (*p == '"') {
        p++;
        while (*p) {
            if (*p == '"') {
                if (*(p + 1) == '"') {
                    if (idx + 1 < max_len) out[idx++] = '"';
                    p += 2;
                }
                else {
                    p++;
                    break;
                }
            }
            else {
                if (idx + 1 < max_len) out[idx++] = *p;
                p++;
            }
        }
        while (*p && *p != ',') p++;
        if (*p == ',') p++;
    }
    else {
        while (*p && *p != ',') {
            if (idx + 1 < max_len) out[idx++] = *p;
            p++;
        }
        if (*p == ',') p++;
    }

    if (max_len > 0) {
        out[idx < max_len ? idx : max_len - 1] = '\0';
    }
    return p;
}

static int guardar_csv(const char* ruta) {
    FILE* f = fopen(ruta, "w");
    if (!f) return 0;

    fprintf(f, "titulo,autor,anio,cantidad\n");

    for (int i = 0; ; ++i) {
        Libro* lib = obtener_libro(i);
        if (!lib) break;

        escribir_campo_csv(f, lib->titulo);
        fputc(',', f);
        escribir_campo_csv(f, lib->autor);
        fputc(',', f);
        fprintf(f, "%d,%d\n", lib->anio, lib->cantidad);
    }

    fclose(f);
    return 1;
}

static int cargar_csv(const char* ruta) {
    FILE* f = fopen(ruta, "r");
    if (!f) {
        /* Si no existe el archivo, crea uno nuevo y vacio con encabezado */
        FILE* nuevo = fopen(ruta, "w");
        if (nuevo) {
            fprintf(nuevo, "titulo,autor,anio,cantidad\n");
            fclose(nuevo);
        }
        limpiar_catalogo();
        return 0;
    }

    char linea[512];
    int es_primera_linea = 1;
    int cargados = 0;

    limpiar_catalogo();

    while (fgets(linea, sizeof(linea), f) != NULL) {
        size_t len = strlen(linea);
        while (len > 0 && (linea[len - 1] == '\n' || linea[len - 1] == '\r')) {
            linea[--len] = '\0';
        }
        if (len == 0) continue;

        if (es_primera_linea) {
            es_primera_linea = 0;
            if (strncmp(linea, "titulo,", 7) == 0) continue;
        }

        char titulo[MAX_TITULO];
        char autor[MAX_AUTOR];
        char campo_anio[32];
        char campo_cant[32];

        const char* p = linea;
        p = parsear_campo_csv(p, titulo, sizeof(titulo));
        p = parsear_campo_csv(p, autor, sizeof(autor));
        p = parsear_campo_csv(p, campo_anio, sizeof(campo_anio));
        parsear_campo_csv(p, campo_cant, sizeof(campo_cant));

        int anio = atoi(campo_anio);
        int cantidad = atoi(campo_cant);

        if (agregar_libro(titulo, autor, anio, cantidad, 1) == 1) {
            cargados++;
        }
    }

    fclose(f);
    return cargados;
}

int main(void) {
    int opcion;
    char titulo[MAX_TITULO];
    char autor[MAX_AUTOR];
    int anio, cantidad;

    /* Cargar registros anteriores desde libros.csv si existe */
    /*if (!cargar_csv(ARCHIVO_CSV)) {
        agregar_libro("Cien anos de soledad", "Gabriel Garcia Marquez", 1967, 3, 0);
        agregar_libro("Clean Code", "Robert C. Martin", 2008, 2, 0);
        guardar_csv(ARCHIVO_CSV);
    }*/

    do {
        ImprimirCadena("\n=== SISTEMA DE GESTION DE BIBLIOTECA ===\n");
        ImprimirCadena("1. Agregar libro\n");
        ImprimirCadena("2. Prestar libro\n");
        ImprimirCadena("3. Devolver libro\n");
        ImprimirCadena("4. Buscar libro por titulo\n");
        ImprimirCadena("5. Listar libros\n");
        ImprimirCadena("0. Salir\n");
        ImprimirCadena("Seleccione una opcion: ");

        opcion = LeerNumero();

        switch (opcion) {
        case 1: {
            int estado;
            ImprimirCadena("Titulo: ");
            LeerCadena(titulo, MAX_TITULO);
            ImprimirCadena("Autor: ");
            LeerCadena(autor, MAX_AUTOR);
            ImprimirCadena("Ano de publicacion: ");
            anio = LeerNumero();
            ImprimirCadena("Cantidad de ejemplares: ");
            cantidad = LeerNumero();

            estado = agregar_libro(titulo, autor, anio, cantidad, 0);

            if (estado == -2) {
                char resp[8];
                ImprimirCadena("Ya existe un libro con ese titulo. Desea registrarlo de todos modos? (s/n): ");
                LeerCadena(resp, sizeof(resp));

                if (resp[0] == 's' || resp[0] == 'S') {
                    estado = agregar_libro(titulo, autor, anio, cantidad, 1);
                }
                else {
                    ImprimirCadena("Registro cancelado.\n");
                    break;
                }
            }

            if (estado == 1) {
                guardar_csv(ARCHIVO_CSV);
                ImprimirCadena("Libro agregado y guardado en CSV correctamente.\n");
            }
            else {
                ImprimirCadena("Error: no se pudo agregar el libro.\n");
            }
            break;
        }

        case 2: {
            int res;
            ImprimirCadena("Titulo del libro a prestar: ");
            LeerCadena(titulo, MAX_TITULO);
            res = prestar_libro(titulo);
            if (res == 1) {
                guardar_csv(ARCHIVO_CSV);
                ImprimirCadena("Prestamo registrado. Ejemplares restantes actualizados.\n");
            }
            else if (res == 0) {
                ImprimirCadena("No hay ejemplares disponibles para prestamo.\n");
            }
            else {
                ImprimirCadena("Libro no encontrado en el catalogo.\n");
            }
            break;
        }

        case 3:
            ImprimirCadena("Titulo del libro a devolver: ");
            LeerCadena(titulo, MAX_TITULO);
            if (devolver_libro(titulo) == 1) {
                guardar_csv(ARCHIVO_CSV);
                ImprimirCadena("Devolucion registrada correctamente.\n");
            }
            else {
                ImprimirCadena("Libro no encontrado en el catalogo.\n");
            }
            break;

        case 4: {
            Libro* encontrado;
            ImprimirCadena("Titulo a buscar: ");
            LeerCadena(titulo, MAX_TITULO);
            encontrado = buscar_libro(titulo);
            if (encontrado != NULL) {
                ImprimirCadena("\n--- Libro encontrado ---\n");
                ImprimirCadena("Titulo: ");
                ImprimirCadena(encontrado->titulo);
                ImprimirCadena("\nAutor: ");
                ImprimirCadena(encontrado->autor);
                ImprimirCadena("\nAno de publicacion: ");
                ImprimirNumero(encontrado->anio);
                ImprimirCadena("\nEjemplares disponibles: ");
                ImprimirNumero(encontrado->cantidad);
                ImprimirCadena("\n");
            }
            else {
                ImprimirCadena("No se encontro ningun libro con ese titulo.\n");
            }
            break;
        }

        case 5:
            ImprimirCadena("\n--- Catalogo de libros ---\n");
            listar_libros();
            break;

        case 0:
            guardar_csv(ARCHIVO_CSV);
            ImprimirCadena("Saliendo del sistema...\n");
            break;

        default:
            ImprimirCadena("Opcion no valida.\n");
            break;
        }
    } while (opcion != 0);

    return 0;
}