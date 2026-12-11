-- ClickHouse sin instalar nada: playground público y gratuito (solo lectura).
-- Abre en el navegador:  https://play.clickhouse.com/play?user=play
-- Pega cada consulta y pulsa Ctrl+Enter (Cmd+Enter en Mac).
-- Abajo a la derecha verás filas leídas y tiempo: ESE es el mensaje de la demo.

-- 1) ¿Cuántos eventos públicos de GitHub hay? (más de 11.000 millones de filas)
SELECT count() FROM github_events;

-- 2) ¿Hasta cuándo llegan los datos? (se actualiza continuamente)
SELECT max(created_at) FROM github_events;

-- 3) Los 10 repositorios con más estrellas de la historia de GitHub
SELECT repo_name, count() AS stars
FROM github_events
WHERE event_type = 'WatchEvent'
GROUP BY repo_name
ORDER BY stars DESC
LIMIT 10;

-- 4) Estrellas por año: DuckDB contra ClickHouse
SELECT toYear(created_at) AS anio,
       countIf(repo_name = 'duckdb/duckdb')         AS duckdb,
       countIf(repo_name = 'ClickHouse/ClickHouse') AS clickhouse
FROM github_events
WHERE event_type = 'WatchEvent'
  AND repo_name IN ('duckdb/duckdb', 'ClickHouse/ClickHouse')
GROUP BY anio
ORDER BY anio;

-- 5) Otro dataset: todas las compraventas de vivienda del Reino Unido desde 1995.
--    Precio medio por año en Londres, con una barra dibujada en SQL.
SELECT toYear(date) AS anio,
       round(avg(price)) AS precio_medio,
       bar(precio_medio, 0, 1000000, 40) AS grafico
FROM uk_price_paid
WHERE town = 'LONDON'
GROUP BY anio
ORDER BY anio;

-- 6) ¿Qué más hay? Lista de tablas disponibles
SHOW TABLES;
