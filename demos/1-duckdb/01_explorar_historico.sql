-- 01 · Analítica sobre el histórico (5 M de filas) directamente desde el fichero Parquet.
-- Uso:  duckdb -f 01_explorar_historico.sql
-- Fíjate en el "Run Time" de cada consulta: milisegundos, en tu portátil, sin servidor.
.timer on

-- ¿Cuántos eventos hay?
SELECT count(*) AS eventos FROM 'historico.parquet';

-- Top páginas
SELECT page_url, count(*) AS page_views, count(DISTINCT user_id) AS usuarios
FROM 'historico.parquet'
WHERE event_type = 'page_view'
GROUP BY page_url
ORDER BY page_views DESC;

-- Tráfico por país y dispositivo
SELECT country, device, count(*) AS eventos
FROM 'historico.parquet'
GROUP BY ALL
ORDER BY eventos DESC
LIMIT 10;

-- Evolución diaria (últimos 7 días)
SELECT CAST("timestamp" AS DATE) AS dia, count(*) AS eventos, count(DISTINCT session_id) AS sesiones
FROM 'historico.parquet'
WHERE "timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 7 DAY
GROUP BY dia
ORDER BY dia;

-- Por qué es rápido: solo se leen las columnas que pide la consulta
EXPLAIN ANALYZE
SELECT country, count(*) FROM 'historico.parquet' GROUP BY country;
