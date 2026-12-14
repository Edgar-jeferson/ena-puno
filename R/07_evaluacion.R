# 07. Evaluación final en el conjunto de prueba (se usa una sola vez) ----------
source("R/funciones.R")
d <- dividir_datos()
mejor <- readRDS("outputs/mejor_configuracion.rds")

armar <- function(escalar, vecinos, imputacion) {
  workflows::workflow() |>
    workflows::add_recipe(crear_receta(d$entrenamiento, escalar = escalar, imputacion = imputacion)) |>
    workflows::add_model(modelo_knn(vecinos))
}
evaluar_prueba <- function(wf, nombre) {
  ajuste <- tune::last_fit(wf, split = d$particion, metrics = metricas)
  list(
    metricas = tune::collect_metrics(ajuste) |> dplyr::mutate(modelo = nombre),
    pred     = tune::collect_predictions(ajuste)
  )
}

base   <- evaluar_prueba(armar(FALSE, 15, "median"), "KNN sin escalar (k = 15)")
escala <- evaluar_prueba(armar(TRUE, 15, "median"), "KNN con escalado (k = 15)")
final  <- evaluar_prueba(armar(TRUE, mejor$neighbors, mejor$imputacion),
                         paste0("KNN final (k = ", mejor$neighbors, ", imputación ", mejor$imputacion, ")"))

tabla <- dplyr::bind_rows(base$metricas, escala$metricas, final$metricas) |>
  dplyr::select(modelo, .metric, .estimate)
readr::write_csv(tabla, "outputs/resultados_prueba.csv")
print(tabla)

matriz <- yardstick::conf_mat(final$pred, truth = objetivo, estimate = .pred_class)
print(matriz)
g <- ggplot2::autoplot(matriz, type = "heatmap") + ggplot2::labs(title = "Matriz de confusión (prueba)")
ggplot2::ggsave("outputs/matriz_confusion.png", g, width = 5, height = 4.5, dpi = 150)
