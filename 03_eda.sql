USE ProyectoSQL;

/* ====================================================================
								Índices
======================================================================= */

-- Los patrones más repetidos del proyecto son los filtros y agrupaciones por periodo, tanto en nacimientos cómo en defunciones, además de usarlo para la mayoría de los JOIN
-- Se utilizan la misma cantidad de veces, tanto los nacimientos y defunciones de Andalucía, cómo los totales (España)
-- Además de periodo, también es recurrente usar sexo y edad para filtrar muchos datos relacionados

CREATE INDEX idx_nacimientos_andalucia_periodo_sexo_edad_mes
ON nacimientos_andalucia(periodo, sexo, edad_madre);

CREATE INDEX idx_defunciones_andalucia_periodo_sexo_rango
ON defunciones_andalucia(periodo, sexo, rango_edad);

CREATE INDEX idx_nacimientos_total_periodo_sexo_edad_mes
ON nacimientos_total(periodo, sexo, edad_madre);

CREATE INDEX idx_defunciones_total_periodo_sexo_rango
ON defunciones_total(periodo, sexo, rango_edad);

/* ====================================================================
				Inspección inicial de datos
======================================================================= */

-- Visión del número de registros que hay en cada tabla
SELECT "Nacimientos Andalucía", COUNT(*) FROM nacimientos_andalucia
UNION ALL
SELECT "Nacimientos totales", COUNT(*) FROM nacimientos_totales
UNION ALL
SELECT "Defunciones Andalucía", COUNT(*) FROM defunciones_andalucia
UNION ALL
SELECT "Defunciones totales", COUNT(*) FROM defunciones_totales
UNION ALL
SELECT "Matrimonios Andalucía", COUNT(*) FROM matrimonios_andalucia
UNION ALL
SELECT "Matrimonios totales", COUNT(*) FROM matrimonios_totales;

-- Se analiza la estructura de las tablas a través de DESCRIBE
DESCRIBE nacimientos_andalucia;
DESCRIBE nacimientos_totales;
DESCRIBE defunciones_andalucia;
DESCRIBE defunciones_totales;
DESCRIBE matrimonios_andalucia;
DESCRIBE matrimonios_totales;

-- Se saca una muestra de cada tabla
SELECT * FROM nacimientos_andalucia LIMIT 5;
SELECT * FROM nacimientos_totales LIMIT 5;
SELECT * FROM defunciones_andalucia LIMIT 5;
SELECT * FROM defunciones_totales LIMIT 5;
SELECT * FROM matrimonios_andalucia LIMIT 5;
SELECT * FROM matrimonios_totales LIMIT 5;


/* ====================================================================
						UPDDATE de datos
======================================================================= */

-- Quiero tenerlos datos de mes_nacimiento en numérico dentro de las tablas "nacimientos_andalucia" y "nacimientos_totales"
-- Se creará una columna nueva en esas tablas llamada "mes_nacimiento_num"
-- Cada mes se asignará a su respectivo número
-- El campo "Total" se convertirá en NULL, ya que existe el campo período que contiene el año completo
-- Esto servirá para facilitar la consulta y comparación de datos, manteniendo la estructura original

SELECT DISTINCT mes_nacimiento
FROM nacimientos_andalucia
ORDER BY mes_nacimiento;

SELECT DISTINCT mes_nacimiento
FROM nacimientos_totales
ORDER BY mes_nacimiento;

ALTER TABLE nacimientos_andalucia
ADD COLUMN mes_nacimiento_num TINYINT UNSIGNED;

ALTER TABLE nacimientos_totales
ADD COLUMN mes_nacimiento_num TINYINT UNSIGNED;

UPDATE nacimientos_andalucia
SET mes_nacimiento_num = CAST(
  CASE mes_nacimiento
    WHEN 'Enero' THEN 1
    WHEN 'Febrero' THEN 2
    WHEN 'Marzo' THEN 3
    WHEN 'Abril' THEN 4
    WHEN 'Mayo' THEN 5
    WHEN 'Junio' THEN 6
    WHEN 'Julio' THEN 7
    WHEN 'Agosto' THEN 8
    WHEN 'Septiembre' THEN 9
    WHEN 'Octubre' THEN 10
    WHEN 'Noviembre' THEN 11
    WHEN 'Diciembre' THEN 12
    ELSE NULL
  END AS UNSIGNED
);

