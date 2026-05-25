"""
PSX QuantAnalyst Pro - Flask API Server
Convert your Streamlit app to a REST API for Flutter
Run with: python api_server.py
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
import yfinance as yf
import pandas as pd
import numpy as np
import joblib
from datetime import date, timedelta
import os
from dotenv import load_dotenv
import logging

# Load environment variables
load_dotenv()

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize Flask app
app = Flask(__name__)
CORS(app, resources={r"/api/*": {"origins": "*"}})

# Static Database (same as your Streamlit app)
COMPANY_DB = {
    "LUCK": {
        "name": "Lucky Cement Limited",
        "sector": "Cement & Construction",
        "industry": "Building Materials",
        "market_cap": "250.4B PKR",
        "pe_ratio": "6.45",
        "high_52": "950.00",
        "summary": "Lucky Cement Limited is the flagship company of the Yunus Brothers Group and the largest producer and exporter of cement in Pakistan. The company has diversified into automobile manufacturing (Kia/Peugeot), power generation, and chemicals. It operates through segments including Cement, Polyester, Automobiles, and Power.",
        "news": [
            {"title": "Lucky Cement announces share buyback program", "source": "PSX Notices", "date": "2024-Q3"},
            {"title": "Construction sector sees uptick in demand as coal prices stabilize", "source": "Business Recorder", "date": "Recent"},
            {"title": "Lucky Core Industries expands footprint in chemical sector", "source": "Dawn News", "date": "Recent"},
            {"title": "Analyst Briefing: LUCK outperforms KSE-100 index in FY24", "source": "Brokerage Report", "date": "Recent"}
        ]
    },
    "PPL": {
        "name": "Pakistan Petroleum Limited",
        "sector": "Energy",
        "industry": "Oil & Gas Exploration",
        "market_cap": "310.2B PKR",
        "pe_ratio": "3.80",
        "high_52": "125.50",
        "summary": "Pakistan Petroleum Limited (PPL) is a key player in the hydrocarbon sector for over 60 years. PPL operates the major Sui Gas Field and contributes over 20% of the country's total natural gas supplies. The company focuses on exploration, development, and production of oil and natural gas resources.",
        "news": [
            {"title": "PPL discovers new gas reserves in Sindh province", "source": "PSX Filing", "date": "2024-Q3"},
            {"title": "Oil & Gas sector dividends attract foreign investors", "source": "Profit Magazine", "date": "Recent"},
            {"title": "Government evaluates circular debt resolution for energy companies", "source": "Geo News", "date": "Recent"},
            {"title": "PPL posts record profit after tax for the half-year", "source": "Financial Times", "date": "Recent"}
        ]
    },
    "FFC": {
        "name": "Fauji Fertilizer Company Limited",
        "sector": "Chemicals",
        "industry": "Fertilizers",
        "market_cap": "85.6B PKR",
        "pe_ratio": "8.92",
        "high_52": "180.00",
        "summary": "Fauji Fertilizer Company Limited (FFC) is one of Pakistan's largest fertilizer manufacturers and distributors. The company produces urea, DAP, and other fertilizers, serving both domestic and international markets. FFC is part of the Fauji Foundation and plays a crucial role in Pakistan's agricultural sector.",
        "news": [
            {"title": "FFC reports strong Q3 earnings driven by higher urea prices", "source": "Business Recorder", "date": "2024-Q3"},
            {"title": "Fertilizer sector benefits from government subsidy programs", "source": "Dawn News", "date": "Recent"},
            {"title": "FFC expands distribution network in Punjab province", "source": "Profit Magazine", "date": "Recent"},
            {"title": "Analyst Briefing: FFC maintains dividend payout despite market volatility", "source": "Brokerage Report", "date": "Recent"}
        ]
    },
    "TRG": {
        "name": "TRG Pakistan Limited",
        "sector": "Textile",
        "industry": "Textile Manufacturing",
        "market_cap": "12.4B PKR",
        "pe_ratio": "15.30",
        "high_52": "45.00",
        "summary": "TRG Pakistan Limited is a leading textile manufacturer specializing in yarn, fabric, and home textiles. The company exports to major international markets and is known for its quality products and sustainable manufacturing practices. TRG operates multiple production facilities across Pakistan.",
        "news": [
            {"title": "TRG secures major export order from European buyers", "source": "Textile Today", "date": "2024-Q3"},
            {"title": "Textile industry sees recovery in export orders", "source": "Business Recorder", "date": "Recent"},
            {"title": "TRG invests in sustainable dyeing technology", "source": "Dawn News", "date": "Recent"},
            {"title": "Analyst Briefing: TRG outperforms in value-added textile segment", "source": "Brokerage Report", "date": "Recent"}
        ]
    },
    "MCB": {
        "name": "Muslim Commercial Bank Limited",
        "sector": "Financial Services",
        "industry": "Banking",
        "market_cap": "145.8B PKR",
        "pe_ratio": "7.25",
        "high_52": "220.00",
        "summary": "Muslim Commercial Bank (MCB) is one of Pakistan's largest commercial banks with a nationwide network of branches and ATMs. The bank offers comprehensive financial services including retail banking, corporate banking, Islamic banking, and investment banking. MCB is known for its digital banking initiatives and strong financial performance.",
        "news": [
            {"title": "MCB announces digital transformation initiative", "source": "Business Recorder", "date": "2024-Q3"},
            {"title": "Banking sector shows resilience amid economic challenges", "source": "Dawn News", "date": "Recent"},
            {"title": "MCB launches new Islamic banking products", "source": "Profit Magazine", "date": "Recent"},
            {"title": "Analyst Briefing: MCB maintains strong capital adequacy ratios", "source": "Brokerage Report", "date": "Recent"}
        ]
    },
    "UBL": {
        "name": "United Bank Limited",
        "sector": "Financial Services",
        "industry": "Banking",
        "market_cap": "98.7B PKR",
        "pe_ratio": "6.85",
        "high_52": "195.00",
        "summary": "United Bank Limited (UBL) is a major commercial bank in Pakistan offering a wide range of financial services. The bank has a strong presence in retail and corporate banking, with a focus on digital banking solutions and customer service excellence. UBL is part of the Bestway Group and maintains high standards of corporate governance.",
        "news": [
            {"title": "UBL reports record profits for FY24", "source": "Business Recorder", "date": "2024-Q3"},
            {"title": "Banking sector dividends attract investor interest", "source": "Dawn News", "date": "Recent"},
            {"title": "UBL expands branch network in rural areas", "source": "Profit Magazine", "date": "Recent"},
            {"title": "Analyst Briefing: UBL shows strong asset quality metrics", "source": "Brokerage Report", "date": "Recent"}
        ]
    },
    "BAHL": {
        "name": "Bank Al Habib Limited",
        "sector": "Financial Services",
        "industry": "Banking",
        "market_cap": "67.3B PKR",
        "pe_ratio": "9.15",
        "high_52": "110.00",
        "summary": "Bank Al Habib Limited (BAHL) is a prominent Islamic bank in Pakistan offering Sharia-compliant financial services. The bank provides retail banking, corporate banking, and investment services while maintaining Islamic principles. BAHL is known for its ethical banking practices and community development initiatives.",
        "news": [
            {"title": "BAHL launches new Islamic financing products", "source": "Business Recorder", "date": "2024-Q3"},
            {"title": "Islamic banking sector grows amid rising demand", "source": "Dawn News", "date": "Recent"},
            {"title": "BAHL partners with fintech companies for digital solutions", "source": "Profit Magazine", "date": "Recent"},
            {"title": "Analyst Briefing: BAHL maintains strong liquidity position", "source": "Brokerage Report", "date": "Recent"}
        ]
    }
}

# ============ HELPER FUNCTIONS ============

def get_market_data(ticker, start, end):
    """Fetch market data from Yahoo Finance"""
    try:
        logger.info(f"Fetching data for {ticker} from {start} to {end}")
        fetch_start = start - timedelta(days=90)
        
        # Add .KA suffix for PSX stocks
        ticker_symbol = f"{ticker}.KA"
        df = yf.download(ticker_symbol, start=fetch_start, end=end, progress=False)
        
        if df.empty:
            logger.warning(f"No data returned for {ticker_symbol}")
            return None
        
        if isinstance(df.columns, pd.MultiIndex):
            df.columns = df.columns.get_level_values(0)
        
        df.reset_index(inplace=True)
        df['Date'] = df['Date'].astype(str)
        
        logger.info(f"Successfully fetched {len(df)} records")
        return df.to_dict(orient='records')
    
    except Exception as e:
        logger.error(f"Error fetching data: {str(e)}")
        return None

def engineer_features(df):
    """Create technical indicators and features"""
    try:
        df = df.copy()
        
        # Returns
        df['Return_1d'] = df['Close'].pct_change()
        df['Return_3d'] = df['Close'].pct_change(3)
        df['Return_5d'] = df['Close'].pct_change(5)
        
        # Simple Moving Averages
        df['SMA_10'] = df['Close'].rolling(10).mean()
        df['SMA_20'] = df['Close'].rolling(20).mean()
        df['SMA_50'] = df['Close'].rolling(50).mean()
        
        # Volatility
        df['Volatility_10'] = df['Return_1d'].rolling(10).std()
        
        # Momentum
        df['Momentum_10'] = df['Close'] - df['Close'].shift(10)
        
        # RSI Calculation
        delta = df['Close'].diff()
        gain = delta.clip(lower=0)
        loss = -delta.clip(upper=0)
        rs = gain.rolling(14).mean() / loss.rolling(14).mean()
        df['RSI'] = 100 - (100 / (1 + rs))
        
        # Lagged returns
        for lag in [1, 2, 3, 5, 7]:
            df[f'Return_lag_{lag}'] = df['Return_1d'].shift(lag)
        
        # Drop NaN values
        df = df.dropna()
        
        logger.info(f"Engineered features for {len(df)} records")
        return df
    
    except Exception as e:
        logger.error(f"Error engineering features: {str(e)}")
        return None

def run_monte_carlo(last_price, days, simulations, volatility):
    """Run Monte Carlo simulation"""
    try:
        logger.info(f"Running Monte Carlo: {simulations} simulations, {days} days")
        simulation_df = pd.DataFrame()
        
        for x in range(simulations):
            price_series = []
            price = last_price * (1 + np.random.normal(0, volatility))
            price_series.append(price)
            
            for y in range(days):
                price = price_series[-1] * (1 + np.random.normal(0, volatility))
                price_series.append(price)
            
            simulation_df[x] = price_series
        
        logger.info("Monte Carlo simulation completed")
        return simulation_df
    
    except Exception as e:
        logger.error(f"Error in Monte Carlo: {str(e)}")
        return None

# ============ API ENDPOINTS ============

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        "status": "online",
        "message": "PSX QuantAnalyst API running",
        "timestamp": str(pd.Timestamp.now())
    }), 200

@app.route('/api/assets', methods=['GET'])
def get_assets():
    """Get list of available assets"""
    try:
        assets = [
            {"symbol": "LUCK", "name": "Lucky Cement (LUCK)"},
            {"symbol": "PPL", "name": "Pakistan Petroleum (PPL)"},
            {"symbol": "FFC", "name": "Fauji Fertilizer (FFC)"},
            {"symbol": "TRG", "name": "TRG Pakistan (TRG)"},
            {"symbol": "MCB", "name": "Muslim Commercial Bank (MCB)"},
            {"symbol": "UBL", "name": "United Bank (UBL)"},
            {"symbol": "BAHL", "name": "Bank Al Habib (BAHL)"}
        ]
        return jsonify(assets), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/api/models', methods=['GET'])
def get_models():
    """Get available ML models"""
    try:
        models = [
            {"id": "KNN", "name": "K-Nearest Neighbors (KNN)"},
            {"id": "Random_Forest", "name": "Random Forest Regressor"},
            {"id": "Gradient_Boosting", "name": "Gradient Boosting"},
            {"id": "SVM", "name": "Support Vector Machine"},
            {"id": "Logistic_Regression", "name": "Logistic Regression"}
        ]
        return jsonify(models), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/api/forecast', methods=['POST'])
def forecast():
    """Main forecast endpoint"""
    try:
        data = request.json
        
        # Validate input
        if not data or 'ticker' not in data:
            return jsonify({"success": False, "error": "Missing ticker"}), 400
        
        ticker = data.get('ticker')
        model_type = data.get('model', 'Random_Forest')
        start_date = data.get('start_date', '2023-01-01')
        end_date = data.get('end_date', str(date.today()))
        
        logger.info(f"Forecast request: {ticker}, {model_type}, {start_date} to {end_date}")
        
        # Convert string dates to date objects
        start_date = pd.to_datetime(start_date).date()
        end_date = pd.to_datetime(end_date).date()
        
        # Fetch data
        raw_data = get_market_data(ticker, start_date, end_date)
        if not raw_data:
            return jsonify({
                "success": False,
                "error": "Failed to fetch market data"
            }), 400
        
        # Convert to DataFrame
        df = pd.DataFrame(raw_data)
        df['Date'] = pd.to_datetime(df['Date'])
        df = df.sort_values('Date')
        
        # Engineer features
        processed_df = engineer_features(df)
        if processed_df is None:
            return jsonify({
                "success": False,
                "error": "Failed to engineer features"
            }), 400
        
        latest_vector = processed_df.tail(1)
        
        # Load model and make prediction
        model_path = f"model_trained/{ticker}_{model_type}.pkl"
        scaler_path = f"model_trained/{ticker}_{model_type}_scaler.pkl"
        
        prediction = None
        confidence = 0.0
        model_loaded = False
        
        if os.path.exists(model_path) and os.path.exists(scaler_path):
            try:
                model = joblib.load(model_path)
                scaler = joblib.load(scaler_path)
                
                features = ['Return_1d','Return_3d','Return_5d','SMA_10','SMA_20','SMA_50',
                            'Volatility_10','Momentum_10','RSI','Return_lag_1','Return_lag_2',
                            'Return_lag_3','Return_lag_5','Return_lag_7','Volume']
                
                X_input = latest_vector[features].fillna(0)
                X_scaled = scaler.transform(X_input)
                prediction = int(model.predict(X_scaled)[0])
                
                try:
                    probs = model.predict_proba(X_scaled)[0]
                    confidence = float(max(probs) * 100)
                except:
                    confidence = 75.0  # Default confidence if proba not available
                
                model_loaded = True
                logger.info(f"Model loaded and prediction made: {prediction}")
            except Exception as e:
                logger.warning(f"Model loading failed: {str(e)}")
        else:
            logger.warning(f"Model files not found: {model_path}")
        
        # Prepare response
        latest_data = df.iloc[-1]
        rsi = float(latest_vector['RSI'].values[0]) if not pd.isna(latest_vector['RSI'].values[0]) else 50.0
        momentum = float(latest_vector['Momentum_10'].values[0]) if not pd.isna(latest_vector['Momentum_10'].values[0]) else 0.0
        volatility = float(latest_vector['Volatility_10'].values[0]) if not pd.isna(latest_vector['Volatility_10'].values[0]) else 0.0
        
        response = {
            "success": True,
            "ticker": ticker,
            "model": model_type,
            "model_loaded": model_loaded,
            "technical_data": {
                "close_price": float(latest_data['Close']),
                "open_price": float(latest_data['Open']),
                "high_price": float(latest_data['High']),
                "low_price": float(latest_data['Low']),
                "volume": float(latest_data['Volume']),
                "rsi": rsi,
                "momentum": momentum,
                "volatility": volatility
            },
            "prediction": {
                "signal": "BUY" if prediction == 1 else "SELL" if prediction == 0 else "NEUTRAL",
                "confidence": confidence,
                "prediction_value": prediction
            },
            "chart_data": raw_data[-30:],  # Last 30 days for charting
            "timestamp": str(pd.Timestamp.now())
        }
        
        return jsonify(response), 200
    
    except Exception as e:
        logger.error(f"Forecast error: {str(e)}")
        return jsonify({"success": False, "error": str(e)}), 500

@app.route('/api/fundamentals/<ticker>', methods=['GET'])
def get_fundamentals(ticker):
    """Get company fundamentals"""
    try:
        info = COMPANY_DB.get(ticker)
        if not info:
            return jsonify({"error": "Ticker not found"}), 404
        return jsonify(info), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/api/monte-carlo', methods=['POST'])
def monte_carlo():
    """Monte Carlo simulation endpoint"""
    try:
        data = request.json
        
        if not data:
            return jsonify({"error": "No data provided"}), 400
        
        ticker = data.get('ticker', 'UNKNOWN')
        days = data.get('days', 30)
        simulations = data.get('simulations', 50)
        last_price = data.get('last_price')
        volatility = data.get('volatility')
        
        if not all([last_price, volatility]):
            return jsonify({"error": "Missing last_price or volatility"}), 400
        
        logger.info(f"Monte Carlo: {ticker}, {days} days, {simulations} simulations")
        
        sim_df = run_monte_carlo(last_price, days, simulations, volatility)
        
        if sim_df is None:
            return jsonify({"error": "Monte Carlo simulation failed"}), 500
        
        # Convert to list format for JSON
        simulations_data = {str(int(col)): sim_df[col].tolist() for col in sim_df.columns}
        
        response = {
            "success": True,
            "ticker": ticker,
            "current_price": float(last_price),
            "simulations": simulations_data,
            "days": days,
            "timestamp": str(pd.Timestamp.now())
        }
        
        return jsonify(response), 200
    
    except Exception as e:
        logger.error(f"Monte Carlo error: {str(e)}")
        return jsonify({"success": False, "error": str(e)}), 500

# Error handlers
@app.errorhandler(404)
def not_found(error):
    return jsonify({"error": "Endpoint not found"}), 404

@app.errorhandler(500)
def internal_error(error):
    return jsonify({"error": "Internal server error"}), 500

if __name__ == '__main__':
    logger.info("Starting PSX QuantAnalyst API Server...")
    logger.info("Server running on http://0.0.0.0:5000")
    logger.info("API base URL: http://localhost:5000/api")
    logger.info("Test health: curl http://localhost:5000/api/health")
    
    app.run(
        debug=True,
        host='0.0.0.0',
        port=5000,
        threaded=True
    )
