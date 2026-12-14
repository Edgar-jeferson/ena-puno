# 04. Receta de preprocesamiento y pipeline (workflow) --------------------------
# fit aprende con el entrenamiento (prep); transform aplica lo aprendido (bake).
source("R/funciones.R")
d <- dividir_datos()

receta <- crear_receta(d$entrenamiento, escalar = TRUE, imputacion = "median")
receta_ajustada <- recipes::prep(receta, training = d$entrenamiento)   # fit
print(receta_ajustada)

entrenamiento_proc <- recipes::bake(receta_ajustada, new_data = NULL)    # transform (entrenamiento)
prueba_proc        <- recipes::bake(receta_ajustada, new_data = d$prueba) # transform (datos nuevos)

cat("\nAntes del preprocesamiento: ", ncol(d$entrenamiento) - 1, "predictores y",
    sum(is.na(d$entrenamiento)), "faltantes\n")
cat("Después: ", ncol(entrenamiento_proc) - 1, "columnas numéricas y",
    sum(is.na(entrenamiento_proc)), "faltantes\n")

# Las numéricas estandarizadas deben quedar con media ~0 y desviación ~1 en el entrenamiento
numericas <- names(d$entrenamiento)[vapply(d$entrenamiento, is.numeric, logical(1))]
numericas <- intersect(numericas, names(entrenamiento_proc))
if (length(numericas) > 0) {
  chequeo <- tibble::tibble(
    variable = numericas,
    media    = round(vapply(entrenamiento_proc[numericas], mean, numeric(1)), 3),
    desv_est = round(vapply(entrenamiento_proc[numericas], stats::sd, numeric(1)), 3)
  )
  print(chequeo, n = 40)
  readr::write_csv(chequeo, "outputs/chequeo_estandarizacion.csv")
}

readr::write_csv(utils::head(d$entrenamiento, 20), "outputs/muestra_antes.csv")
readr::write_csv(utils::head(entrenamiento_proc, 20), "outputs/muestra_despues.csv")

# Pipeline = receta + modelo en un solo objeto
pipeline <- workflows::workflow() |>
  workflows::add_recipe(crear_receta(d$entrenamiento, TRUE)) |>
  workflows::add_model(modelo_knn(15))
print(pipeline)
