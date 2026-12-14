# Instala (si faltan) y carga los paquetes del proyecto -----------------------
paquetes <- c(
  "haven", "dplyr", "tidyr", "purrr", "readr", "tibble", "ggplot2",
  "naniar", "rsample", "recipes", "parsnip", "workflows", "tune",
  "yardstick", "dials", "kknn", "class"
)
faltan <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltan) > 0) install.packages(faltan)
invisible(lapply(paquetes, library, character.only = TRUE))
