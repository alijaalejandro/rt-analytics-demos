#!/bin/bash
# Copia el data source y los 4 endpoints de la demo dentro de un proyecto Tinybird
# recién creado con `tb init`.
# Uso:  bash instalar_proyecto.sh  ~/rt-demo-tinybird
ORIGEN="$(cd "$(dirname "$0")" && pwd)"
DESTINO="${1:?Indica la carpeta del proyecto Tinybird, p. ej.: bash instalar_proyecto.sh ~/rt-demo-tinybird}"
[ -d "$DESTINO" ] || { echo "No existe la carpeta $DESTINO"; exit 1; }

# `tb init` puede crear las carpetas en la raíz o dentro de tinybird/: usamos donde estén.
if [ -d "$DESTINO/tinybird" ]; then BASE="$DESTINO/tinybird"; else BASE="$DESTINO"; fi
mkdir -p "$BASE/datasources" "$BASE/endpoints"
cp "$ORIGEN"/datasources/*.datasource "$BASE/datasources/"
cp "$ORIGEN"/endpoints/*.pipe "$BASE/endpoints/"
cp "$ORIGEN"/query_demo.sh "$ORIGEN"/../generate_events.py "$DESTINO/"
echo "Copiado en $BASE:"
ls "$BASE/datasources" "$BASE/endpoints"
