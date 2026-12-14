# 01. Exploración de la ENA y diccionario de variables -------------------------
# Objetivo: conocer las variables de Puno y elegir la variable objetivo.
source("R/funciones.R")

datos <- leer_ena_puno()
cat("Registros de Puno:", nrow(datos), "| Variables:", ncol(datos), "\n")

etiqueta_de <- function(x) {
  l <- attr(x, "label")
  if (is.null(l)) "" else as.character(l)
}

diccionario <- tibble::tibble(
  variable     = names(datos),
  etiqueta     = purrr::map_chr(datos, etiqueta_de),
  clase        = purrr::map_chr(datos, ~ class(.x)[1]),
  n_unicos     = purrr::map_int(datos, ~ dplyr::n_distinct(.x, na.rm = TRUE)),
  pct_faltante = round(purrr::map_dbl(datos, ~ mean(is.na(.x))) * 100, 1)
)
readr::write_csv(diccionario, "outputs/diccionario_variables.csv")

# Candidatas a variable objetivo: columnas con dos valores y pocos faltantes
candidatas <- dplyr::filter(diccionario, n_unicos == 2, pct_faltante < 50)
cat("\nCandidatas a variable objetivo (2 valores distintos):", nrow(candidatas), "\n")
print(utils::head(candidatas, 40), n = 40)
cat("\nRevisa outputs/diccionario_variables.csv, elige TARGET_VAR y TARGET_UNO en R/00_config.R\n")
