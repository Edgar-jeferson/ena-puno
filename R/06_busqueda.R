# 06. Búsqueda en todo el pipeline: forma de imputar y número de vecinos -------
source("R/funciones.R")
d <- dividir_datos()
malla <- tibble::tibble(neighbors = c(5, 15, 25, 45))

resultados <- purrr::map_dfr(c("mean", "median"), function(imp) {
  wf <- workflows::workflow() |>
    workflows::add_recipe(crear_receta(d$entrenamiento, escalar = TRUE, imputacion = imp)) |>
    workflows::add_model(modelo_knn(tune::tune()))
  tune::tune_grid(wf, resamples = d$pliegues, grid = malla, metrics = metricas) |>
    tune::collect_metrics() |>
    dplyr::mutate(imputacion = imp)
})
readr::write_csv(resultados, "outputs/busqueda_resultados.csv")

exact <- resultados |>
  dplyr::filter(.metric == "accuracy") |>
  dplyr::select(imputacion, neighbors, exactitud = mean)

tabla <- tidyr::pivot_wider(exact, names_from = neighbors, values_from = exactitud,
                            names_prefix = "k = ")
print(tabla)

mejor <- dplyr::slice_max(exact, exactitud, n = 1, with_ties = FALSE)
print(mejor)
saveRDS(mejor, "outputs/mejor_configuracion.rds")

g <- ggplot2::ggplot(exact, ggplot2::aes(x = factor(neighbors), y = imputacion, fill = exactitud)) +
  ggplot2::geom_tile() +
  ggplot2::geom_text(ggplot2::aes(label = round(exactitud, 3))) +
  ggplot2::scale_fill_gradient(low = "#E4F0F1", high = "#006B73") +
  ggplot2::labs(x = "k (vecinos)", y = "Imputación", title = "Búsqueda sobre todo el pipeline") +
  ggplot2::theme_minimal()
ggplot2::ggsave("outputs/busqueda_malla.png", g, width = 7, height = 3.5, dpi = 150)
