-- 00 · Crea el HISTÓRICO: 5 millones de eventos de los últimos 30 días en un fichero Parquet.
-- Uso:  duckdb -f 00_crear_historico.sql        (tarda unos segundos)
.timer on

COPY (
    SELECT
        -- instante aleatorio en los últimos 30 días
        date_trunc('second',
            (now() AT TIME ZONE 'UTC') - to_seconds(CAST(floor(random() * 30 * 86400) AS BIGINT)))  AS "timestamp",
        'sess_' || CAST(floor(random() * 5000) AS INT)                                     AS session_id,
        'user_' || CAST(100 + floor(random() * 900) AS INT)                                AS user_id,
        ['page_view', 'click'][1 + CAST(floor(random() * 2) AS INT)]                       AS event_type,
        ['/home', '/home', '/home', '/products', '/products', '/about', '/pricing',
         '/contact', '/products/item-1', '/products/item-2'][1 + CAST(floor(random() * 10) AS INT)] AS page_url,
        ['https://google.com', 'https://google.com', 'https://facebook.com', 'https://twitter.com',
         'https://linkedin.com', '/home'][1 + CAST(floor(random() * 6) AS INT)]            AS referrer,
        ['ES', 'ES', 'ES', 'US', 'US', 'GB', 'FR', 'DE', 'IT', 'PT'][1 + CAST(floor(random() * 10) AS INT)] AS country,
        ['desktop', 'mobile', 'mobile', 'tablet'][1 + CAST(floor(random() * 4) AS INT)]    AS device,
        ['chrome', 'chrome', 'firefox', 'safari', 'edge'][1 + CAST(floor(random() * 5) AS INT)] AS browser
    FROM range(5000000)
    ORDER BY "timestamp"
) TO 'historico.parquet' (FORMAT parquet);

SELECT count(*) AS eventos, min("timestamp") AS desde, max("timestamp") AS hasta
FROM 'historico.parquet';
