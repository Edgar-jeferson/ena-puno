# Preprocesamiento con pipelines en R: ENA de Puno

Tarea de video del curso **Ciencia de Datos 2026-II** (FINESI, UNA Puno).
Autor: Edgar Jeferson Cusihuaman Gárate.

Este repositorio aplica con datos reales de la **Encuesta Nacional Agropecuaria (ENA) 2014-2025, productores de Puno**, las ideas del tema *Preprocesamiento con pipelines*: imputar faltantes, estandarizar variables numéricas, codificar categorías, armar un pipeline, evitar la fuga de información y validar todo el procedimiento con validación cruzada.

## Pregunta del ejemplo

¿Se puede predecir si un productor agropecuario de Puno usó fertilizantes a partir de sus características (edad, educación, tamaño del hogar, parcelas, riego, crédito, capacitación, etc.)? Saber qué perfil adopta fertilizantes ayuda a pensar a quién llegan (o no) los programas de asistencia técnica.

Variable objetivo (binaria): `fertiliz` (usó fertilizantes). «Sí» = valor 1; «no» = valor 0. En Puno son 4 819 «sí» y 11 596 «no» de 16 415 productores (29,4 % «sí»).

## Datos

- Fuente: microdatos de la ENA del INEI (Perú), 2014-2025, nivel de productor.
- La base original (`.sav`) no se sube por su tamaño. Se coloca en `data-raw/` (ver `data-raw/LEEME.md`).
- `data/ena_puno_modelo.csv` es la base ya filtrada a Puno (departamento `"21"`), con la variable objetivo y los 16 predictores que usa el análisis. Es una muestra estratificada de 9 999 de los 16 415 productores de Puno, para que la validación cruzada sea rápida. Con ese archivo se puede reproducir todo desde el paso 03 sin la base original.
- Se excluyó `peso` (factor de expansión) porque no es una característica del productor.

## Estructura

```
R/00_paquetes.R             paquetes del proyecto
R/00_config.R               configuración (archivo, variable objetivo, parámetros)
R/funciones.R               funciones: lectura, receta de preprocesamiento, modelo
R/01_explorar.R             diccionario de variables y candidatas a variable objetivo
R/02_preparar_datos.R       filtro de Puno, variable objetivo y predictores
R/03_faltantes.R            análisis de datos faltantes (patrón y mecanismo)
R/04_pipeline.R             receta (fit/transform) y pipeline
R/05_validacion_escalado.R  validación cruzada con y sin escalado
R/06_busqueda.R             búsqueda de imputación (media/mediana) y número de vecinos
R/07_evaluacion.R           evaluación final en el conjunto de prueba
R/08_fuga.R                 experimento de fuga de información con ruido puro
R/ejecutar_todo.R           ejecuta todo en orden
outputs/                    tablas y gráficos que genera el análisis
```

## Cómo reproducirlo

Requisitos: R 4.1 o superior y Positron (o RStudio). Los paquetes se instalan solos la primera vez.

1. Abre la carpeta del proyecto en Positron (el directorio de trabajo debe ser la raíz del repositorio).
2. **Reproducir desde la base filtrada (sin el `.sav`)**: ejecuta en este orden `R/03_faltantes.R`, `R/04_pipeline.R`, `R/05_validacion_escalado.R`, `R/06_busqueda.R`, `R/07_evaluacion.R` y `R/08_fuga.R`.
3. **Reproducir desde la ENA original**:
   1. Copia el `.sav` en `data-raw/` y ajusta `ARCHIVO_ENA` en `R/00_config.R`.
   2. Ejecuta `R/01_explorar.R` y revisa `outputs/diccionario_variables.csv`.
   3. Completa `TARGET_VAR` y `TARGET_UNO` en `R/00_config.R`.
   4. Ejecuta `R/02_preparar_datos.R` y luego los scripts 03 a 08, o simplemente `source("R/ejecutar_todo.R")`.

La semilla está fija (`SEMILLA` en `R/00_config.R`), por lo que los resultados son reproducibles.

## El pipeline

Equivalencias con el curso (scikit-learn) en tidymodels:

| Curso | Aquí |
|---|---|
| `Pipeline` | `workflow()` |
| `ColumnTransformer` | `recipe()` con selectores de columnas |
| `SimpleImputer` | `step_impute_median()`, `step_impute_mean()`, `step_impute_mode()` |
| `StandardScaler` | `step_normalize()` |
| `OneHotEncoder(handle_unknown)` | `step_novel()` + `step_dummy()` |
| `fit` / `transform` | `prep()` / `bake()` |
| `StratifiedKFold` | `vfold_cv(strata = ...)` |
| `GridSearchCV` | `tune_grid()` |