UPDATE nacimientos_totales
SET mes_nacimiento_num = CAST(
  CASE mes_nacimiento
    WHEN 'Enero' THEN 1
    WHEN 'Febrero' THEN 2
    WHEN 'Marzo' THEN 3
    WHEN 'Abril' THEN 4
    WHEN 'Mayo' THEN 5
    WHEN 'Junio' THEN 6
    WHEN 'Julio' THEN 7
    WHEN 'Agosto' THEN 8
    WHEN 'Septiembre' THEN 9
    WHEN 'Octubre' THEN 10
    WHEN 'Noviembre' THEN 11
    WHEN 'Diciembre' THEN 12
    ELSE NULL
  END AS UNSIGNED
);

SELECT DISTINCT mes_nacimiento_num
FROM nacimientos_andalucia
ORDER BY mes_nacimiento_num;

SELECT DISTINCT mes_nacimiento_num
FROM nacimientos_totales
ORDER BY mes_nacimiento_num;

-- Reordeno las columnas por limpieza
ALTER TABLE nacimientos_andalucia
MODIFY COLUMN mes_nacimiento_num INT AFTER mes_nacimiento;

ALTER TABLE nacimientos_totales
MODIFY COLUMN mes_nacimiento_num INT AFTER mes_nacimiento;

/* ====================================================================
				 Comprobación de veracidad de datos
======================================================================= */

-- Compruebo que no haya valores nulos en los campos que se usarán principalmente para el análisis
-- Se puede ver que no hay ningún valor nulo

SELECT 
    COUNT(*) AS "total_registros",
    SUM(periodo IS NULL) AS "años_nulos",
    SUM(Total IS NULL) AS "totales_nulos"
FROM
    nacimientos_andalucia;

SELECT 
    COUNT(*) AS "total_registros",
    SUM(periodo IS NULL) AS "años_nulos",
    SUM(Total IS NULL) AS "totales_nulos"
FROM
    nacimientos_totales;
    
SELECT 
    COUNT(*) AS "total_registros",
    SUM(periodo IS NULL) AS "años_nulos",
    SUM(Total IS NULL) AS "totales_nulos"
FROM
	defunciones_andalucia;

SELECT 
    COUNT(*) AS "total_registros",
    SUM(periodo IS NULL) AS "años_nulos",
    SUM(Total IS NULL) AS "totales_nulos"
FROM
    defunciones_totales;
    
SELECT 
    COUNT(*) AS "total_registros",
    SUM(periodo IS NULL) AS "años_nulos",
    SUM(Total IS NULL) AS "totales_nulos"
FROM
    matrimonios_andalucia;
    
SELECT 
    COUNT(*) AS "total_registros",
    SUM(periodo IS NULL) AS "años_nulos",
    SUM(Total IS NULL) AS "totales_nulos"
FROM
    matrimonios_totales;


-- Al hacer la suma de todos los datos de 2024, salen los mismos resultados que el registro del total de 2024
-- Con esta muestra se comprueba la veracidad y fiabilidad de los datos

SELECT * FROM nacimientos_andalucia WHERE id = 1; -- Nacimientos totales en 2024 = 60129

SELECT "Nacimientos", SUM(Total) AS Total
FROM nacimientos_andalucia 
WHERE periodo = 2024 
AND edad_madre = "Todas" 
AND sexo = "Total" 
AND mes_nacimiento_num IS NOT NULL; -- El total de la suma sale 60129


/* ====================================================================
			Análisis explorativo y comparativo de datos
======================================================================= */

-- Actualmente, las ids de las tablas con una misma raíz (nacimientos, matrimonios, defunciones) coinciden siempre en valores por cada columna correspondiente
-- En nacimientos_andalucia y nacimientos_totales, los registros de edad_madre, mes_nacimiento, mes_nacimiento_num, sexo y periodo siempre coincidirán por id
-- Esto permite realizar JOINs directos entre estas tablas de manera más eficiente y rápida


