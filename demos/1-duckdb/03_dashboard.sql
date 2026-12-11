-- 03 · Lo que pinta el "dashboard" de terminal (lo lanza dashboard.sh cada 2 segundos).
CREATE OR REPLACE VIEW eventos AS
SELECT *
FROM read_json('../events/live.ndjson',
               format = 'newline_delimited',
               ignore_errors = true,
               columns = {"timestamp": 'TIMESTAMP', session_id: 'VARCHAR', user_id: 'VARCHAR',
                          event_type: 'VARCHAR', page_url: 'VARCHAR', referrer: 'VARCHAR',
                          country: 'VARCHAR', device: 'VARCHAR', browser: 'VARCHAR'});

SELECT strftime(now() AT TIME ZONE 'UTC', '%H:%M:%S') || ' UTC' AS hora,
       count(*) FILTER ("timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 10 SECOND) AS eventos_10s,
       count(DISTINCT user_id) FILTER ("timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 5 MINUTE) AS usuarios_5min,
       count(*) AS eventos_totales
FROM eventos;

WITH ahora AS (
    SELECT page_url, count(*) AS vistas_1min,
           count(*) * 100.0 / sum(count(*)) OVER () AS pct_ahora
    FROM eventos
    WHERE "timestamp" >= (now() AT TIME ZONE 'UTC') - INTERVAL 1 MINUTE
    GROUP BY page_url
), habitual AS (
    SELECT page_url, count(*) * 100.0 / sum(count(*)) OVER () AS pct_habitual
    FROM 'historico.parquet'
    GROUP BY page_url
)
SELECT h.page_url,
       coalesce(a.vistas_1min, 0)                                       AS vistas_1min,
       repeat('█', CAST(coalesce(a.pct_ahora, 0) / 2 AS INT))           AS "cuota ahora",
       round(coalesce(a.pct_ahora, 0), 1)                               AS pct_ahora,
       round(h.pct_habitual, 1)                                         AS pct_habitual,
       CASE WHEN coalesce(a.pct_ahora, 0) > 2 * h.pct_habitual THEN '🚨 ANOMALÍA' ELSE '' END AS alerta
FROM habitual h LEFT JOIN ahora a USING (page_url)
ORDER BY vistas_1min DESC;
