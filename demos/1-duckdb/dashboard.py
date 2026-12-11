#!/usr/bin/env python3
"""Panel en vivo para Windows, Mac o Linux (alternativa a dashboard.sh).

Relanza 03_dashboard.sql con el CLI de DuckDB cada 2 segundos.
Uso (desde demos/1-duckdb, con el generador corriendo en otra terminal):
    python3 dashboard.py          (en Windows: python dashboard.py)
Ctrl+C para salir.
"""
import os
import shutil
import subprocess
import sys
import time

AQUI = os.path.dirname(os.path.abspath(__file__))
os.chdir(AQUI)

if not shutil.which('duckdb'):
    sys.exit("No encuentro el comando duckdb. Instálalo con: pip install -r requirements.txt")
if not os.path.exists('historico.parquet'):
    sys.exit("Falta historico.parquet. Ejecuta antes: duckdb -f 00_crear_historico.sql")
if not os.path.exists(os.path.join('..', 'events', 'live.ndjson')):
    sys.exit("No hay eventos todavía. En otra terminal: cd .. && python3 generate_events.py")

entorno = dict(os.environ)
for var in ('AI_AGENT', 'CLAUDECODE'):   # que el CLI pinte las tablas de siempre
    entorno.pop(var, None)

try:
    while True:
        r = subprocess.run(['duckdb', '-f', '03_dashboard.sql'], capture_output=True,
                           text=True, encoding='utf-8', errors='replace', env=entorno)
        os.system('cls' if os.name == 'nt' else 'clear')
        print("  ANALÍTICA WEB EN TIEMPO REAL · DuckDB leyendo events/live.ndjson + historico.parquet\n")
        print(r.stdout or r.stderr)
        print("\n  (se refresca cada 2 s · Ctrl+C para salir)")
        time.sleep(2)
except KeyboardInterrupt:
    print("\n👋 Panel cerrado.")
