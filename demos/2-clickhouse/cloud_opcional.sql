-- OPCIONAL · ClickHouse Cloud con tus propios eventos (prueba gratuita de 30 días).
-- 1) Crea el servicio en https://console.clickhouse.cloud  (elige una región de la UE)
-- 2) Abre "SQL console" y ejecuta esto:

CREATE TABLE web_events
(
    `timestamp`  DateTime,
    `session_id` String,
    `user_id`    String,
    `event_type` LowCardinality(String),
    `page_url`   String,
    `referrer`   String,
    `country`    LowCardinality(String),
    `device`     LowCardinality(String),
    `browser`    LowCardinality(String)
)
ENGINE = MergeTree
ORDER BY (timestamp, country, page_url);

-- 3) En tu terminal (los datos de conexión salen del botón "Connect" del servicio):
--      export CH_URL="https://TU-SERVICIO.clickhouse.cloud:8443"
--      export CH_PASSWORD="tu-contraseña"
--      python3 generate_events.py --sink clickhouse --rate 50
--
-- 4) Y de vuelta en la SQL console, las mismas preguntas que en DuckDB y Tinybird:

SELECT uniq(user_id) AS active_users, uniq(session_id) AS active_sessions, count() AS total_events
FROM web_events
WHERE timestamp >= now() - INTERVAL 5 MINUTE;

SELECT page_url, count() AS page_views
FROM web_events
WHERE timestamp >= now() - INTERVAL 1 HOUR
GROUP BY page_url
ORDER BY page_views DESC;

-- 5) Al terminar la clase: detén o borra el servicio para no gastar créditos.
