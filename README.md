# sub-intent-blood

A pure **Blood** rewrite of [`customer_subscription_intent`](https://github.com/rushik-ramadasu/customer_subscription_intent) — an AI-powered marketing optimization and customer subscription intent prediction system with zero external dependencies.

Built with **Blood `v0.0.24`** (`anomalyco/blood`).

## Architecture

| Blood Module | Original Python | Responsibility |
|---|---|---|
| `data_gen.blood` | `data_generator.py` | Deterministic synthetic marketing dataset generator (PCG64/xorshift64*, Box-Muller normals, Knuth exponential, macro sin/cos trends, Q4 seasonality) & CSV read/write |
| `kmeans.blood` | `subscription_model.py` (`StandardScaler`, `KMeans`) | Z-score feature scaling and K-Means (`k = 3`) customer behavioral segmentation |
| `model.blood` | `subscription_model.py` (`XGBClassifier`) | L2-regularized logistic classifier trained via gradient descent with 80/20 train/test split, accuracy/precision/recall/F1 metrics, and JSON persistence |
| `forecast.blood` | `subscription_model.py` (`Prophet`) | Monthly conversion-rate time-series model: linear trend + Fourier annual seasonality + inflation & unemployment regressors fitted via ridge normal equations |
| `explain.blood` | `marketing_optimization.py` / `streamlit_app.py` | Exact additive logit feature attribution (SHAP-style baseline decomposition) + prescriptive grid-search "Next Best Action" optimizer |
| `server.blood` | `streamlit_app.py` | Built-in HTTP/1.1 server (`std.sys.Net`) serving an interactive HTML dashboard (`/`) and JSON REST API (`/api/predict`, `/api/forecast`, `/api/health`) |
| `main.blood` | CLI entry point | Commands: `demo`, `generate`, `train`, `predict`, `forecast`, `serve` |

## Requirements

- [Blood toolchain](https://github.com/anomalyco/blood) (`v0.0.24`+)
- For native binaries: Clang 16+ (plus MSVC Build Tools + Windows SDK on Windows)
- For checks & VM tests: only the `blood` binary is needed (`blood check`, `blood lint`, `blood test --engine vm`)

## Quick Start

```sh
blood check
blood lint
blood test --engine vm
```

When a native linker toolchain is installed:

```sh
blood build
blood run -- demo
blood run -- generate data/synthetic_marketing_data.csv
blood run -- train data/synthetic_marketing_data.csv models/model.json
blood run -- predict models/model.json 35 50000 0 1 120 2.5 5.0
blood run -- forecast models/model.json 12 4.0 4.5
blood run -- serve models/model.json 8501
```

## HTTP Endpoints (`serve`)

- `GET /` — Interactive Marketing Optimization dashboard (sliders, conversion probability, customer segment, feature-influence bar chart, prescriptive recommendations, 12-month forecast SVG chart)
- `GET /api/health` — Service health JSON
- `GET /api/forecast?months=12&inflation=4.0&unemployment=4.5` — Forecast JSON array
- `GET /api/predict?age=35&income=50000&loan=0&intensity=1&duration=120&inflation=2.5&unemployment=5.0` — Prediction, segment, feature attributions, and recommended next-best action

## Verification Notes

- Verified with `blood 0.0.24`: `blood check`, `blood lint`, and `blood test --engine vm`.
- Native Windows executable linking requires Clang 16+, `lld-link`, MSVC C++ Build Tools, and the Windows SDK.

## License

MIT
