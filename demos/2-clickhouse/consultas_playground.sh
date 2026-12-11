#!/bin/bash
# Lo mismo que el playground web, pero por HTTP: ClickHouse ES una API.
# Uso:  bash consultas_playground.sh
URL="https://play.clickhouse.com/?user=play"

echo "Filas en github_events:"
curl -s "$URL" --data-binary "SELECT formatReadableQuantity(count()) FROM github_events"

echo
echo "Top 10 repos por estrellas (y cuánto tarda):"
time curl -s "$URL" --data-binary "
  SELECT repo_name, count() AS stars
  FROM github_events
  WHERE event_type = 'WatchEvent'
  GROUP BY repo_name ORDER BY stars DESC LIMIT 10
  FORMAT PrettyCompactMonoBlock"
