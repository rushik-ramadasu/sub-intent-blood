# sub-intent-blood

A **100% pure Blood** rewrite of [`customer_subscription_intent`](https://github.com/rushik-ramadasu/customer_subscription_intent) — ML engine, customer segmentation, time-series forecasting, explainability, prescriptive recommendations, **AND server-side rendered (SSR) UI components** with zero external dependencies (no Python, no Node.js, no React, no npm).

Built with **Blood `v0.0.24`** (`anomalyco/blood`).

## Deploy to Render (One-Click Blueprint)

This repository includes a ready-to-deploy [`Dockerfile`](Dockerfile) and [`render.yaml`](render.yaml):

1. Go to [Render Dashboard](https://dashboard.render.com/) → **New** → **Blueprint**.
2. Connect `https://github.com/rushik-ramadasu/sub-intent-blood`.
3. Click **Apply** — Render builds the Blood compiler, compiles the single native Linux binary, runs `blood check` & `blood test --engine vm`, and starts `./sub_intent_blood serve` on `$PORT`.
4. On first startup, if `models/model.json` does not exist, the server automatically generates synthetic marketing data, trains the K-Means + Logistic Regression + Forecast models, and begins serving immediately.

Health check path: `/api/health`.

## Architecture

| Blood Module | Responsibility |
|---|---|
| `data_gen.blood` | Deterministic xorshift64* PRNG, Box-Muller normals, exponential call duration, macro sin/cos indicators, Q4 seasonality, CSV read/write |
| `kmeans.blood` | Z-score `Scaler` + K-Means (`k = 3`) customer behavioral segmentation |
| `model.blood` | L2-regularized logistic classifier (80/20 split, accuracy/precision/recall/F1) + `std.json` persistence |
| `forecast.blood` | Prophet-inspired monthly linear trend + Fourier annual seasonality + inflation/unemployment regressors fitted via ridge normal equations |
| `explain.blood` | Exact additive log-odds feature attributions + grid-search Next Best Action optimizer |
| `web_ui.blood` | **Pure Blood UI component library (SSR)**: typed `ui_header`, `ui_slider`, `ui_loan_select`, `ui_kpi_card`, `ui_attribution_bars`, `ui_recommendation_card`, `ui_forecast_svg`, and `render_dashboard_page` |
| `server.blood` | Built-in HTTP/1.1 server (`std.sys.Net`) bound to `0.0.0.0:$PORT` serving SSR HTML and JSON API |
| `main.blood` | CLI entry point (`demo`, `generate`, `train`, `predict`, `forecast`, `serve`) |

## Routes

- `GET /` — Full **100% Blood SSR** dashboard (accepts query params from the form: `age`, `income`, `loan`, `intensity`, `duration`, `inflation`, `unemployment`)
- `GET /api/health` — Render health check JSON
- `GET /api/model` — Held-out evaluation metrics JSON
- `GET /api/predict?age=35&income=50000&loan=0&intensity=0.5&duration=180&inflation=3.5&unemployment=4.0` — Prediction, segment, feature attributions, and Next Best Action JSON
- `GET /api/forecast?months=12&inflation=4.0&unemployment=4.5` — Monthly forecast JSON array

## Local Development

```sh
blood check
blood lint
blood test --engine vm
```

With a native linker (Clang 16+, or via Docker):

```sh
docker build -t sub-intent-blood .
docker run -p 8080:8080 sub-intent-blood
```

Open `http://localhost:8080`.

## License

MIT
