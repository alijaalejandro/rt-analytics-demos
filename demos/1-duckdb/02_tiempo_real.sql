-- 02 · Consultas en "tiempo real" sobre los eventos que está escribiendo el generador.
-- Requisito: en otra terminal, desde la carpeta demos/:   python3 generate_events.py
-- Uso:  duckdb -f 02_tiempo_real.sql      (ejecútalo varias veces: los números cambian)
.timer on

-- Vista sobre el fichero vivo: DuckDB lo vuelve a leer en cada consulta.
CREATE OR REPLACE VIEW eventos AS
SELECT *
FROM read_json('../events/live.ndjson',
               format = 'newline_delimited',
               ignore_errors = true,
               columns = {"timestamp": 'TIMESTAMP', session_id: 'VARCHAR', user_id: 'VARCHAR',
                          event_type: 'VARCHAR', page_url: 'VARCHAR', referrer: 'VARCHAR',
                          country: 'VARCHAR', device: 'VARCHAR', browser: 'VARCHAR'});

-- Usuarios activos (últimos 5 minutos)
SELECT count(DISTINCT user_id)    AS active_users,
       count(DISTINCT session_id) AS active_sessions,
       count(*)                   AS total_events
FROM eventos
WHERE "timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 5 MINUTE;

-- Top páginas (última hora)
SELECT page_url, count(*) AS page_views
FROM eventos
WHERE "timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 1 HOUR
GROUP BY page_url
ORDER BY page_views DESC;

-- Tráfico por minuto (últimos 10 minutos)
SELECT date_trunc('minute', "timestamp") AS minuto, count(*) AS eventos
FROM eventos
WHERE "timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 10 MINUTE
GROUP BY minuto
ORDER BY minuto;

-- LA CLAVE DEL TIEMPO REAL: el presente comparado con el histórico.
-- Cuota de cada página en el último minuto frente a su cuota habitual (30 días).
WITH ahora AS (
    SELECT page_url, count(*) * 100.0 / sum(count(*)) OVER () AS pct_ahora
    FROM eventos
    WHERE "timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 1 MINUTE
    GROUP BY page_url
), habitual AS (
    SELECT page_url, count(*) * 100.0 / sum(count(*)) OVER () AS pct_habitual
    FROM 'historico.parquet'
    GROUP BY page_url
)
SELECT h.page_url,
       round(coalesce(a.pct_ahora, 0), 1) AS pct_ahora,
       round(h.pct_habitual, 1)           AS pct_habitual,
       CASE WHEN coalesce(a.pct_ahora, 0) > 2 * h.pct_habitual THEN '🚨 ANOMALÍA' ELSE '' END AS alerta
FROM habitual h LEFT JOIN ahora a USING (page_url)
ORDER BY pct_ahora DESC;
