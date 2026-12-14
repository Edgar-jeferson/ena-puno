# Funciones auxiliares ---------------------------------------------------------
source("R/00_paquetes.R")
source("R/00_config.R")

dir.create("outputs", showWarnings = FALSE)
dir.create("data", showWarnings = FALSE)

# Busca la columna de departamento: la que tiene una etiqueta que contiene "PUNO"
encontrar_col_dpto <- function(datos, etiqueta) {
  candidatas <- names(datos)[vapply(datos, function(x) {
    lab <- attr(x, "labels")
    !is.null(lab) && any(grepl(etiqueta, names(lab), ignore.case = TRUE))
  }, logical(1))]
  prioritarias <- candidatas[grepl("dpto|depart|ccdd|region", candidatas, ignore.case = TRUE)]
  if (length(prioritarias) > 0) return(prioritarias[1])
  if (length(candidatas) > 0) return(candidatas[1])
  NA_character_
}

# Lee la ENA (.sav) y se queda con los registros de Puno
leer_ena_puno <- function() {
  if (!file.exists(ARCHIVO_ENA)) {
    stop("No encuentro el archivo ", ARCHIVO_ENA, ". Copia la base de la ENA en data-raw/ ",
         "y ajusta ARCHIVO_ENA en R/00_config.R")
  }
  datos <- haven::read_sav(ARCHIVO_ENA)
  datos <- purrr::modify_if(datos, is.character, haven::zap_empty)
  col <- if (!is.null(COL_DPTO)) COL_DPTO else encontrar_col_dpto(datos, ETIQUETA_DPTO)
  if (is.na(col) || !col %in% names(datos)) {
    stop("No pude identificar la columna de departamento. Escribe su nombre en COL_DPTO ",
         "(y el código de Puno en COD_DPTO) en R/00_config.R")
  }
  if (!is.null(COD_DPTO)) {
    es_puno <- as.character(haven::zap_labels(datos[[col]])) %in% as.character(COD_DPTO)
  } else {
    es_puno <- grepl(ETIQUETA_DPTO, as.character(haven::as_factor(datos[[col]])),
                     ignore.case = TRUE)
  }
  message("Columna de departamento: ", col, " | registros de Puno: ", sum(es_puno, na.rm = TRUE))
  if (sum(es_puno, na.rm = TRUE) == 0) stop("No encontré registros de Puno con esa columna.")
  datos[which(es_puno), ]
}

# Convierte columnas con etiquetas de SPSS en factores (pocas categorías) o números
limpiar_etiquetas <- function(datos) {
  purrr::modify(datos, function(x) {
    if (inherits(x, "haven_labelled")) {
      if (dplyr::n_distinct(x, na.rm = TRUE) <= 30) haven::as_factor(x) else haven::zap_labels(x)
    } else x
  })
}

# Lee la base preparada, separa entrenamiento y prueba y crea los pliegues
dividir_datos <- function() {
  datos <- readr::read_csv("data/ena_puno_modelo.csv", show_col_types = FALSE, guess_max = 10000)
  datos <- dplyr::mutate(datos, dplyr::across(where(is.character), as.factor))
  datos$objetivo <- factor(datos$objetivo, levels = c("si", "no"))
  set.seed(SEMILLA)
  particion <- rsample::initial_split(datos, prop = PROP_ENTRENAMIENTO, strata = objetivo)
  entrenamiento <- rsample::training(particion)
  prueba <- rsample::testing(particion)
  set.seed(SEMILLA)
  pliegues <- rsample::vfold_cv(entrenamiento, v = PLIEGUES, strata = objetivo)
  list(particion = particion, entrenamiento = entrenamiento, prueba = prueba, pliegues = pliegues)
}

# Receta de preprocesamiento (equivale al ColumnTransformer del curso):
# numéricas -> imputar + estandarizar; categóricas -> imputar moda + one-hot
crear_receta <- function(datos, escalar = TRUE, imputacion = c("median", "mean")) {
  imputacion <- match.arg(imputacion)
  rec <- recipes::recipe(objetivo ~ ., data = datos)
  rec <- if (imputacion == "median") {
    recipes::step_impute_median(rec, recipes::all_numeric_predictors())
  } else {
    recipes::step_impute_mean(rec, recipes::all_numeric_predictors())
  }
  rec <- recipes::step_impute_mode(rec, recipes::all_nominal_predictors())
  rec <- recipes::step_novel(rec, recipes::all_nominal_predictors())
  if (escalar) rec <- recipes::step_normalize(rec, recipes::all_numeric_predictors())
  rec <- recipes::step_dummy(rec, recipes::all_nominal_predictors())
  recipes::step_zv(rec, recipes::all_predictors())
}

modelo_knn <- function(vecinos = 15) {
  parsnip::nearest_neighbor(neighbors = !!vecinos) |>
    parsnip::set_engine("kknn") |>
    parsnip::set_mode("classification")
}

metricas <- yardstick::metric_set(yardstick::accuracy, yardstick::roc_auc)
