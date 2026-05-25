/// lib/models/monte_carlo_model.dart
/// Models for Monte Carlo simulation data

import 'dart:math';

class MonteCarloResponse {
  final bool success;
  final String ticker;
  final double currentPrice;
  final Map<int, List<double>> simulations;
  final int days;
  final String timestamp;

  MonteCarloResponse({
    required this.success,
    required this.ticker,
    required this.currentPrice,
    required this.simulations,
    required this.days,
    required this.timestamp,
  });

  factory MonteCarloResponse.fromJson(Map<String, dynamic> json) {
    return MonteCarloResponse(
      success: json['success'] ?? false,
      ticker: json['ticker'] ?? '',
      currentPrice: _toDouble(json['current_price']),
      simulations: _parseSimulations(json['simulations']),
      days: json['days'] ?? 30,
      timestamp: json['timestamp'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'ticker': ticker,
      'current_price': currentPrice,
      'simulations': simulations,
      'days': days,
      'timestamp': timestamp,
    };
  }

  static Map<int, List<double>> _parseSimulations(dynamic data) {
    if (data is! Map) return {};

    final Map<int, List<double>> result = {};

    data.forEach((key, value) {
      try {
        final index = int.parse(key.toString());
        final prices = (value as List)
            .map((e) => _toDouble(e))
            .toList();
        result[index] = prices;
      } catch (e) {
        // Skip invalid entries
      }
    });

    return result;
  }

  /// Get simulation statistics
  MonteCarloStats getStats() {
    if (simulations.isEmpty) {
      return MonteCarloStats(
        minPrice: currentPrice,
        maxPrice: currentPrice,
        avgPrice: currentPrice,
        medianPrice: currentPrice,
        stdDev: 0,
        percentile5: currentPrice,
        percentile95: currentPrice,
      );
    }

    // Get final prices from all simulations
    final finalPrices = simulations.values
        .map((sim) => sim.isNotEmpty ? sim.last : currentPrice)
        .toList();

    finalPrices.sort();

    final minPrice = finalPrices.first;
    final maxPrice = finalPrices.last;
    final avgPrice = finalPrices.reduce((a, b) => a + b) / finalPrices.length;
    final medianPrice = finalPrices[finalPrices.length ~/ 2];

    // Calculate standard deviation
    final variance = finalPrices
        .map((p) => (p - avgPrice) * (p - avgPrice))
        .reduce((a, b) => a + b) / finalPrices.length;
    final stdDev = sqrt(variance);

    // Percentiles
    final index5 = (finalPrices.length * 0.05).toInt();
    final index95 = (finalPrices.length * 0.95).toInt();
    final percentile5 = finalPrices[index5.clamp(0, finalPrices.length - 1)];
    final percentile95 = finalPrices[index95.clamp(0, finalPrices.length - 1)];

    return MonteCarloStats(
      minPrice: minPrice,
      maxPrice: maxPrice,
      avgPrice: avgPrice,
      medianPrice: medianPrice,
      stdDev: stdDev,
      percentile5: percentile5,
      percentile95: percentile95,
    );
  }

  /// Get probability of price being above current
  double getProbabilityAboveCurrent() {
    if (simulations.isEmpty) return 0;

    final finalPrices = simulations.values
        .map((sim) => sim.isNotEmpty ? sim.last : currentPrice)
        .toList();

    final above = finalPrices.where((p) => p > currentPrice).length;
    return (above / finalPrices.length) * 100;
  }

  /// Get probability of price being below current
  double getProbabilityBelowCurrent() {
    return 100 - getProbabilityAboveCurrent();
  }

  @override
  String toString() =>
      'MonteCarloResponse(ticker: $ticker, current: $currentPrice, sims: ${simulations.length})';
}

/// Monte Carlo statistics
class MonteCarloStats {
  final double minPrice;
  final double maxPrice;
  final double avgPrice;
  final double medianPrice;
  final double stdDev;
  final double percentile5;
  final double percentile95;

  MonteCarloStats({
    required this.minPrice,
    required this.maxPrice,
    required this.avgPrice,
    required this.medianPrice,
    required this.stdDev,
    required this.percentile5,
    required this.percentile95,
  });

  /// Get price range
  double get priceRange => maxPrice - minPrice;

  /// Get coefficient of variation
  double get coefficientOfVariation => (stdDev / avgPrice) * 100;

  /// Format statistics for display
  String formatPrice(double price) => price.toStringAsFixed(2);

  @override
  String toString() =>
      'MonteCarloStats(min: $minPrice, max: $maxPrice, avg: $avgPrice)';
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

/// Extensions for List<double> for calculating statistics
extension ListStats on List<double> {
  double get average =>
      isEmpty ? 0 : reduce((a, b) => a + b) / length;

  double get median {
    if (isEmpty) return 0;
    final sorted = [...this];
    sorted.sort();
    return sorted[length ~/ 2];
  }

  double get standardDeviation {
    if (isEmpty) return 0;
    final avg = average;
    final variance = map((v) => (v - avg) * (v - avg)).reduce((a, b) => a + b) / length;
    return sqrt(variance);
  }

  double get min => isEmpty ? 0 : reduce((a, b) => a < b ? a : b);
  double get max => isEmpty ? 0 : reduce((a, b) => a > b ? a : b);
}
