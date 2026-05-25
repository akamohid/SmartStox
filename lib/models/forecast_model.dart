/// lib/models/forecast_model.dart
/// Models for forecast API responses

class ForecastResponse {
  final bool success;
  final String ticker;
  final String model;
  final bool modelLoaded;
  final TechnicalData technicalData;
  final PredictionData prediction;
  final List<ChartPoint> chartData;
  final String timestamp;

  ForecastResponse({
    required this.success,
    required this.ticker,
    required this.model,
    required this.modelLoaded,
    required this.technicalData,
    required this.prediction,
    required this.chartData,
    required this.timestamp,
  });

  /// Parse JSON response from API
  factory ForecastResponse.fromJson(Map<String, dynamic> json) {
    return ForecastResponse(
      success: json['success'] ?? false,
      ticker: json['ticker'] ?? '',
      model: json['model'] ?? '',
      modelLoaded: json['model_loaded'] ?? false,
      technicalData: TechnicalData.fromJson(json['technical_data'] ?? {}),
      prediction: PredictionData.fromJson(json['prediction'] ?? {}),
      chartData: _parseChartData(json['chart_data']),
      timestamp: json['timestamp'] ?? '',
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'ticker': ticker,
      'model': model,
      'model_loaded': modelLoaded,
      'technical_data': technicalData.toJson(),
      'prediction': prediction.toJson(),
      'chart_data': chartData.map((e) => e.toJson()).toList(),
      'timestamp': timestamp,
    };
  }

  static List<ChartPoint> _parseChartData(dynamic data) {
    if (data is! List) return [];
    return data
        .map((e) {
      try {
        return ChartPoint.fromJson(e);
      } catch (e) {
        return null;
      }
    })
        .whereType<ChartPoint>()
        .toList();
  }

  @override
  String toString() =>
      'ForecastResponse(success: $success, ticker: $ticker, signal: ${prediction.signal})';
}

class TechnicalData {
  final double closePrice;
  final double openPrice;
  final double highPrice;
  final double lowPrice;
  final double volume;
  final double rsi;
  final double momentum;
  final double volatility;

  TechnicalData({
    required this.closePrice,
    required this.openPrice,
    required this.highPrice,
    required this.lowPrice,
    required this.volume,
    required this.rsi,
    required this.momentum,
    required this.volatility,
  });

  factory TechnicalData.fromJson(Map<String, dynamic> json) {
    return TechnicalData(
      closePrice: _toDouble(json['close_price']),
      openPrice: _toDouble(json['open_price']),
      highPrice: _toDouble(json['high_price']),
      lowPrice: _toDouble(json['low_price']),
      volume: _toDouble(json['volume']),
      rsi: _toDouble(json['rsi']),
      momentum: _toDouble(json['momentum']),
      volatility: _toDouble(json['volatility']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'close_price': closePrice,
      'open_price': openPrice,
      'high_price': highPrice,
      'low_price': lowPrice,
      'volume': volume,
      'rsi': rsi,
      'momentum': momentum,
      'volatility': volatility,
    };
  }

  /// Calculate daily change percentage with safeguard against division by zero
  double get priceChange {
    if (openPrice == 0) return 0.0;
    final change = (closePrice - openPrice) / openPrice * 100;
    return change.isFinite ? change : 0.0;
  }

  /// Format close price as string
  String get closePriceFormatted => closePrice.toStringAsFixed(2);

  /// Check if RSI is overbought (>70) or oversold (<30)
  bool get isOverbought => rsi > 70;
  bool get isOversold => rsi < 30;

  @override
  String toString() => 'TechnicalData(close: $closePrice, rsi: $rsi)';
}

class PredictionData {
  final String signal; // BUY, SELL, NEUTRAL
  final double confidence;
  final int predictionValue; // 1: BUY, 0: SELL

  PredictionData({
    required this.signal,
    required this.confidence,
    required this.predictionValue,
  });

  factory PredictionData.fromJson(Map<String, dynamic> json) {
    return PredictionData(
      signal: json['signal'] ?? 'NEUTRAL',
      confidence: _toDouble(json['confidence']),
      predictionValue: json['prediction_value'] ?? -1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'signal': signal,
      'confidence': confidence,
      'prediction_value': predictionValue,
    };
  }

  /// Get signal emoji
  String get signalEmoji {
    if (signal == 'BUY') return '🔼';
    if (signal == 'SELL') return '🔽';
    return '➡️';
  }

  /// Check if signal is strong (>80% confidence)
  bool get isStrong => confidence > 80;

  /// Check if signal is weak (<50% confidence)
  bool get isWeak => confidence < 50;

  @override
  String toString() => 'PredictionData(signal: $signal, confidence: $confidence%)';
}

class ChartPoint {
  final String date;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  ChartPoint({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  factory ChartPoint.fromJson(Map<String, dynamic> json) {
    return ChartPoint(
      date: json['Date'] ?? '',
      open: _toDouble(json['Open']),
      high: _toDouble(json['High']),
      low: _toDouble(json['Low']),
      close: _toDouble(json['Close']),
      volume: _toDouble(json['Volume']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Date': date,
      'Open': open,
      'High': high,
      'Low': low,
      'Close': close,
      'Volume': volume,
    };
  }

  /// Calculate daily return percentage
  double get dailyReturn {
    if (open == 0) return 0.0;
    final ret = (close - open) / open * 100;
    return ret.isFinite ? ret : 0.0;
  }

  /// Check if bullish candle (close > open)
  bool get isBullish => close > open;

  /// Get candle body height
  double get bodyHeight => (close - open).abs();

  /// Get candle high-low range
  double get candleRange => high - low;

  @override
  String toString() => 'ChartPoint(date: $date, close: $close)';
}

/// Helper function to safely convert to double
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

/// Asset model for dropdown
class Asset {
  final String symbol;
  final String name;

  Asset({required this.symbol, required this.name});

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
    );
  }

  @override
  String toString() => name;
}

/// Model for dropdown
class MLModel {
  final String id;
  final String name;

  MLModel({required this.id, required this.name});

  factory MLModel.fromJson(Map<String, dynamic> json) {
    return MLModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }

  @override
  String toString() => name;
}