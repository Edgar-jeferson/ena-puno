# 03. Análisis de datos faltantes ----------------------------------------------
source("R/funciones.R")
datos <- readr::read_csv("data/ena_puno_modelo.csv", show_col_types = FALSE, guess_max = 10000)

resumen <- naniar::miss_var_summary(datos)
readr::write_csv(resumen, "outputs/faltantes_resumen.csv")
print(resumen, n = 40)

g1 <- naniar::gg_miss_var(datos, show_pct = TRUE)
ggplot2::ggsave("outputs/faltantes_por_variable.png", g1, width = 8, height = 6, dpi = 150)

muestra <- dplyr::slice_sample(datos, n = min(300, nrow(datos)))
g2 <- naniar::vis_miss(muestra)
ggplot2::ggsave("outputs/faltantes_patron.png", g2, width = 9, height = 6, dpi = 150)

# ¿Faltar depende de lo observado? Si el faltante se asocia con la variable objetivo,
# no es MCAR (completamente al azar) y conviene acompañar la imputación con cuidado.
vars <- resumen$variable[resumen$pct_miss > 0 & resumen$pct_miss < 95]
vars <- utils::head(vars, 10)
mecanismo <- purrr::map_dfr(vars, function(v) {
  falta <- is.na(datos[[v]])
  p <- tryCatch(suppressWarnings(stats::chisq.test(table(falta, datos$objetivo))$p.value),
                error = function(e) NA_real_)
  tibble::tibble(variable = v, pct_faltante = round(mean(falta) * 100, 1),
                 p_asociacion_con_objetivo = signif(p, 3))
})
readr::write_csv(mecanismo, "outputs/mecanismo_faltantes.csv")
print(mecanismo)
cat("\nUn p-valor pequeño (< 0.05) indica que faltar se asocia con la variable objetivo:\n",
    "el mecanismo no sería MCAR (probablemente MAR). Anótalo en la interpretación.\n")
