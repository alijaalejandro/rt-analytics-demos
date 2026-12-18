-- 04 · Consultas para enseñar historico.parquet en la interfaz web de DuckDB.
-- Abre la UI con:  bash abrir_ui.sh     (pega cada consulta en una celda y pulsa Cmd+Enter)
-- Sin UI también funcionan:  duckdb -f 04_consultas_ui.sql

-- Ver el fichero como una tabla
SELECT * FROM 'historico.parquet' LIMIT 100;

-- Eventos por país y dispositivo
SELECT country, device, count(*) AS eventos
FROM 'historico.parquet'
GROUP BY ALL
ORDER BY eventos DESC;
