#!/bin/bash
# Dashboard de terminal: relanza las consultas de 03_dashboard.sql cada 2 segundos.
# Uso (desde demos/1-duckdb, con el generador corriendo en otra terminal):
#     bash dashboard.sh
# Ctrl+C para salir.
cd "$(dirname "$0")" || exit 1
[ -f historico.parquet ] || { echo "Falta historico.parquet. Ejecuta antes: duckdb -f 00_crear_historico.sql"; exit 1; }
[ -f ../events/live.ndjson ] || { echo "No hay eventos todavía. En otra terminal: cd .. && python3 generate_events.py"; exit 1; }
while true; do
    salida=$(duckdb -f 03_dashboard.sql 2>&1)
    clear
    echo "  ANALÍTICA WEB EN TIEMPO REAL · DuckDB leyendo events/live.ndjson + historico.parquet"
    echo
    echo "$salida"
    echo
    echo "  (se refresca cada 2 s · Ctrl+C para salir)"
    sleep 2
done
