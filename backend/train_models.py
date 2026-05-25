"""Train and save machine learning models for the PSX QuantAnalyst backend.

Run from backend folder:
    python train_models.py

This script creates model files in model_trained/ using the same feature set
that the API expects.
"""

import os
import joblib
import numpy as np
import pandas as pd
import yfinance as yf
from sklearn.preprocessing import StandardScaler
from sklearn.neighbors import KNeighborsClassifier
from sklearn.ensemble import RandomForestClassifier, GradientBoostingClassifier
from sklearn.svm import SVC
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, accuracy_score

MODEL_DIR = "model_trained"
TICKERS = ["LUCK", "PPL","FFC", "TRG", "MCB", "UBL", "BAHL"]
MODELS = {
    "KNN": KNeighborsClassifier(n_neighbors=5),
    "Random_Forest": RandomForestClassifier(n_estimators=200, random_state=42),
    "Gradient_Boosting": GradientBoostingClassifier(n_estimators=150, random_state=42),
    "SVM": SVC(probability=True, kernel="rbf", random_state=42),
    "Logistic_Regression": LogisticRegression(max_iter=1000, random_state=42),
}
FEATURES = [
    "Return_1d",
    "Return_3d",
    "Return_5d",
    "SMA_10",
    "SMA_20",
    "SMA_50",
    "Volatility_10",
    "Momentum_10",
    "RSI",
    "Return_lag_1",
    "Return_lag_2",
    "Return_lag_3",
    "Return_lag_5",
    "Return_lag_7",
    "Volume",
]


def download_data(ticker, start="2018-01-01", end=None):
    end_date = end or pd.Timestamp.today().strftime("%Y-%m-%d")
    symbol = f"{ticker}.KA"
    df = yf.download(symbol, start=start, end=end_date, progress=False)
    if df.empty:
        raise RuntimeError(f"No data for ticker {symbol}")
    df.reset_index(inplace=True)
    return df


def engineer_features(df):
    df = df.copy()
    df["Return_1d"] = df["Close"].pct_change()
    df["Return_3d"] = df["Close"].pct_change(3)
    df["Return_5d"] = df["Close"].pct_change(5)
    df["SMA_10"] = df["Close"].rolling(10).mean()
    df["SMA_20"] = df["Close"].rolling(20).mean()
    df["SMA_50"] = df["Close"].rolling(50).mean()
    df["Volatility_10"] = df["Return_1d"].rolling(10).std()
    df["Momentum_10"] = df["Close"] - df["Close"].shift(10)
    delta = df["Close"].diff()
    gain = delta.clip(lower=0)
    loss = -delta.clip(upper=0)
    rs = gain.rolling(14).mean() / loss.rolling(14).mean()
    df["RSI"] = 100 - (100 / (1 + rs))
    for lag in [1, 2, 3, 5, 7]:
        df[f"Return_lag_{lag}"] = df["Return_1d"].shift(lag)
    df = df.dropna().reset_index(drop=True)
    return df


def prepare_dataset(ticker):
    df = download_data(ticker)
    features_df = engineer_features(df)
    features_df["Target"] = (features_df["Close"].shift(-1) > features_df["Close"]).astype(int)
    features_df = features_df.dropna().reset_index(drop=True)
    X = features_df[FEATURES].fillna(0)
    y = features_df["Target"].astype(int)
    return train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)


def save_model(ticker, model_name, model, scaler):
    os.makedirs(MODEL_DIR, exist_ok=True)
    model_path = os.path.join(MODEL_DIR, f"{ticker}_{model_name}.pkl")
    scaler_path = os.path.join(MODEL_DIR, f"{ticker}_{model_name}_scaler.pkl")
    joblib.dump(model, model_path)
    joblib.dump(scaler, scaler_path)
    print(f"Saved {model_path} and {scaler_path}")


def train_for_ticker(ticker):
    print(f"\nTraining models for {ticker}")
    X_train, X_test, y_train, y_test = prepare_dataset(ticker)
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)

    for model_name, model in MODELS.items():
        print(f"Training {model_name}...")
        clf = model
        clf.fit(X_train_scaled, y_train)
        y_pred = clf.predict(X_test_scaled)
        print(f"{model_name} accuracy: {accuracy_score(y_test, y_pred):.4f}")
        print(classification_report(y_test, y_pred, zero_division=0))
        save_model(ticker, model_name, clf, scaler)


def main():
    for ticker in TICKERS:
        train_for_ticker(ticker)
    print("\nTraining complete. Model files are in model_trained/")


if __name__ == "__main__":
    main()
