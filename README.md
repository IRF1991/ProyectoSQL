# Análisis Demográfico: Nacimientos, Defunciones y Matrimonios en Andalucía y España (2010-2024)

### Enlace a presentación: https://drive.google.com/file/d/1J7uP1wA63uCriP0BZyHtith79mck8mAm/view?usp=sharing

### Descripción general:

Este proyecto tiene como objetivo analizar la evolución de los nacimientos, defunciones y matrimonios en Andalucía y España desde 2010 hasta 2024. Se realiza una comparación directa entre ambas regiones, permitiendo extraer tendencias, ratios y conclusiones sobre la dinámica demográfica reciente.

El análisis se apoya en un modelo relacional robusto, consultas SQL avanzadas y una estructura de datos limpia y documentada. El proyecto está orientado tanto a la práctica profesional como a la divulgación de resultados claros y comprensibles

### Estructura del proyecto

01_schema.sql

Definición del modelo relacional, con comentarios explicativos sobre claves primarias, foráneas y restricciones. Incluye una tabla de hechos principal y varias tablas de dimensiones, siguiendo buenas prácticas de normalización.

02_data_*.sql

Los datos han sido tomados del Instituto Nacional de Estadística: https://www.ine.es/
Se encuentra en los archivos matrimonios.csv, muertes.csv y nacimientos.csv
Los datos han sido pasados a archivos .sql desde los archivos csv a través del script insert-csv-script.py
Posteriormente se ha realizado una limpieza de algunos datos a través de Copilot antes de su insersción

Scripts de inserción de datos, organizados por temática:

Nacimientos (Andalucía y España)
Defunciones (Andalucía y España)
Matrimonios (Andalucía y España)
Dim_Periodo (Usado cómo FK)

Cada sección está claramente delimitada y documentada para facilitar la comprensión y reutilización.

03_eda.sql

Análisis exploratorio de datos (EDA) y consultas comparativas. Incluye:

Archivos CSV originales y scripts de carga automatizada.
Inspección y limpieza de datos
Cálculo de ratios y tendencias anuales
Comparativas directas entre Andalucía y España
Uso de índices, vistas y funciones para optimizar el análisis
datasets y scripts

### Principales funcionalidades y análisis

Comparativa anual de nacimientos, defunciones y matrimonios entre Andalucía y España.

Cálculo de ratios de evolución y diferencias porcentuales año a año.

Consultas avanzadas con CTEs, funciones, vistas y agregaciones.

Índices para optimizar el rendimiento de las consultas más frecuentes.

### Ejecución y uso

Ejecuta 01_schema.sql para crear la estructura de la base de datos.

Carga los datos con los scripts 02_data_*.sql.

Realiza el análisis y explora los resultados con 03_eda.sql.

Consulta las vistas y funciones para obtener resúmenes y métricas clave.

### Conclusiones del proyecto

**Tendencia demográfica**: A lo largo del periodo 2010-2024, se observa una clara tendencia al descenso en el número de nacimientos tanto en Andalucía como en España, mientras que las defunciones muestran una tendencia al alza, especialmente a partir de 2020, coincidiendo con la pandemia.

**Evolución de la edad de maternidad**: La edad más frecuente de maternidad ha ido aumentando progresivamente. En Andalucía, la media pasó de 32 años en 2010-2013 a 33 años en 2014-2021, alcanzando los 34 años a partir de 2022. En España, el aumento de la edad media de maternidad se produjo antes y se mantiene más estable en torno a los 34-35 años.

**Comparativa regional**: Andalucía representa aproximadamente entre el 13% y el 15% de los nacimientos y defunciones de toda España, con ligeras variaciones anuales. Las tendencias demográficas de Andalucía siguen la pauta nacional, aunque con ligeros cambios en algunos años.

**Impacto de la pandemia**: El año 2020 marca un punto de inflexión, con un aumento significativo de las defunciones y una caída de los nacimientos, lo que se traduce en un saldo vegetativo negativo tanto en Andalucía como en el conjunto de España, llegando a haber un ratio de variación negativa en España del 44,67% por la caída de nacimientos y alza de defunciones.

**Ratios y saldos vegetativos**: Desde 2018, el número de defunciones supera al de nacimientos en Andalucía, consolidando una tendencia de saldo vegetativo negativo que se acentúa en los años posteriores. En España, este fenómeno se produce de forma similar, aunque con mayor intensidad relativa.

**Diferencias por sexo**: El exceso de defunciones masculinas respecto a las femeninas se mantiene estable en torno al 7-10% anual, reflejando una mayor mortalidad masculina en todos los grupos de edad y durante todos los años desde 2010 hasta 2024.

**Matrimonios**: El número de matrimonios muestra una tendencia descendente, con una recuperación parcial tras la pandemia. Andalucía sigue una evolución similar a la nacional, representando en torno al 15% del total de matrimonios en España. También se puede ver la tendencia a la baja de nacimientos por matrimonio en España desde el año 2010, siendo esta constantemente descendiente.

**Conclusión general**: El análisis pone de manifiesto el envejecimiento progresivo de la población, la caída de la natalidad y el impacto coyuntural de la pandemia en la demografía reciente. Estos resultados pueden servir de base para la toma de decisiones en políticas sociales, sanitarias y de planificación familiar.