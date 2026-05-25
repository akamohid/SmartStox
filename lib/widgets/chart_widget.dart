/// lib/widgets/chart_widget.dart
/// Widget for displaying candlestick and line charts

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/constants.dart';
import '../models/forecast_model.dart';

class CandlestickChart extends StatelessWidget {
  final List<ChartPoint> chartData;
  final String ticker;
  final VoidCallback? onTap;

  const CandlestickChart({
    Key? key,
    required this.chartData,
    required this.ticker,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (chartData.isEmpty) {
      return _buildEmptyChart();
    }

    // Create candlestick points
    final candlePoints = _createCandlePoints();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      padding: const EdgeInsets.all(AppPadding.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            '$ticker - Candlestick Chart',
            style: AppTypography.titleSmall,
          ),
          const SizedBox(height: AppPadding.md),

          // Chart
          SizedBox(
            height: 300,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _getHorizontalInterval(),
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.white.withOpacity(0.1),
                      strokeWidth: 0.5,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: (chartData.length / 5).ceil().toDouble(),
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= chartData.length) {
                          return const SizedBox();
                        }
                        final date = chartData[index].date;
                        final formattedDate =
                        date.length > 10 ? date.substring(5, 10) : date;
                        return Text(
                          formattedDate,
                          style: AppTypography.labelSmall,
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(0),
                          style: AppTypography.labelSmall,
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: candlePoints,
                    isCurved: true,
                    color: AppColors.accentBlue,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: chartData.length <= 30,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3,
                          color: chartData[index.toInt()].isBullish
                              ? AppColors.bullish
                              : AppColors.bearish,
                          strokeColor: AppColors.accentBlue,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.accentBlue.withOpacity(0.2),
                    ),
                  ),
                ],
                minX: 0,
                maxX: (chartData.length - 1).toDouble(),
                minY:
                chartData.map((p) => p.low).reduce((a, b) => a < b ? a : b) *
                    0.95,
                maxY:
                chartData.map((p) => p.high).reduce((a, b) => a > b ? a : b) *
                    1.05,
              ),
              // Removed swapAnimationDuration as it is not supported in this version
            ),
          ),
          const SizedBox(height: AppPadding.md),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _legendItem('Open', chartData.first.open),
              _legendItem('High', chartData.map((p) => p.high).reduce((a, b) => a > b ? a : b)),
              _legendItem('Low', chartData.map((p) => p.low).reduce((a, b) => a < b ? a : b)),
              _legendItem('Close', chartData.last.close),
            ],
          ),
        ],
      ),
    );
  }

  List<FlSpot> _createCandlePoints() {
    return List.generate(
      chartData.length,
          (index) => FlSpot(index.toDouble(), chartData[index].close),
    );
  }

  double _getHorizontalInterval() {
    final range = chartData.map((p) => p.high).reduce((a, b) => a > b ? a : b) -
        chartData.map((p) => p.low).reduce((a, b) => a < b ? a : b);
    return (range / 5).ceil().toDouble();
  }

  Widget _legendItem(String label, double value) {
    return Column(
      children: [
        Text(label, style: AppTypography.labelSmall),
        const SizedBox(height: 4),
        Text(
          value.toStringAsFixed(2),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.accentBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyChart() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Center(
        child: Text(
          'No chart data available',
          style: AppTypography.bodySmall,
        ),
      ),
    );
  }
}

/// RSI Indicator Chart
class RSIChart extends StatelessWidget {
  final double rsiValue;
  final Color? customColor;

  const RSIChart({
    Key? key,
    required this.rsiValue,
    this.customColor,
  }) : super(key: key);

  Color _getRSIColor() {
    if (rsiValue > 70) return AppColors.bearish;
    if (rsiValue < 30) return AppColors.bullish;
    return customColor ?? AppColors.accentBlue;
  }

  String _getRSIStatus() {
    if (rsiValue > 70) return 'OVERBOUGHT';
    if (rsiValue < 30) return 'OVERSOLD';
    return 'NEUTRAL';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      padding: const EdgeInsets.all(AppPadding.md),
      child: Column(
        children: [
          Text('RSI (14) Indicator', style: AppTypography.titleSmall),
          const SizedBox(height: AppPadding.md),
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.bearish.withOpacity(0.2),
                        AppColors.bullish.withOpacity(0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                // Reference lines
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _refLine('70 - Overbought', AppColors.bearish),
                    _refLine('50 - Neutral', AppColors.grey),
                    _refLine('30 - Oversold', AppColors.bullish),
                  ],
                ),
                // Value indicator
                Positioned(
                  top: (100 - rsiValue) * 1.5,
                  child: Column(
                    children: [
                      Container(
                        width: 4,
                        height: 150,
                        decoration: BoxDecoration(
                          color: _getRSIColor(),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppPadding.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current RSI', style: AppTypography.labelSmall),
                  Text(
                    rsiValue.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _getRSIColor(),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppPadding.md,
                  vertical: AppPadding.sm,
                ),
                decoration: BoxDecoration(
                  color: _getRSIColor().withOpacity(0.2),
                  border: Border.all(color: _getRSIColor()),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  _getRSIStatus(),
                  style: TextStyle(
                    color: _getRSIColor(),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _refLine(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 2,
          height: 1,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Volatility Gauge
class VolatilityGauge extends StatelessWidget {
  final double volatility;

  const VolatilityGauge({
    Key? key,
    required this.volatility,
  }) : super(key: key);

  String _getVolatilityLabel() {
    if (volatility < 0.01) return 'Very Low';
    if (volatility < 0.02) return 'Low';
    if (volatility < 0.03) return 'Medium';
    if (volatility < 0.05) return 'High';
    return 'Very High';
  }

  Color _getVolatilityColor() {
    if (volatility < 0.02) return AppColors.bullish;
    if (volatility < 0.03) return Colors.orange;
    if (volatility < 0.05) return Colors.red;
    return AppColors.bearish;
  }

  @override
  Widget build(BuildContext context) {
    final normalizedVol = (volatility * 100).clamp(0.0, 100.0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      padding: const EdgeInsets.all(AppPadding.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Market Volatility', style: AppTypography.titleSmall),
          const SizedBox(height: AppPadding.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Level', style: AppTypography.labelSmall),
                  const SizedBox(height: 4),
                  Text(
                    _getVolatilityLabel(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _getVolatilityColor(),
                    ),
                  ),
                ],
              ),
              Text(
                volatility.toStringAsFixed(4),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accentBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppPadding.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: (normalizedVol / 100).clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(_getVolatilityColor()),
            ),
          ),
        ],
      ),
    );
  }
}