-- Comparativa de los nacimientos totales en Andalucía y España desde el Año 2010 hasta el año 2024
-- Utiliza CTEs para seleccionar los registros de cada año y LEFT JOIN para unir ambas regiones por id
-- Calcula el porcentaje que representan los nacimientos de Andalucía respecto al total nacional cada año
-- Es útil para analizar la proporción de nacimientos en Andalucía frente a España y detectar tendencias regionales
WITH nacimientos_andalucia AS (
  SELECT id, periodo, total
  FROM nacimientos_andalucia
  WHERE id BETWEEN 1 AND 15
),
nacimientos_totales AS (
  SELECT id, periodo, total
  FROM nacimientos_totales
  WHERE id BETWEEN 1 AND 15
)
SELECT 
  na.periodo AS "Año",
  nt.total AS "Nacimientos_España",
  na.total AS "Nacimientos_Andalucía",
  CONCAT(ROUND(na.total / nt.total * 100, 2), '%') AS 'Porcentaje_Andalucia'
FROM nacimientos_andalucia na
LEFT JOIN nacimientos_totales nt
  ON na.id = nt.id
ORDER BY na.periodo;


-- Comparativa de los matrimonios totales en Andalucía y España desde el Año 2010 hasta el año 2024
-- Se agrega la columna "Porcentaje_Andalucia"
-- Se ordena por mayor porcentaje de matrimonios en la comparativa
-- Se usan subconsultas junto con JOIN, primero se calcula el total de cada periodo con la subconsulta y después se utiliza JOIN para unir las tablas
-- En la comparativa se puede apreciar que no se reflejan matrimonios del mismo género en el análisis
SELECT
  a.periodo AS "Año",
  a.sexo AS "Sexo",
  a.total_andalucia AS "Matrimonios_Andalucía",
  t.total_españa AS "Matrimonios_España",
  CONCAT(ROUND(a.total_andalucia / t.total_españa * 100, 2), '%') AS "Porcentaje_Andalucia"
FROM
  (SELECT periodo, sexo, SUM(total) AS total_andalucia
   FROM matrimonios_andalucia
   GROUP BY periodo, sexo) a
JOIN
  (SELECT periodo, sexo, SUM(total) AS total_españa
   FROM matrimonios_totales
   GROUP BY periodo, sexo) t
ON a.periodo = t.periodo AND a.sexo = t.sexo
ORDER BY a.periodo DESC, a.sexo;


-- Comparativa de las defunciones totales en Andalucía y España desde el Año 2010 hasta el año 2024
-- Se agrega la columna "Porcentaje_Andalucia"
-- Se ordena por mayor porcentaje de defunciones en la comparativa
-- Se usan subconsultas junto con JOIN, primero se calcula el total de cada periodo con la subconsulta y después se utiliza JOIN para unir las tablas
SELECT
	da.periodo AS "Año",
	dt.total_españa AS "Defunciones_España",
    da.total_andalucia AS "Defunciones_Andalucía",
    CONCAT(ROUND(da.total_andalucia / dt.total_españa *100, 2), '%') AS "Porcentaje_Andalucia"
FROM
	(SELECT periodo, SUM(total) AS total_andalucia
    FROM defunciones_andalucia
    WHERE sexo = 'Total'
    GROUP BY periodo) da
JOIN
	(SELECT periodo, SUM(total) AS total_españa
    FROM defunciones_totales
    WHERE sexo = 'Total'
    GROUP BY periodo) dt
ON da.periodo = dt.periodo
ORDER BY Porcentaje_Andalucia DESC;

-- Inserto nuevos registros en las tablas de matrimonio:
-- Inserto las filas para los valores totales de edad y año en la tabla matrimonios_andalucia, ya que son registros útiles que no estaban en los datos orignales
INSERT INTO matrimonios_andalucia (comunidad_autonoma, sexo, edad, periodo, total)
SELECT
  'Andalucía' AS comunidad_autonoma,
  sexo,
  'Total' AS edad,
  periodo,
  SUM(total) AS total
FROM matrimonios_andalucia
GROUP BY periodo, sexo;
-- Compruebo que se han introducido bien los datos
SELECT * FROM matrimonios_andalucia WHERE edad = "Total";

-- Inserto las filas para los valores totales de edad y año en la tabla matrimonios_totales, ya que son registros útiles que no estaban en los datos orignales
INSERT INTO matrimonios_totales (comunidad_autonoma, sexo, edad, periodo, total)
SELECT
  'Total' AS comunidad_autonoma,
  sexo,
  'Total' AS edad,
  periodo,
  SUM(total) AS total
