# 08. Fuga de información por selección de variables (experimento del curso) ---
# 50 observaciones y 5000 variables de puro ruido: el acierto real es ~0.5.
set.seed(5)
library(class)
n <- 50; p <- 5000; k_var <- 100; pliegues <- 5
X <- matrix(rnorm(n * p), nrow = n, ncol = p)
y <- factor(rep(c(0, 1), each = n / 2))

# pliegues estratificados
fold <- integer(n)
for (cl in levels(y)) fold[y == cl] <- sample(rep(seq_len(pliegues), length.out = sum(y == cl)))

seleccionar <- function(X, y, k) {
  puntaje <- abs(suppressWarnings(stats::cor(X, as.numeric(y))))
  puntaje[is.na(puntaje)] <- 0
  order(puntaje, decreasing = TRUE)[seq_len(k)]
}
exactitud <- function(Xtr, ytr, Xte, yte) mean(class::knn(Xtr, Xte, ytr, k = 1) == yte)

# INCORRECTO: se eligen las variables con TODOS los datos y luego se valida
sel_todas <- seleccionar(X, y, k_var)
acc_fuga <- mean(vapply(seq_len(pliegues), function(f) {
  tr <- fold != f
  exactitud(X[tr, sel_todas], y[tr], X[!tr, sel_todas], y[!tr])
}, numeric(1)))

# CORRECTO: la selección se repite dentro de cada pliegue (solo con el entrenamiento)
acc_correcto <- mean(vapply(seq_len(pliegues), function(f) {
  tr <- fold != f
  sel <- seleccionar(X[tr, ], y[tr], k_var)
  exactitud(X[tr, sel], y[tr], X[!tr, sel], y[!tr])
}, numeric(1)))

resultado <- data.frame(version = c("Con fuga (incorrecto)", "Sin fuga (correcto)"),
                        exactitud = round(c(acc_fuga, acc_correcto), 2))
print(resultado)
dir.create("outputs", showWarnings = FALSE)
write.csv(resultado, "outputs/fuga_ruido_puro.csv", row.names = FALSE)
cat("\nCon fuga el modelo parece acertar casi todo, aunque los datos son puro ruido.\n",
    "Dentro del pipeline (sin fuga) la exactitud es cercana al azar (0.5).\n")
