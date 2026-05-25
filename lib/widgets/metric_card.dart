/// lib/widgets/metric_card.dart
/// Reusable metric card widget for displaying technical data

import 'package:flutter/material.dart';
import '../config/constants.dart';

class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final VoidCallback? onTap;
  final String? unit;
  final bool highlighted;

  const MetricCard({
    Key? key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.onTap,
    this.unit,
    this.highlighted = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: highlighted
              ? Colors.white.withOpacity(0.08)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: highlighted
                ? AppColors.accentBlue.withOpacity(0.5)
                : Colors.white.withOpacity(0.1),
            width: highlighted ? 2 : 1,
          ),
          boxShadow: highlighted
              ? AppShadows.glow(AppColors.accentBlue, 0.2)
              : [AppShadows.light],
        ),
        padding: const EdgeInsets.all(AppPadding.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // Keep column as small as possible
          children: [
            // Icon and Label
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: AppPadding.sm),
                    child: Icon(
                      icon,
                      size: 14, // Slightly smaller icon
                      color: AppColors.grey,
                    ),
                  ),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.labelMedium,
                    textAlign: TextAlign.center,
                    maxLines: 1, // Restrict to 1 line to prevent vertical overflow
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppPadding.sm),
            // Value
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown, // Scale down value if it's too long
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: AppTypography.metricValue.copyWith(
                        color: valueColor ?? AppColors.accentBlue,
                        fontSize: 22,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (unit != null) ...[
                      const SizedBox(width: AppPadding.xs),
                      Text(
                        unit!,
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Variant: Metric card with arrow indicator
class MetricCardWithChange extends StatelessWidget {
  final String label;
  final String value;
  final double? changePercent;
  final IconData? icon;
  final String? unit;

  const MetricCardWithChange({
    Key? key,
    required this.label,
    required this.value,
    this.changePercent,
    this.icon,
    this.unit,
  }) : super(key: key);

  Color _getChangeColor() {
    if (changePercent == null) return AppColors.grey;
    return changePercent! > 0 ? AppColors.bullish : AppColors.bearish;
  }

  String _getChangeArrow() {
    if (changePercent == null) return '';
    return changePercent! > 0 ? '↑' : '↓';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
        boxShadow: [AppShadows.light],
      ),
      padding: const EdgeInsets.all(AppPadding.sm), // Reduced padding
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppPadding.xs),
                  child: Icon(
                    icon,
                    size: 14,
                    color: AppColors.grey,
                  ),
                ),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(fontSize: 11),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppPadding.xs),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTypography.metricValue.copyWith(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (changePercent != null) ...[
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${_getChangeArrow()} ${changePercent!.abs().toStringAsFixed(2)}%',
                style: TextStyle(
                  color: _getChangeColor(),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}