FROM matrimonios_totales
GROUP BY periodo, sexo;
-- Compruebo que se han introducido bien los datos
SELECT * FROM matrimonios_totales WHERE edad = "Total";

-- Inserto nuevos registros en las tablas de defunciones:
-- Inserto las filas para los valores totales de edad y año en la tabla de defunciones_andalucia
INSERT INTO defunciones_andalucia (comunidad_autonoma, sexo, rango_edad, periodo, total)
SELECT
  'Andalucía' AS comunidad_autonoma,
  sexo,
  'Total' AS rango_edad,
  periodo,
  SUM(total) AS total
FROM defunciones_andalucia
WHERE rango_edad <> 'Total'
GROUP BY periodo, sexo;
-- Compruebo que se han introducido correctamente los datos
SELECT * FROM defunciones_andalucia WHERE rango_edad = "Total";

-- Inserto las filas para los valores totales de edad y año en la tabla de defunciones_totales
INSERT INTO defunciones_totales (comunidad_autonoma, sexo, rango_edad, periodo, total)
SELECT
  'Total' AS comunidad_autonoma,
  sexo,
  'Total' AS rango_edad,
  periodo,
  SUM(total) AS total
FROM defunciones_totales
WHERE rango_edad <> 'Total'
GROUP BY periodo, sexo;
-- Compruebo que se han introducido correctamente los datos
SELECT * FROM defunciones_totales WHERE rango_edad = "Total";


-- Visualización del número de defunciones de hombres y mujeres en Andalucía cada año
-- Se saca el % de mortalidad de hombres al compararlo con el de mujeres
-- Se puede ver claramente cómo siempre es mayor la mortalidad para hombres que para mujeres, aunque en los años de pandemia se redujo bastante esta variación
SELECT
  periodo AS Año,
  SUM(CASE WHEN sexo = 'Hombres' THEN total ELSE 0 END) AS Defunciones_Hombres,
  SUM(CASE WHEN sexo = 'Mujeres' THEN total ELSE 0 END) AS Defunciones_Mujeres,
  CONCAT(ROUND(
    100 * SUM(CASE WHEN sexo = 'Hombres' THEN total ELSE 0 END) /
    NULLIF(SUM(CASE WHEN sexo = 'Mujeres' THEN total ELSE 0 END), 0) - 100, 2), "%") AS "%_Hombres_Sobre_Mujeres"			-- Fórmula de porcentaje de exceso de defunciones de hombres sobre mujeres
FROM defunciones_andalucia
WHERE sexo IN ('Hombres', 'Mujeres')
GROUP BY periodo
ORDER BY Año;


-- Análisis de la variación anual de nacimientos en Andalucía y España desde el año 2010 hasta el año 2024 de año a año
-- En los resultados se puede ver claramente cómo la natalidad ha descendido paralelamente en Andalucía y España a lo largo de los años
-- Desde el año 2010 hasta el año 2024 ha decaído un 34,78% la natalidad en Andalucía y un 34,64% en España entera
-- Algo que se puede ver es que la pandemia de 2020 afectó bastante poco, no subió el nacimiento, si no que cayó de manera similar a los años anteriores
SELECT
  a.periodo AS año,
  a.total_andalucia,
  e.total_españa,
  ROUND((a.total_andalucia - base.base_andalucia) / base.base_andalucia * 100, 2) AS variacion_andalucia,					-- Variación de Andalucía
  ROUND((e.total_españa - base.base_españa) / base.base_españa * 100, 2) AS variacion_españa,								-- Variación de España
  ROUND((a.total_andalucia - base.base_andalucia) / base.base_andalucia * 100, 2) - ROUND((e.total_españa - base.base_españa) / base.base_españa * 100, 2) AS diferencia_variacion	-- Diferencia de variación Andalucía - España
FROM
  (SELECT periodo, SUM(total) AS total_andalucia																			-- Total de Andalucía por año
   FROM nacimientos_andalucia
   WHERE sexo = 'Total' AND edad_madre = 'Todas'
   GROUP BY periodo) a
JOIN
  (SELECT periodo, SUM(total) AS total_españa																				-- Total de España por año
   FROM nacimientos_totales
   WHERE sexo = 'Total' AND edad_madre = 'Todas'
   GROUP BY periodo) e
