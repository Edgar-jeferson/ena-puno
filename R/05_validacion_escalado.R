# 05. Validación cruzada: con y sin escalado ------------------------------------
# Todo el preprocesamiento se reajusta dentro de cada pliegue (no hay fuga).
source("R/funciones.R")
d <- dividir_datos()

armar <- function(escalar, modelo) {
  workflows::workflow() |>
    workflows::add_recipe(crear_receta(d$entrenamiento, escalar = escalar)) |>
    workflows::add_model(modelo)
}
evaluar <- function(wf, nombre) {
  tune::fit_resamples(wf, resamples = d$pliegues, metrics = metricas) |>
    tune::collect_metrics() |>
    dplyr::mutate(modelo = nombre)
}

comparacion <- dplyr::bind_rows(
  evaluar(armar(FALSE, modelo_knn(15)), "KNN sin escalar"),
  evaluar(armar(TRUE,  modelo_knn(15)), "KNN con pipeline (escalado)"),
  evaluar(armar(TRUE, parsnip::logistic_reg() |> parsnip::set_engine("glm")), "Regresión logística")
)
readr::write_csv(comparacion, "outputs/comparacion_escalado.csv")

tabla <- comparacion |>
  dplyr::filter(.metric == "accuracy") |>
  dplyr::select(modelo, exactitud = mean, error_estandar = std_err)
print(tabla)

g <- ggplot2::ggplot(tabla, ggplot2::aes(x = reorder(modelo, exactitud), y = exactitud)) +
  ggplot2::geom_col(fill = "#3E8E96") +
  ggplot2::geom_text(ggplot2::aes(label = round(exactitud, 3)), vjust = -0.4) +
  ggplot2::labs(x = NULL, y = "Exactitud (validación cruzada)",
                title = "Efecto del escalado dentro del pipeline") +
  ggplot2::theme_minimal()
ggplot2::ggsave("outputs/comparacion_escalado.png", g, width = 8, height = 5, dpi = 150)
