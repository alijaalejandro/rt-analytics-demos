#!/bin/bash
# Prueba automática de la demo 1 (DuckDB) de principio a fin. Tarda ~30 segundos.
# Uso (desde la raíz del repo):   bash tests/smoke_test.sh
# Comprueba: histórico de 5 M de filas, consultas sobre él, eventos en vivo,
# consultas de tiempo real y que el panel detecta la anomalía de la campaña.
set -euo pipefail
unset AI_AGENT CLAUDECODE || true          # salida normal del CLI de DuckDB
cd "$(dirname "$0")/../demos"

ok()   { echo "  ✅ $1"; }
fallo(){ echo "  ❌ $1"; exit 1; }

command -v duckdb >/dev/null || fallo "No encuentro duckdb (pip install -r requirements.txt)"
echo "DuckDB $(duckdb --version | head -1)"

echo "1) Histórico"
(cd 1-duckdb && duckdb -csv -f 00_crear_historico.sql) | grep -q '^5000000,' && ok "historico.parquet con 5.000.000 filas" || fallo "histórico"
(cd 1-duckdb && duckdb -f 01_explorar_historico.sql >/dev/null) && ok "01_explorar_historico.sql" || fallo "01"

echo "2) Eventos en vivo (tráfico normal y campaña)"
rm -f events/live.ndjson
python3 generate_events.py --rate 20 --seconds 4 >/dev/null
python3 generate_events.py --rate 40 --seconds 6 --campaign >/dev/null
n=$(wc -l < events/live.ndjson); [ "$n" -gt 200 ] && ok "$n eventos en events/live.ndjson" || fallo "pocos eventos ($n)"

echo "3) Tiempo real"
salida=$(cd 1-duckdb && duckdb -csv -f 02_tiempo_real.sql)
echo "$salida" | grep -q 'active_users' && ok "02_tiempo_real.sql" || fallo "02"
salida=$(cd 1-duckdb && duckdb -f 03_dashboard.sql)
echo "$salida" | grep '/pricing' | grep -q 'ANOMAL' && ok "el panel marca /pricing como 🚨 ANOMALÍA" || { echo "$salida"; fallo "no salta la anomalía"; }

rm -f events/live.ndjson
echo "Todo correcto ✅"