ON a.periodo = e.periodo
CROSS JOIN (																												-- CROSS JOIN que añade a cada fila el resultado de los valores base del primer año disponible (2010)
  SELECT
    (SELECT MIN(periodo) FROM nacimientos_andalucia) AS min_periodo,
    (SELECT SUM(total) FROM nacimientos_andalucia WHERE periodo = (SELECT MIN(periodo) FROM nacimientos_andalucia) AND sexo = 'Total' AND edad_madre = 'Todas') AS base_andalucia,
    (SELECT SUM(total) FROM nacimientos_totales WHERE periodo = (SELECT MIN(periodo) FROM nacimientos_totales) AND sexo = 'Total' AND edad_madre = 'Todas') AS base_españa
) base
ORDER BY a.periodo;

-- Análisis de la variación anual de matrimonios en Andalucía y España desde el año 2010 hasta el año 2024 de año a año
-- En los resultados se puede ver claramente cómo la natalidad ha descendido paralelamente en Andalucía y España a lo largo de los años
-- Desde el año 2010 hasta el año 2024 los matrimonios han sido estables, con un único punto crítico en la pandemia de 2020 y los dos años posteriores
-- En Andalucía: Se puede apreciar que los matrimonios bajaron en 2020 un 52,23% con respecto al año anterior, en 2021 siguió habiendo una variación negativa aunque hubo un 39,05% más de matrimonios que en 2020
-- En 2022 hubo una variación positiva del 24,18% con respecto a 2021 y la mayor variación general desde 2010.
-- En España: Son cifras similares a Andalucía, a excepción de 2022, donde se puede decir que se estabailizaron los matrimonios en España, mientras que en Andalucía hubo un pico positivo con respecto a 2010.
SELECT
  a.periodo AS año,
  a.total_andalucia,																																								-- Total matrimonios en Andalucía por año
  t.total_españa,																																									-- Total matrimonios en España por año
  ROUND((a.total_andalucia - base.base_andalucia) / base.base_andalucia * 100, 2) AS variacion_anual_andalucia,																		-- Variación anual Andalucía con respecto al año anterior
  ROUND((t.total_españa - base.base_españa) / base.base_españa * 100, 2) AS variacion_anual_españa,																					-- Variación anual España con respecto al año anterior
  ROUND((a.total_andalucia - base.base_andalucia) / base.base_andalucia * 100, 2) - ROUND((t.total_españa - base.base_españa) / base.base_españa * 100, 2) AS diferencia_variacion  -- Diferencia de variación (Andalucía - España)
  
FROM
  (SELECT periodo, SUM(total) AS total_andalucia																										-- Se calcula el total de matrimonios en Andalucía (desde 2010 hasta 2024)
   FROM matrimonios_andalucia
   WHERE sexo = 'Hombres' AND edad = 'Total'
   GROUP BY periodo) a
JOIN
  (SELECT periodo, SUM(total) AS total_españa																											-- Se calcula el total de matrimonios en España (desde 2010 a 2024)
   FROM matrimonios_totales
   WHERE sexo = 'Hombres' AND edad = 'Total'
   GROUP BY periodo) t
ON a.periodo = t.periodo
CROSS JOIN (																													-- CROSS JOIN que añade a cada fila el resultado de los valores base del primer año disponible (2010)
  SELECT
    (SELECT MIN(periodo) FROM matrimonios_andalucia WHERE sexo = 'Hombres' AND edad = 'Total') AS min_periodo,
    (SELECT SUM(total) FROM matrimonios_andalucia WHERE periodo = (SELECT MIN(periodo) FROM matrimonios_andalucia WHERE sexo = 'Hombres' AND edad = 'Total') AND sexo = 'Hombres' AND edad = 'Total') AS base_andalucia,
    (SELECT SUM(total) FROM matrimonios_totales WHERE periodo = (SELECT MIN(periodo) FROM matrimonios_totales WHERE sexo = 'Hombres' AND edad = 'Total') AND sexo = 'Hombres' AND edad = 'Total') AS base_españa
) base
ORDER BY a.periodo;


