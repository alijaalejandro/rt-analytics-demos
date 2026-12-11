#!/bin/bash
# Consulta los 4 endpoints de la demo de Tinybird.
# Antes:  export TB_HOST=...   y   export TB_TOKEN=...   (ver TUTORIAL.html, demo 3)
: "${TB_HOST:?Falta TB_HOST (export TB_HOST=https://api....tinybird.co)}"
: "${TB_TOKEN:?Falta TB_TOKEN (cópialo con: tb token copy \"admin\")}"
BASE_URL="${TB_HOST%/}/v0/pipes"

consulta() {   # consulta <endpoint> [parametros]
    curl -s "${BASE_URL}/$1.json?token=${TB_TOKEN}${2:+&$2}" | python3 -c '
import json, sys
r = json.load(sys.stdin)
if "data" not in r:
    print("  ERROR:", r); sys.exit()
for row in r["data"]:
    print("  " + "  ".join(f"{k}={v}" for k, v in row.items()))
s = r.get("statistics", {})
filas = s.get("rows_read", "?")
ms = s.get("elapsed", 0) * 1000
print(f"  -> {filas} filas leídas en {ms:.1f} ms")'
}

echo "=================================================="
echo "  Demo Web Analytics - Tinybird ($TB_HOST)"
echo "=================================================="
while true; do
    echo
    echo "  1) Top páginas (última hora)"
    echo "  2) Usuarios activos (últimos 5 min)"
    echo "  3) Tráfico por país"
    echo "  4) Evolución por minuto"
    echo "  5) Todo, refrescando cada 2 s (Ctrl+C para volver al shell)"
    echo "  6) Salir"
    read -r -p "Opción [1-6]: " option
    case $option in
        1) echo "📊 TOP PÁGINAS";       consulta top_pages ;;
        2) echo "👥 USUARIOS ACTIVOS";  consulta active_users ;;
        3) echo "🌍 TRÁFICO POR PAÍS";  consulta traffic_by_country ;;
        4) echo "📈 EVOLUCIÓN";         consulta traffic_over_time "minutes=10" ;;
        5) while true; do
               clear
               echo "👥 USUARIOS ACTIVOS (5 min)";  consulta active_users
               echo "📊 TOP PÁGINAS (último minuto)"; consulta top_pages "minutes=1"
               sleep 2
           done ;;
        6) echo "👋 ¡Hasta luego!"; exit 0 ;;
        *) echo "⚠️  Opción inválida." ;;
    esac
done
