/// lib/widgets/signal_box.dart
/// Widget for displaying trading signals with confidence

import 'package:flutter/material.dart';
import '../config/constants.dart';

class SignalBox extends StatelessWidget {
  final String signal;
  final double confidence;
  final VoidCallback? onShareTap;

  const SignalBox({
    Key? key,
    required this.signal,
    required this.confidence,
    this.onShareTap,
  }) : super(key: key);

  Color _getGradientStartColor() {
    if (signal == 'BUY') return AppColors.bullish;
    if (signal == 'SELL') return AppColors.bearish;
    return AppColors.accentBlue;
  }

  Color _getGradientEndColor() {
    if (signal == 'BUY') return AppColors.bullishLight;
    if (signal == 'SELL') return AppColors.bearishLight;
    return AppColors.accentBlue.withOpacity(0.7);
  }

  String _getSignalEmoji() {
    if (signal == 'BUY') return '🔼';
    if (signal == 'SELL') return '🔽';
    return '➡️';
  }

  String _getSignalDescription() {
    if (signal == 'BUY') return 'Strong buy signal detected';
    if (signal == 'SELL') return 'Strong sell signal detected';
    return 'Neutral market outlook';
  }

  Color _getConfidenceColor() {
    if (confidence > 80) return AppColors.success;
    if (confidence > 60) return Colors.orange;
    if (confidence > 40) return Colors.yellow;
    return AppColors.warning;
  }

  String _getConfidenceLabel() {
    if (confidence > 80) return 'High';
    if (confidence > 60) return 'Good';
    if (confidence > 40) return 'Fair';
    return 'Low';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getGradientStartColor(),
            _getGradientEndColor(),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: _getGradientStartColor().withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppPadding.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Signal Emoji
          Text(
            _getSignalEmoji(),
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: AppPadding.md),

          // Signal Text
          Text(
            signal,
            style: const TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: AppPadding.sm),

          // Signal Description
          Text(
            _getSignalDescription(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppPadding.lg),

          // Confidence Meter
          _ConfidenceMeter(
            confidence: confidence,
            label: _getConfidenceLabel(),
            color: _getConfidenceColor(),
          ),
          const SizedBox(height: AppPadding.lg),

          // Share Button (if callback provided)
          if (onShareTap != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onShareTap,
                icon: const Icon(Icons.share),
                label: const Text('Share Analysis'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppPadding.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Confidence meter widget
class _ConfidenceMeter extends StatelessWidget {
  final double confidence;
  final String label;
  final Color color;

  const _ConfidenceMeter({
    required this.confidence,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedConfidence = (confidence / 100).clamp(0.0, 1.0);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Confidence',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            Text(
              '$label (${confidence.toStringAsFixed(1)}%)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppPadding.sm),
        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: LinearProgressIndicator(
            value: normalizedConfidence,
            minHeight: 8,
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

/// Minimal signal badge widget
class SignalBadge extends StatelessWidget {
  final String signal;
  final double confidence;
  final bool compact;

  const SignalBadge({
    Key? key,
    required this.signal,
    required this.confidence,
    this.compact = false,
  }) : super(key: key);

  Color _getBackgroundColor() {
    if (signal == 'BUY') return AppColors.bullish.withOpacity(0.2);
    if (signal == 'SELL') return AppColors.bearish.withOpacity(0.2);
    return AppColors.accentBlue.withOpacity(0.2);
  }

  Color _getBorderColor() {
    if (signal == 'BUY') return AppColors.bullish;
    if (signal == 'SELL') return AppColors.bearish;
    return AppColors.accentBlue;
  }

  Color _getTextColor() {
    if (signal == 'BUY') return AppColors.bullishLight;
    if (signal == 'SELL') return AppColors.bearishLight;
    return AppColors.accentBlue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        border: Border.all(color: _getBorderColor(), width: 1.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppPadding.sm : AppPadding.md,
        vertical: compact ? AppPadding.xs : AppPadding.sm,
      ),
      child: compact
          ? Text(
        signal,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: _getTextColor(),
        ),
      )
          : Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            signal,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _getTextColor(),
            ),
          ),
          const SizedBox(width: AppPadding.xs),
          Text(
            '${confidence.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _getTextColor(),
            ),
          ),
        ],
      ),
    );
  }
}