-- Análisis de la variación anual de defunciones en Andalucía y España desde el año 2010 hasta el año 2024 de año a año
-- En los resultados se puede apreciar cómo la mortalidad en España no ha decaído desde el año 2010, si no que ha aumentado bastante a raíz del año 2015 y en ningún momento ha habido menos muertes
-- Se puede apreciar que en Andalucía y España afectó la pandemia de 2020, aunque especialmente en España donde esa variación desde 2010 llega a su pico con casi un 30% más de muertes
-- En Andalucía el pico de muertes se puede ver en el año 2021 con un 23,06% de variación con respecto a 2010, mientras que ese año se redujeron las muertes nacionales
-- En 2022 se mantenía una alta mortalidad que se igualó tanto en Andalucía cómo en España
-- Desde 2022 hasta 2024 está habiendo un descenso de la mortalidad, volviendo a su flujo natural de crecimiento de antes de la pandemia en 2020
SELECT
  a.periodo AS año,
  a.total_andalucia,																																				-- Total de defunciones anuales en Andalucía por año
  t.total_españa,																																					-- Total de defunciones en España por año
  ROUND((a.total_andalucia - base.base_andalucia) / base.base_andalucia * 100, 2) AS variacion_anual_andalucia,														-- Variación anual en Andalucía con respecto al año anterior
  ROUND((t.total_españa - base.base_españa) / base.base_españa * 100, 2) AS variacion_anual_españa,																	-- Variación anual en España con respecto al año anterior
  (ROUND((a.total_andalucia - base.base_andalucia) / base.base_andalucia * 100, 2)) - (ROUND((t.total_españa - base.base_españa) / base.base_españa * 100, 2)) AS diferencia_variacion -- Diferencia de variación (Andalucía - España)
FROM
  (SELECT periodo, SUM(total) AS total_andalucia																										-- Se calcula el total de defunciones en Andalucía (desde 2010 a 2024)
   FROM defunciones_andalucia
   WHERE sexo = 'Total' AND rango_edad = 'Total'
   GROUP BY periodo) a
JOIN
  (SELECT periodo, SUM(total) AS total_españa																											-- Se calcula el total de defunciones en España (desde 2010 a 2024)
   FROM defunciones_totales
   WHERE sexo = 'Total' AND rango_edad = 'Total'
   GROUP BY periodo) t
ON a.periodo = t.periodo
CROSS JOIN (																										-- El CROSS JOIN añade a cada fila del resultado los valores base del primer año disponible, 2010 en este caso
  SELECT
    (SELECT MIN(periodo) FROM defunciones_andalucia WHERE sexo = 'Total' AND rango_edad = 'Total') AS min_periodo,
    (SELECT SUM(total) FROM defunciones_andalucia WHERE periodo = (SELECT MIN(periodo) FROM defunciones_andalucia WHERE sexo = 'Total' AND rango_edad = 'Total') AND sexo = 'Total' AND rango_edad = 'Total') AS base_andalucia,
    (SELECT SUM(total) FROM defunciones_totales WHERE periodo = (SELECT MIN(periodo) FROM defunciones_totales WHERE sexo = 'Total' AND rango_edad = 'Total') AND sexo = 'Total' AND rango_edad = 'Total') AS base_españa
) base
ORDER BY a.periodo;


-- Se calcula la edad media en la que las madres tienen hijos en Andalucía desde 2010 hasta 2024
-- Se puede ver cómo de 2010 a 2013 la media estaba en 32 años, de 2014 a 2021 se situó en 33 años y cómo la tendencia a partir de 2022 es de crecimiento a 34 años
-- Faltarían algunos datos previos para saber el índice de subida de edad media, pero la tendencia es clara a una subida de edad media de la madre a la hora de tener hijos
SELECT na.periodo AS Año, na.edad_madre AS Edad, na.total AS Nacimientos
FROM nacimientos_andalucia na
WHERE (na.periodo, na.total) IN (
    SELECT periodo, MAX(total)
    FROM nacimientos_andalucia
    WHERE edad_madre NOT IN ('Todas')
    GROUP BY periodo
)
ORDER BY na.periodo;

-- Se calcula la edad media en la que las madres tienen hijos en España desde 2010 hasta 2024
-- Se puede ver cómo la media de edad de España comienza su aumento de la media de maternidad mucho antes que en Andalucía
-- Pero en España se mantiene mucho más en el tiempo la media de 34 - 35 años, al contrario que la tendencia a la subida paulatina que se puede ver en Andalucía
SELECT nt.periodo AS Año, nt.edad_madre AS Edad, nt.total AS Nacimientos
FROM nacimientos_totales nt
WHERE (nt.periodo, nt.total) IN (
    SELECT periodo, MAX(total)
    FROM nacimientos_totales
    WHERE edad_madre NOT IN ('Todas')
    GROUP BY periodo
)
ORDER BY nt.periodo;