Pasos de la receta: imputar numéricas (mediana o media), imputar categóricas (moda), manejar categorías nuevas, estandarizar numéricas, convertir categorías en variables dummy y eliminar columnas constantes. Todo se aprende solo con el entrenamiento y se reajusta en cada pliegue de la validación cruzada.

## Resultados

Los números salen de los scripts (carpeta `outputs/`). Validación cruzada de 5 pliegues sobre el 80 % de entrenamiento (7 999 filas).

| Modelo | Exactitud en validación cruzada |
|---|---|
| KNN sin escalar (k = 15) | 0,678 |
| KNN con escalado dentro del pipeline (k = 15) | 0,676 |
| Regresión logística | 0,707 |
| KNN con búsqueda (mediana, k = 45) | 0,698 |

Exactitud del modelo final (KNN, mediana, k = 45) en el conjunto de prueba (2 000 filas): **0,690**, con AUC de 0,630 (`outputs/resultados_prueba.csv`).

Referencia importante: responder siempre «no» acierta 70,7 % en la prueba (1 413 de 2 000). Ningún KNN supera esa referencia y la regresión logística (0,707 en validación cruzada) apenas la iguala.

## Interpretación

- **Faltantes:** casi no hay. Solo `parcelas` (22 filas, 0,22 %) y `lengua_originaria` (4 filas, 0,04 %) tienen valores faltantes; el resto de columnas está completo. En `parcelas`, el faltante se asocia con la variable objetivo (p = 0,020), lo que sugiere que no es MCAR sino probablemente MAR; con solo 22 casos la evidencia es débil. En `lengua_originaria` no hay asociación (p = 1), pero con 4 casos el contraste no es concluyente (`outputs/mecanismo_faltantes.csv`). Por la poca cantidad, la imputación casi no influye en los resultados.
- **Escalado:** no mejoró. El KNN sin escalar tuvo 0,678 y con escalado 0,676; la diferencia (0,002) es menor que el error estándar (≈ 0,004). Aunque el KNN usa distancias y en teoría el escalado importa, aquí 12 de los 16 predictores son categorías (casi todas sí/no) que pasan a variables 0/1 y solo 4 son numéricos (`anio`, `edad`, `tam_hogar`, `parcelas`), así que el efecto es pequeño. Lo importante del pipeline es que el escalado se aprende solo con el entrenamiento de cada pliegue.
- **Búsqueda:** la imputación casi no cambia nada (mediana 0,698 y media 0,697 con k = 45). Lo que sí importa es k: sube de 0,650 (k = 5) a 0,698 (k = 45). El mejor valor está en el borde de la malla, así que un k mayor podría rendir algo más; las mejoras son pequeñas.
- **Prueba final:** 0,690 en la prueba frente a 0,698 en validación cruzada, es decir, resultados consistentes y sin señales de sobreajuste. Sin embargo, la matriz de confusión muestra que el modelo casi siempre responde «no»: de 587 productores que sí usaron fertilizantes solo detecta 53 (9 %), y falla 87 de los 1 413 que no (`outputs/matriz_confusion.png`). Con AUC entre 0,60 y 0,63, las características disponibles predicen poco; la exactitud no supera la referencia de 70,7 %.
- **Fuga de información:** con 50 observaciones y 5000 variables de puro ruido, elegir variables con todos los datos antes de validar da una exactitud casi perfecta, y hacerlo dentro de cada pliegue da una cercana al azar (`outputs/fuga_ruido_puro.csv`).

## Referencias

- Buitinck, L. et al. (2013). API design for machine learning software: experiences from the scikit-learn project. https://arxiv.org/abs/1309.0238
- Hastie, T., Tibshirani, R. y Friedman, J. (2009). *The elements of statistical learning* (2.ª ed.). Springer.
- Kaufman, S., Rosset, S., Perlich, C. y Stitelman, O. (2012). Leakage in data mining. *ACM TKDD, 6*(4). https://doi.org/10.1145/2382577.2382579
- Little, R. J. A. y Rubin, D. B. (2019). *Statistical analysis with missing data* (3.ª ed.). Wiley.
- Torres Cruz, F. (2026). *Preprocesamiento con pipelines* (lectura y diapositivas del curso). UNA Puno.
