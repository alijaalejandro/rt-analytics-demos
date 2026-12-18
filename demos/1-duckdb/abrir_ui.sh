#!/bin/bash
# Abre la interfaz web de DuckDB en el navegador, lista para consultar historico.parquet.
# Uso:  bash abrir_ui.sh        (Ctrl+C para salir)
#
# La extensión "ui" de DuckDB 2.0.1 no existe para Mac Intel (osx_amd64). En un Mac con chip
# Apple cuyo Python es de Intel (Rosetta, típico de Anaconda antiguo), este script instala
# una sola vez un DuckDB nativo en ~/.duckdb-nativo, sin tocar el entorno .venv.
set -euo pipefail
unset AI_AGENT CLAUDECODE || true          # salida normal del CLI de DuckDB
cd "$(dirname "$0")"

VERSION="2.0.1"
NATIVO="${DUCKDB_NATIVO:-$HOME/.duckdb-nativo}"

error() { echo "❌ $1" >&2; exit 1; }

instalar_nativo() {
    local py
    for py in /opt/homebrew/bin/python3 /opt/homebrew/bin/python3.1[0-9] /usr/bin/python3; do
        [ -x "$py" ] || continue
        [ "$(arch -arm64 "$py" -c 'import platform; print(platform.machine())' 2>/dev/null)" = "arm64" ] || continue
        echo "Instalando DuckDB $VERSION nativo en $NATIVO (solo la primera vez)..."
        if arch -arm64 "$py" -m venv "$NATIVO" &&
           arch -arm64 "$NATIVO/bin/python" -m pip install -q --disable-pip-version-check "duckdb-cli==$VERSION"; then
            return 0
        fi
    done
    return 1
}

[ -f historico.parquet ] || error "Falta historico.parquet. Ejecuta antes: duckdb -f 00_crear_historico.sql"
command -v duckdb >/dev/null || error "No encuentro duckdb. Activa el entorno: source .venv/bin/activate"

DUCKDB="duckdb"
plataforma="$(duckdb -csv -noheader -c 'PRAGMA platform' 2>/dev/null | tail -1)"
# Con Rosetta, DuckDB antepone códigos de color a la respuesta: se busca el texto, no la igualdad.
if [[ "$plataforma" == *osx_amd64* ]]; then
    [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = "1" ] ||
        error "La UI de DuckDB $VERSION no está disponible para Mac Intel. Usa la Terminal: duckdb -f 04_consultas_ui.sql"
    [ -x "$NATIVO/bin/duckdb" ] || instalar_nativo ||
        error "No he podido instalar DuckDB nativo. Usa la Terminal: duckdb -f 04_consultas_ui.sql"
    DUCKDB="$NATIVO/bin/duckdb"
fi

echo "Abriendo la UI en http://localhost:4213 (no cierres esta Terminal; Ctrl+C para salir)"
exec "$DUCKDB" -ui
