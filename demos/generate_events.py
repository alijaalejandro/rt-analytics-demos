#!/usr/bin/env python3
"""
Generador de eventos web en tiempo real (clase Real-Time Analytics, UFV dic-2026).

El MISMO flujo de eventos alimenta los tres motores de la sesión:

  python3 generate_events.py                      -> fichero events/live.ndjson (demo DuckDB)
  python3 generate_events.py --sink tinybird      -> Events API de Tinybird
  python3 generate_events.py --sink clickhouse    -> ClickHouse Cloud (opcional)

Opciones útiles:
  --rate 20              eventos por segundo (por defecto 5)
  --campaign             simula una campaña: se dispara el tráfico a /pricing desde ES
  --out carpeta          dónde escribir el fichero (solo --sink file)

Solo usa la librería estándar de Python: no hay que instalar nada.
"""
import argparse
import base64
import json
import os
import random
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone

PAGES = ['/home', '/products', '/about', '/pricing', '/contact',
         '/products/item-1', '/products/item-2']
COUNTRIES = ['ES', 'US', 'GB', 'FR', 'DE', 'IT', 'PT']
DEVICES = ['desktop', 'mobile', 'tablet']
BROWSERS = ['chrome', 'firefox', 'safari', 'edge']
REFERRERS = ['https://google.com', 'https://facebook.com', 'https://twitter.com',
             'https://linkedin.com', '/home']
EVENT_TYPES = ['page_view', 'click']


def generate_event(campaign=False):
    """Un evento aleatorio. Las horas van SIEMPRE en UTC (como now() en ClickHouse/Tinybird)."""
    page = random.choice(PAGES)
    country = random.choice(COUNTRIES)
    referrer = random.choice(REFERRERS)
    if campaign and random.random() < 0.7:      # 70 % del tráfico es de la campaña
        page, country, referrer = '/pricing', 'ES', 'https://linkedin.com'
    return {
        'timestamp': datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M:%S'),
        'session_id': f"sess_{random.randint(1, 50)}",
        'user_id': f"user_{random.randint(100, 999)}",
        'event_type': random.choice(EVENT_TYPES),
        'page_url': page,
        'referrer': referrer,
        'country': country,
        'device': random.choice(DEVICES),
        'browser': random.choice(BROWSERS),
    }


# ---------------------------------------------------------------- destinos ---

class FileSink:
    """Añade cada evento como una línea JSON a <out>/live.ndjson."""

    def __init__(self, out_dir):
        os.makedirs(out_dir, exist_ok=True)
        self.path = os.path.join(out_dir, 'live.ndjson')
        self.f = open(self.path, 'a', encoding='utf-8')
        print(f"Destino: fichero {self.path}")

    def send(self, events):
        self.f.write(''.join(json.dumps(e) + '\n' for e in events))
        self.f.flush()


class HttpSink:
    """Envía lotes de eventos (NDJSON) por HTTP POST."""

    def __init__(self, url, headers, label):
        self.url, self.headers = url, headers
        print(f"Destino: {label}")

    def send(self, events):
        body = '\n'.join(json.dumps(e) for e in events).encode('utf-8')
        req = urllib.request.Request(self.url, data=body, headers=self.headers, method='POST')
        try:
            with urllib.request.urlopen(req, timeout=10) as resp:
                resp.read()
        except urllib.error.HTTPError as err:
            detail = err.read().decode('utf-8', 'replace')[:300]
            raise RuntimeError(f"HTTP {err.code}: {detail}") from None


def need_env(name, hint):
    value = os.environ.get(name, '').strip()
    if not value:
        sys.exit(f"Falta la variable de entorno {name}. {hint}")
    return value


def make_sink(args):
    if args.sink == 'file':
        return FileSink(args.out)
    if args.sink == 'tinybird':
        host = need_env('TB_HOST', 'Ejemplo: export TB_HOST=https://api.europe-west2.gcp.tinybird.co').rstrip('/')
        token = need_env('TB_TOKEN', 'Cópialo con: tb token copy "admin"')
        return HttpSink(f"{host}/v0/events?name=web_events",
                        {'Authorization': f'Bearer {token}'},
                        f"Tinybird Events API ({host})")
    if args.sink == 'clickhouse':
        url = need_env('CH_URL', 'Ejemplo: export CH_URL=https://xxxx.eu-west-1.aws.clickhouse.cloud:8443').rstrip('/')
        user = os.environ.get('CH_USER', 'default')
        password = need_env('CH_PASSWORD', 'La contraseña del servicio de ClickHouse Cloud')
        auth = base64.b64encode(f"{user}:{password}".encode()).decode()
        query = 'INSERT%20INTO%20web_events%20FORMAT%20JSONEachRow'
        return HttpSink(f"{url}/?query={query}&date_time_input_format=best_effort",
                        {'Authorization': f'Basic {auth}'},
                        f"ClickHouse ({url})")
    sys.exit(f"Destino desconocido: {args.sink}")


# -------------------------------------------------------------------- main ---

def main():
    p = argparse.ArgumentParser(description="Generador de eventos web en tiempo real")
    p.add_argument('--sink', choices=['file', 'tinybird', 'clickhouse'], default='file')
    p.add_argument('--rate', type=float, default=5, help='eventos por segundo (def. 5)')
    p.add_argument('--out', default='events', help='carpeta de salida para --sink file')
    p.add_argument('--campaign', action='store_true', help='simula un pico de campaña (/pricing, ES)')
    p.add_argument('--seconds', type=float, default=0, help='parar tras N segundos (0 = hasta Ctrl+C)')
    args = p.parse_args()

    sink = make_sink(args)
    modo = "CAMPAÑA (/pricing desde ES)" if args.campaign else "tráfico normal"
    print(f"Generando ~{args.rate:g} eventos/segundo, {modo}. Ctrl+C para parar.\n")

    total, started, pending = 0, time.time(), 0.0
    try:
        while True:
            tick = time.time()
            pending += args.rate            # eventos que tocan en este segundo
            n = int(pending)
            pending -= n
            if n:
                batch = [generate_event(args.campaign) for _ in range(n)]
                try:
                    sink.send(batch)
                    total += n
                    e = batch[-1]
                    print(f"[{total:>7}] {e['timestamp']} UTC  +{n:<4} último: "
                          f"{e['event_type']:9} {e['page_url']:18} {e['country']} {e['device']}")
                except Exception as err:                      # seguimos intentando
                    print(f"  ⚠️  No se pudo enviar el lote: {err}")
            if args.seconds and time.time() - started >= args.seconds:
                break
            time.sleep(max(0.0, 1.0 - (time.time() - tick)))
    except KeyboardInterrupt:
        pass
    print(f"\n✅ Terminado. Eventos enviados: {total}")


if __name__ == '__main__':
    main()
