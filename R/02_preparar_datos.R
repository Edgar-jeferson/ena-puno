# 02. Preparación de los datos de Puno y de la variable objetivo ---------------
source("R/funciones.R")

if (is.null(TARGET_VAR) || is.null(TARGET_UNO)) {
  stop("Define TARGET_VAR y TARGET_UNO en R/00_config.R (usa outputs/diccionario_variables.csv).")
}

datos <- leer_ena_puno()
if (!TARGET_VAR %in% names(datos)) stop("TARGET_VAR no existe en la base: ", TARGET_VAR)

# Variable objetivo binaria: "si" si el valor está en TARGET_UNO, "no" en caso contrario
y_original <- datos[[TARGET_VAR]]
y_codigo   <- as.character(haven::zap_labels(y_original))
y_texto    <- as.character(haven::as_factor(y_original))
es_uno     <- y_codigo %in% as.character(TARGET_UNO) | y_texto %in% as.character(TARGET_UNO)
objetivo   <- ifelse(is.na(y_original), NA_character_, ifelse(es_uno, "si", "no"))

datos <- limpiar_etiquetas(datos)
datos$objetivo <- objetivo
datos <- datos[!is.na(datos$objetivo), ]
cat("Registros con objetivo:", nrow(datos), "\n")
print(table(datos$objetivo))
if (min(table(datos$objetivo)) / nrow(datos) < 0.05) {
  warning("La variable objetivo está muy desbalanceada (<5 % en una clase). Considera otra definición.")
}

# Selección de predictores ------------------------------------------------------
if (!is.null(PREDICTORES)) {
  predictores <- intersect(PREDICTORES, names(datos))
} else {
  candidatas <- setdiff(names(datos), c(TARGET_VAR, "objetivo", EXCLUIR))
  # se descartan identificadores, ubigeos y factores de expansión por su nombre
  candidatas <- candidatas[!grepl("^id|conglomerado|ubigeo|factor|^fexp|^upa|^nro|^cod|^ccdd|^ccpp|^ccdi",
                                  candidatas, ignore.case = TRUE)]
  info <- tibble::tibble(
    variable     = candidatas,
    pct_faltante = purrr::map_dbl(candidatas, ~ mean(is.na(datos[[.x]]))),
    n_unicos     = purrr::map_int(candidatas, ~ dplyr::n_distinct(datos[[.x]], na.rm = TRUE)),
    es_categoria = purrr::map_lgl(candidatas, ~ is.factor(datos[[.x]]) || is.character(datos[[.x]]))
  )
  info <- dplyr::filter(
    info,
    pct_faltante <= MAX_FALTANTES,
    n_unicos >= 2,
    !(es_categoria & n_unicos > 30),
    !(!es_categoria & n_unicos == nrow(datos))
  )
  predictores <- utils::head(info$variable, MAX_PREDICTORES)
}
if (length(predictores) < 2) stop("Quedaron menos de 2 predictores; revisa la configuración.")

datos <- datos[, c("objetivo", predictores)]

# Muestra estratificada para que la validación cruzada sea rápida
if (nrow(datos) > N_MAX) {
  set.seed(SEMILLA)
  datos <- datos |>
    dplyr::group_by(objetivo) |>
    dplyr::slice_sample(prop = N_MAX / nrow(datos)) |>
    dplyr::ungroup()
}

readr::write_csv(datos, "data/ena_puno_modelo.csv")
writeLines(predictores, "outputs/predictores.txt")
cat("Base lista: data/ena_puno_modelo.csv con", nrow(datos), "filas y", length(predictores), "predictores\n")
cat("Faltantes por columna (%):\n")
print(round(colMeans(is.na(datos)) * 100, 1))
