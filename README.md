# Preprocesamiento con pipelines en R: ENA de Puno

Tarea de video del curso **Ciencia de Datos 2026-II** (FINESI, UNA Puno).
Autor: Edgar Jeferson Cusihuaman Gárate.

Este repositorio aplica con datos reales de la **Encuesta Nacional Agropecuaria (ENA) 2014-2025, productores de Puno**, las ideas del tema *Preprocesamiento con pipelines*: imputar faltantes, estandarizar variables numéricas, codificar categorías, armar un pipeline, evitar la fuga de información y validar todo el procedimiento con validación cruzada.

## Pregunta del ejemplo

[Completar: qué se quiere predecir y por qué, por ejemplo «¿Se puede predecir si un productor puntano ... a partir de sus características?».]

Variable objetivo (binaria): [completar con la variable elegida y qué valores cuentan como «sí»].

## Datos

- Fuente: microdatos de la ENA del INEI (Perú), 2014-2025, nivel de productor.
- La base original (`.sav`) no se sube por su tamaño. Se coloca en `data-raw/` (ver `data-raw/LEEME.md`).
- `data/ena_puno_modelo.csv` es la base ya filtrada a Puno, con la variable objetivo y los predictores que usa el análisis. Con ese archivo se puede reproducir todo desde el paso 03 sin la base original.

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

Se completan con lo que generan los scripts (carpeta `outputs/`).

| Modelo | Exactitud en validación cruzada |
|---|---|
| KNN sin escalar | [completar] |
| KNN con escalado dentro del pipeline | [completar] |
| Regresión logística | [completar] |
| KNN con búsqueda (imputación y k) | [completar] |

Exactitud del modelo final en el conjunto de prueba: [completar] (`outputs/resultados_prueba.csv`).

## Interpretación

- **Faltantes:** [completar con el porcentaje de faltantes, las columnas más afectadas y qué mecanismo parece (MCAR, MAR o MNAR) según `outputs/mecanismo_faltantes.csv`].
- **Escalado:** [completar: si escalar mejoró el KNN y por qué, ya que el KNN se basa en distancias].
- **Búsqueda:** [completar: mejor imputación y mejor k, y si la diferencia es grande o pequeña].
- **Prueba final:** [completar: comparar con la validación cruzada y comentar la matriz de confusión].
- **Fuga de información:** con 50 observaciones y 5000 variables de puro ruido, elegir variables con todos los datos antes de validar da una exactitud casi perfecta, y hacerlo dentro de cada pliegue da una cercana al azar (`outputs/fuga_ruido_puro.csv`).

## Referencias

- Buitinck, L. et al. (2013). API design for machine learning software: experiences from the scikit-learn project. https://arxiv.org/abs/1309.0238
- Hastie, T., Tibshirani, R. y Friedman, J. (2009). *The elements of statistical learning* (2.ª ed.). Springer.
- Kaufman, S., Rosset, S., Perlich, C. y Stitelman, O. (2012). Leakage in data mining. *ACM TKDD, 6*(4). https://doi.org/10.1145/2382577.2382579
- Little, R. J. A. y Rubin, D. B. (2019). *Statistical analysis with missing data* (3.ª ed.). Wiley.
- Torres Cruz, F. (2026). *Preprocesamiento con pipelines* (lectura y diapositivas del curso). UNA Puno.
