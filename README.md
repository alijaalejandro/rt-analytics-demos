# Real-Time Analytics · demos de clase
Gonzalo contribution

Material de las dos sesiones de **Real-Time Analytics** del Máster en Big Data & Analytics (UFV, diciembre de 2026).
Un mismo generador de eventos de navegación web se analiza con tres motores, de menos a más infraestructura:

| # | Motor | Qué enseña | Qué necesitas |
|---|---|---|---|
| 1 | **DuckDB** | Analítica columnar en tu portátil, el presente comparado con el histórico y una anomalía detectada en vivo | Python 3.9+ y `pip install` |
| 2 | **ClickHouse** | La misma idea sobre 11.000 millones de filas | Solo el navegador |
| 3 | **Tinybird** | Ingesta por HTTP y cada consulta publicada como API | Cuenta gratuita y su CLI |
| 4 | ClickHouse Cloud (opcional) | Tus propios eventos en un ClickHouse gestionado | Prueba gratuita |

## Qué hay en el repositorio

```
slides/sesion-1-teoria.html   Diapositivas de la sesión 1 (ábrelas con doble clic; flechas para avanzar)
TUTORIAL.html                 Guía paso a paso de la sesión 2, con lo que debe salir en pantalla
demos/generate_events.py      Generador de eventos (solo librería estándar de Python)
demos/1-duckdb/               Demo 1: SQL numerado 00→04, panel en vivo e interfaz web
demos/2-clickhouse/           Demo 2: consultas para el playground público
demos/3-tinybird/             Demo 3: data source y endpoints de Tinybird
tests/smoke_test.sh           Prueba automática de la demo 1 (~30 s)
```

Los datos **no** están en el repositorio: se generan en tu máquina (5 millones de eventos en unos segundos).

## Puesta en marcha (5 minutos)

> Trabaja fuera de Google Drive, iCloud o OneDrive: las demos escriben ficheros continuamente.

**1. Descarga el repositorio** (o bájalo como ZIP desde GitHub: botón *Code > Download ZIP*)

```bash
git clone https://github.com/alijaalejandro/rt-analytics-demos.git
cd rt-analytics-demos
```

**2. Crea el entorno e instala DuckDB** (el mismo 2.0.1 con el que se ha probado todo)

```bash
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
duckdb --version
```

Cada vez que abras una Terminal nueva, vuelve a activar el entorno (`source .venv/bin/activate`).

**3. Comprueba que todo funciona** (Mac y Linux; en Windows, usa Git Bash o sigue el paso 4)

```bash
bash tests/smoke_test.sh
```

Debe terminar con `Todo correcto ✅`.

## Demo 1 · DuckDB en tu portátil

Necesitas dos Terminales, las dos con el entorno activado.

**Terminal A**: crea el histórico (30 días, 5 M de eventos) y analízalo

```bash
cd demos/1-duckdb
duckdb -f 00_crear_historico.sql
duckdb -f 01_explorar_historico.sql
```

**Opcional: ver los datos en el navegador.** Abre la interfaz web de DuckDB y pega las consultas de `04_consultas_ui.sql`
(Ctrl+C para salir):

```bash
bash abrir_ui.sh                   # Windows: duckdb -ui
```

La UI no existe para Mac Intel. Si tu Mac tiene chip Apple pero tu Python es de Intel (aviso de «Rosetta»),
el script instala una vez un DuckDB nativo en `~/.duckdb-nativo`.

**Terminal B**: arranca el flujo de eventos en tiempo real

```bash
cd demos
python3 generate_events.py
```

**Terminal A**: consulta el presente y abre el panel en vivo

```bash
duckdb -f 02_tiempo_real.sql       # repítelo: los números cambian
bash dashboard.sh                  # Windows: python dashboard.py
```

**Terminal B**: provoca una campaña. Para el generador (Ctrl+C) y relánzalo así:

```bash
python3 generate_events.py --rate 30 --campaign
```

En unos segundos el panel marca `/pricing` con 🚨 ANOMALÍA: su cuota en el último minuto supera el doble de la habitual en el histórico.

## Demos 2 y 3

Están explicadas paso a paso en [`TUTORIAL.html`](TUTORIAL.html) (descárgalo y ábrelo en el navegador).
Resumen:

- **ClickHouse**: abre <https://play.clickhouse.com/play?user=play> y pega las consultas de `demos/2-clickhouse/consultas_playground.sql`.
- **Tinybird**: crea una cuenta en <https://cloud.tinybird.co>, instala la CLI y sigue la sección 3 del tutorial.

## Credenciales

Tinybird y ClickHouse Cloud piden un token o una contraseña. Se pasan como variables de entorno
(ver `.env.example`) y **nunca** se guardan en el repositorio: `.env` está en `.gitignore`.

## Si algo falla

| Síntoma | Arreglo |
|---|---|
| `duckdb: command not found` | Activa el entorno: `source .venv/bin/activate` |
| «Falta historico.parquet» | Ejecuta `duckdb -f 00_crear_historico.sql` dentro de `demos/1-duckdb` |
| «No hay eventos todavía» | Lanza el generador desde `demos/`, no desde `demos/1-duckdb` |
| Usuarios activos a 0 con el generador en marcha | Borra los eventos antiguos: `rm demos/events/live.ndjson` |
| `duckdb -ui` da «Failed to download extension "ui"» (HTTP 404) | Usa `bash abrir_ui.sh`. En un Mac Intel no hay UI: `duckdb -f 04_consultas_ui.sql` |
| El panel va lento tras mucho rato | El fichero vivo ha crecido: bórralo como en la fila anterior |

Más casos en la última sección de `TUTORIAL.html`.

## Licencia

Código y material bajo licencia [MIT](LICENSE). Puedes usarlo, copiarlo y adaptarlo citando la fuente.
