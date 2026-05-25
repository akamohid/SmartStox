<div align="center">

# 📈 SmartStox — PSX QuantAnalyst

### ML-Powered Stock Forecasting & Signal Intelligence for the Pakistan Stock Exchange

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)](https://flutter.dev)
[![Python](https://img.shields.io/badge/Python-3.10%2B-blue?style=flat-square&logo=python)](https://python.org)
[![Flask](https://img.shields.io/badge/Flask-REST%20API-000000?style=flat-square&logo=flask)](https://flask.palletsprojects.com)
[![scikit-learn](https://img.shields.io/badge/scikit--learn-ML%20Models-F7931E?style=flat-square&logo=scikit-learn)](https://scikit-learn.org)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

> 🤖 A full-stack intelligent trading assistant that combines five ML classifiers, Monte Carlo simulation, and real-time PSX fundamentals — delivered through a sleek Flutter mobile app with a Flask REST backend.

</div>

---

## 📋 Contents

- [About the Project](#-about-the-project)
- [Key Features](#-key-features)
- [Architecture](#-architecture)
- [ML Models](#-ml-models)
- [API Endpoints](#-api-endpoints)
- [Repo Structure](#-repo-structure)
- [Getting Started](#-getting-started)
- [Team](#-team)

---

## 🔍 About the Project

SmartStox is an end-to-end quantitative analysis platform built specifically for the **Pakistan Stock Exchange (PSX)**. It bridges the gap between institutional-grade analysis and retail investors by exposing production-trained ML models through a clean, responsive Flutter interface.

The system supports **multi-ticker forecasting** (LUCK, FFC, BAHL, MCB, and more), generates **buy/sell/hold signals** from an ensemble of five classifiers, runs **Monte Carlo simulations** for risk modeling, and surfaces **live fundamental data** — all from a single mobile app.

---

## 🏆 Key Features

| Feature | Description |
|---|---|
| 🎯 **Signal Intelligence** | Ensemble voting across 5 ML classifiers for BUY / SELL / HOLD signals |
| 📊 **Multi-Model Forecast** | Random Forest, Gradient Boosting, SVM, KNN, Logistic Regression |
| 🎲 **Monte Carlo Simulation** | Risk-adjusted return scenarios with configurable iterations |
| 📉 **Interactive Charts** | Candlestick + technical overlays via `syncfusion_flutter_charts` |
| 🏦 **PSX Fundamentals** | P/E ratio, market cap, 52-week high, sector data, curated news |
| 🌐 **Flask REST Backend** | Live yfinance data ingestion + pre-trained `.pkl` model serving |
| 🌙 **Dark Theme UI** | Material 3 dark design with gradient accents and smooth tab navigation |
| ⚡ **Provider Architecture** | Clean state management with `ForecastProvider` + `ApiService` |

---

## 🏗️ Architecture

```
┌──────────────────────────────────────────┐
│           Flutter App (Mobile)           │
│  HomeScreen → TabController (4 tabs)     │
│  • Signal Box  • Charts  • Fundamentals  │
│         Provider + Dio HTTP Client       │
└───────────────────┬──────────────────────┘
                    │ REST (JSON)
┌───────────────────▼──────────────────────┐
│         Flask API Server (Python)        │
│  /api/forecast  /api/monte-carlo         │
│  /api/fundamentals  /api/assets          │
│         yfinance + joblib models         │
└───────────────────┬──────────────────────┘
                    │
┌───────────────────▼──────────────────────┐
│      Pre-Trained .pkl Models (scikit)    │
│  {TICKER}_{Model}.pkl + scaler.pkl       │
│  Tickers: LUCK, FFC, BAHL, MCB, ...     │
└──────────────────────────────────────────┘
```

---

## 🤖 ML Models

Five classifiers are trained per ticker and served via the backend:

| Classifier | Use Case |
|---|---|
| **Random Forest** | Primary ensemble learner; strong baseline |
| **Gradient Boosting** | Captures non-linear momentum patterns |
| **Support Vector Machine** | High-dimensional feature boundary detection |
| **K-Nearest Neighbors** | Local price-pattern similarity |
| **Logistic Regression** | Probabilistic signal calibration |

Each model ships with a paired `_scaler.pkl` for feature normalization. All models are pre-trained on historical PSX OHLCV data and stored under `backend/model_trained/`.

---

## 🔌 API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Server health check |
| `GET` | `/api/assets` | List of supported PSX tickers |
| `GET` | `/api/models` | Available ML models |
| `POST` | `/api/forecast` | Run signal forecast for a ticker |
| `GET` | `/api/fundamentals/<ticker>` | Company fundamentals + news |
| `POST` | `/api/monte-carlo` | Run Monte Carlo risk simulation |

---

## 📁 Repo Structure

```
SmartStox/
│
├── backend/
│   ├── api_server.py                  # Flask REST API server
│   └── model_trained/
│       ├── {TICKER}_Random_Forest.pkl
│       ├── {TICKER}_Gradient_Boosting.pkl
│       ├── {TICKER}_SVM.pkl
│       ├── {TICKER}_KNN.pkl
│       ├── {TICKER}_Logistic_Regression.pkl
│       └── {TICKER}_*_scaler.pkl      # Feature scalers (paired)
│
├── lib/
│   ├── main.dart                      # App entry point + theme + providers
│   ├── config/
│   │   ├── constants.dart             # Colors, typography, spacing
│   │   └── api_config.dart            # Base URL, timeouts
│   ├── models/
│   │   ├── forecast_model.dart        # Forecast response data models
│   │   ├── fundamental_model.dart     # Fundamentals data models
│   │   └── monte_carlo_model.dart     # Monte Carlo result models
│   ├── providers/
│   │   └── forecast_provider.dart     # Global state (ChangeNotifier)
│   ├── screens/
│   │   └── home_screen.dart           # Main 4-tab sliver interface
│   ├── services/
│   │   └── api_service.dart           # Dio HTTP client + API calls
│   └── widgets/
│       ├── chart_widget.dart          # Candlestick + overlay charts
│       ├── metric_card.dart           # KPI card components
│       └── signal_box.dart            # BUY/SELL/HOLD signal display
│
├── android/                           # Android platform files
├── ios/                               # iOS platform files
├── web/                               # Web platform files
├── pubspec.yaml                       # Flutter dependencies
├── requirements.txt                   # Python backend dependencies
├── .gitignore
└── README.md
```

---

## 🚀 Getting Started

### Backend (Flask API)

**1. Install Python dependencies**

```bash
pip install -r requirements.txt
```

**2. Start the API server**

```bash
cd backend
python api_server.py
```

> Server runs at `http://localhost:5000` by default. Update `lib/config/api_config.dart` with your machine's LAN IP to connect from a physical device.

---

### Flutter App

**Requirements:** Flutter 3.x, Dart SDK ≥ 3.0.0

**1. Install Flutter dependencies**

```bash
flutter pub get
```

**2. Run the app**

```bash
flutter run
```

> Tested on Android. iOS and Web builds are supported but not the primary targets.

---

### Quick Config

Update `lib/config/api_config.dart` to point to your backend:

```dart
static const String baseUrl = 'http://YOUR_LOCAL_IP:5000';
```

---

## 👥 Team

- **Mohid Arshad** — [GitHub](https://github.com/akamohid) | [LinkedIn](https://www.linkedin.com/in/akamohid/)
- **Mohammad Hasnain** — [LinkedIn](https://www.linkedin.com/in/mohammad-hasnain-3670452a7/)

---

<div align="center">
Built with 📊 data, 🤖 models, and way too much time on KSE-100 charts.
</div>
