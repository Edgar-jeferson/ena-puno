# Configuración del proyecto ---------------------------------------------------
# Lo único que debes completar es: ARCHIVO_ENA, TARGET_VAR y TARGET_UNO.
# Para elegirlos, ejecuta primero R/01_explorar.R y revisa outputs/diccionario_variables.csv.

# 1. Archivo de datos (copia el .sav en la carpeta data-raw/)
ARCHIVO_ENA <- "data-raw/ena_2014_2025_productor.sav"

# 2. Cómo identificar Puno. Con NULL el código busca solo una columna de departamento
#    cuyas etiquetas incluyan "PUNO". Si no la encuentra, escribe el nombre de la columna
#    en COL_DPTO (y, si la columna tiene códigos, el código de Puno en COD_DPTO, por ejemplo 21).
COL_DPTO      <- "departamento"
COD_DPTO      <- "21"      # código de Puno
ETIQUETA_DPTO <- "PUNO"

# 3. Variable objetivo (binaria). TARGET_VAR es la columna del .sav y TARGET_UNO son los
#    valores (códigos o etiquetas) que cuentan como "sí"; todo lo demás cuenta como "no".
#    Ejemplo (inventado, reemplázalo): TARGET_VAR <- "P101"; TARGET_UNO <- 1
TARGET_VAR <- "fertiliz"   # usó fertilizantes
TARGET_UNO <- 1

# 4. Predictores. NULL = selección automática (ver R/02_preparar_datos.R).
#    Revisa que ningún predictor contenga o "adelante" la respuesta (fuga por la respuesta).
PREDICTORES <- NULL
EXCLUIR     <- c("peso")      # factor de expansión: no es una característica del productor

# 5. Parámetros del análisis
MAX_FALTANTES      <- 0.60    # se descartan columnas con más de 60 % de faltantes
MAX_PREDICTORES    <- 30
N_MAX              <- 10000   # máximo de registros para que la validación sea rápida
PROP_ENTRENAMIENTO <- 0.80
PLIEGUES           <- 5
SEMILLA            <- 2026