-- VIEW donde se puede ver la diferencia de edad entre las mujeres que dan a luz en Andalucía y España de manera separada
CREATE OR REPLACE VIEW vista_maternidad AS
SELECT
  'Andalucía' AS Region,
  na.periodo AS Año,
  na.edad_madre AS Edad,
  na.total AS Nacimientos
FROM nacimientos_andalucia na
WHERE (na.periodo, na.total) IN (
    SELECT periodo, MAX(total)
    FROM nacimientos_andalucia
    WHERE edad_madre NOT IN ('Todas')
    GROUP BY periodo
)
UNION ALL
SELECT
  'España' AS Region,
  nt.periodo AS Año,
  nt.edad_madre AS Edad,
  nt.total AS Nacimientos
FROM nacimientos_totales nt
WHERE (nt.periodo, nt.total) IN (
    SELECT periodo, MAX(total)
    FROM nacimientos_totales
    WHERE edad_madre NOT IN ('Todas')
    GROUP BY periodo
)
ORDER BY Año, Region;


-- Tendencia de nacimientos por matrimonio en Andalucía, basándose en matrimonios de los últimos 3 años:
-- Se ha calculado la tasa de nacimientos por matrimonio teniendo en cuenta los 3 años anteriores y ese mismo año para calcularlo
-- La media nacional de un matrimonio para tener su primer hijo son 3 años
-- Estos resultados están limitados a que los nacimientos también incluyen parejas que no están casadas y familias monoparentales
-- Aunque los valores absolutos del indicador no son completamente fiables, se refleja de manera consistente la tendencia de la relación entre matrimonios y nacimientos
-- Aproximadamente el 35% de los matrimonios actuales, no tiene hijos en los siguientes 3 años a la boda
SELECT
  n.periodo AS "Año",
  n.nacimientos AS "Nacimientos_Andalucía",
  m.matrimonios_3_años AS "Matrimonios_últimos_3_años",
  CASE 
    WHEN n.periodo < 2012 THEN 'N/A'
    ELSE ROUND(
           n.nacimientos / CAST(m.matrimonios_3_años AS DECIMAL(12,2)), 
           2
         )
  END AS "Nacimientos_por_Matrimonio_3_años"
FROM (
  SELECT periodo, SUM(total) AS nacimientos
  FROM nacimientos_andalucia
  WHERE sexo = 'Total'
  GROUP BY periodo
) n
JOIN (
  SELECT y.periodo, SUM(m.total) AS matrimonios_3_años
  FROM (SELECT DISTINCT periodo FROM nacimientos_andalucia) y
  JOIN matrimonios_andalucia m
    ON m.periodo BETWEEN y.periodo - 2 AND y.periodo
   AND m.sexo = 'Mujeres'
  GROUP BY y.periodo
) m
  ON n.periodo = m.periodo
ORDER BY n.periodo;


-- Ratio de nacimientos sobre defunciones en Andalucía desde 2010 hasta 2020
-- Se muestra cuántos nacimientos hay con respecto a defunciones cada año
-- Se puede ver claramente cómo ha pasado de un 30% más de nacimientos que defunciones en 2010 a que en 2014 haya un 22,07% menos de nacimientos que defunciones
SELECT
  n.periodo AS Año,                      									  -- Año del registro
  n.total AS Total_Nacimientos,          									  -- Total de nacimientos en Andalucía ese año
  d.total AS Total_Defunciones,          									  -- Total de defunciones en Andalucía ese año
  n.total - d.total AS Diferencia,       									  -- Diferencia absoluta entre nacimientos y defunciones
  ROUND(100 * (n.total - d.total) / n.total, 2) AS Ratio_Variacion_Porcentual -- Porcentaje de variación respecto a nacimientos
FROM
  (SELECT periodo, total
   FROM nacimientos_andalucia
   WHERE sexo = 'Total' AND edad_madre = 'Todas' AND mes_nacimiento_num IS NULL) n
JOIN
  (SELECT periodo, total
   FROM defunciones_andalucia
   WHERE sexo = 'Total' AND rango_edad = 'Total') d
