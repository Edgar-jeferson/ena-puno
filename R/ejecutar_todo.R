# Ejecuta el análisis completo, en orden ---------------------------------------
# Antes: copia el .sav en data-raw/ y completa R/00_config.R (ver README).
for (script in c("R/01_explorar.R", "R/02_preparar_datos.R", "R/03_faltantes.R",
                 "R/04_pipeline.R", "R/05_validacion_escalado.R", "R/06_busqueda.R",
                 "R/07_evaluacion.R", "R/08_fuga.R")) {
  cat("\n=====", script, "=====\n")
  source(script, echo = FALSE)
}