ON n.periodo = d.periodo                 									  -- Relaciona los registros por año
ORDER BY Año;

-- Ratio de nacimientos sobre defunciones en España desde 2010 hasta 2020
-- Se muestra cuántos nacimientos hay con respecto a defunciones cada año
-- La diferencia de nacimientos con respecto a muertes en España se puede ver mucho más grande en territorio nacional donde llega a haber una diferencia de incluso el 44,67% en 2020, año de la pandemia
-- Desde el año 2020 se mantiene el ratio rondando el 35% de media

SELECT
  n.periodo AS Año,                      									  -- Año del registro
  n.total AS Total_Nacimientos,          									  -- Total de nacimientos en España ese año
  d.total AS Total_Defunciones,          									  -- Total de defunciones en España ese año
  n.total - d.total AS Diferencia,       									  -- Diferencia absoluta entre nacimientos y defunciones
  ROUND(100 * (n.total - d.total) / n.total, 2) AS Ratio_Variacion_Porcentual -- Porcentaje de variación respecto a nacimientos
FROM
  (SELECT periodo, total
   FROM nacimientos_totales
   WHERE sexo = 'Total' AND edad_madre = 'Todas' AND mes_nacimiento_num IS NULL) n
JOIN
  (SELECT periodo, total
   FROM defunciones_totales
   WHERE sexo = 'Total' AND rango_edad = 'Total') d
ON n.periodo = d.periodo                 									  -- Relaciona los registros por año
ORDER BY Año;                            							


-- Función para ver la variación en Andalucía y España por año, basando el ratio a partir de los datos de 2010
-- Se utiliza con CALL resumen_ratio_nac_def( año )
-- Devuelve una fila por cada región, con el total de nacimientos y defunciones, la diferencia y el ratio de variación
-- Se puede utilizar en cualquier momento para consultar los datos de un año concreto, combinando las dos consultas anteriores
DELIMITER $$
CREATE PROCEDURE resumen_ratio_nac_def(año INT)
BEGIN

  SELECT
    'Andalucía' AS Region,               										-- Región Andalucía
    n.periodo AS Año,                     										-- Año del registro
    n.total AS Total_Nacimientos,         									    -- Total de nacimientos en Andalucía ese año
    d.total AS Total_Defunciones,         										-- Total de defunciones en Andalucía ese año
    n.total - d.total AS Diferencia,       										-- Diferencia absoluta entre nacimientos y defunciones
    ROUND(100 * (n.total - d.total) / n.total, 2) AS Ratio_Variacion_Porcentual -- Porcentaje de variación respecto a nacimientos
  FROM
    (SELECT periodo, total
     FROM nacimientos_andalucia
     WHERE sexo = 'Total' AND edad_madre = 'Todas' AND mes_nacimiento_num IS NULL) n
  JOIN
    (SELECT periodo, total
     FROM defunciones_andalucia
     WHERE sexo = 'Total' AND rango_edad = 'Total') d
  ON n.periodo = d.periodo                 								-- Relaciona los registros por año
  WHERE n.periodo = año                   								-- Filtra por el año indicado en el parámetro
  
  UNION ALL
  
  SELECT
    'España' AS Region, 														-- Región España
    n.periodo AS Año, 															-- Año del registro
    n.total AS Total_Nacimientos, 												-- Total de nacimientos en España ese año
    d.total AS Total_Defunciones, 												-- Total de defunciones en España ese año
    n.total - d.total AS Diferencia, 											-- Diferencia absoluta entre nacimientos y defunciones
    ROUND(100 * (n.total - d.total) / n.total, 2) AS Ratio_Variacion_Porcentual -- Porcentaje de variación respecto a nacimientos
  FROM
    (SELECT periodo, total
     FROM nacimientos_totales
     WHERE sexo = 'Total' AND edad_madre = 'Todas' AND mes_nacimiento_num IS NULL) n
  JOIN
    (SELECT periodo, total
     FROM defunciones_totales
     WHERE sexo = 'Total' AND rango_edad = 'Total') d
  ON n.periodo = d.periodo 												-- Relaciona los registros por año
  WHERE n.periodo = año; 												-- Filtra por el año indicado en el parámetro
END $$
DELIMITER ;

CALL resumen_ratio_nac_def(2020);