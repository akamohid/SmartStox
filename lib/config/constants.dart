/// lib/config/constants.dart
/// Application-wide constants including colors, typography, and spacing

import 'package:flutter/material.dart';

/// App Color Palette
class AppColors {
  // Gradient backgrounds
  static const Color darkBg = Color(0xFF0f2027);
  static const Color mediumBg = Color(0xFF203a43);
  static const Color lightBg = Color(0xFF2c5364);

  // Accent colors
  static const Color accentBlue = Color(0xFF00d2ff);
  static const Color accentCyan = Color(0xFF00b4ff);

  // Signal colors
  static const Color bullish = Color(0xFF11998e);
  static const Color bullishLight = Color(0xFF38ef7d);
  static const Color bearish = Color(0xFFcb2d3e);
  static const Color bearishLight = Color(0xFFef473a);

  // Text colors
  static const Color white = Colors.white;
  static const Color grey = Color(0xFFb0bec5);
  static const Color lightGrey = Color(0xFFeceff1);
  static const Color darkGrey = Color(0xFF455a64);

  // Status colors
  static const Color success = Color(0xFF4caf50);
  static const Color warning = Color(0xFFff9800);
  static const Color error = Color(0xFFf44336);
  static const Color info = Color(0xFF2196f3);

  // Transparent variants
  static Color whiteWithOpacity(double opacity) => white.withOpacity(opacity);
  static Color darkBgWithOpacity(double opacity) => darkBg.withOpacity(opacity);
  static Color accentBlueWithOpacity(double opacity) => accentBlue.withOpacity(opacity);
}

/// App Typography Styles
class AppTypography {
  // Headline styles
  static const TextStyle headlineXL = TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
    letterSpacing: -1.5,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
    letterSpacing: -0.5,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
    letterSpacing: 0,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
    letterSpacing: 0.15,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
    letterSpacing: 0.15,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
    letterSpacing: 0.1,
  );

  // Body styles
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.white,
    letterSpacing: 0.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.white,
    letterSpacing: 0.25,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.grey,
    letterSpacing: 0.4,
  );

  // Label styles
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.grey,
    letterSpacing: 0.5,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.grey,
    letterSpacing: 0.5,
  );

  // Special styles
  static const TextStyle metricValue = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.accentBlue,
  );

  static const TextStyle metricLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.grey,
  );

  static const TextStyle signalText = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );

  static const TextStyle signalSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.white70,
  );
}

/// App Padding and Spacing
class AppPadding {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// App Border Radius
class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double round = 100;
}

/// App Shadows
class AppShadows {
  static const BoxShadow light = BoxShadow(
    color: Colors.black12,
    blurRadius: 4,
    offset: Offset(0, 2),
  );

  static const BoxShadow medium = BoxShadow(
    color: Colors.black26,
    blurRadius: 8,
    offset: Offset(0, 4),
  );

  static const BoxShadow heavy = BoxShadow(
    color: Colors.black38,
    blurRadius: 16,
    offset: Offset(0, 8),
  );

  static List<BoxShadow> glow(Color color, [double opacity = 0.3]) {
    return [
      BoxShadow(
        color: color.withOpacity(opacity),
        blurRadius: 20,
        spreadRadius: 2,
      ),
    ];
  }
}

/// Gradient definitions
class AppGradients {
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.darkBg,
      AppColors.mediumBg,
      AppColors.lightBg,
    ],
  );

  static const LinearGradient bullishGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.bullish,
      AppColors.bullishLight,
    ],
  );

  static const LinearGradient bearishGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.bearish,
      AppColors.bearishLight,
    ],
  );

  static LinearGradient customGradient(
      List<Color> colors, {
        Alignment begin = Alignment.topLeft,
        Alignment end = Alignment.bottomRight,
      }) {
    return LinearGradient(
      begin: begin,
      end: end,
      colors: colors,
    );
  }
}

/// Animation durations
class AppDurations {
  static const Duration instant = Duration(milliseconds: 0);
  static const Duration xs = Duration(milliseconds: 100);
  static const Duration sm = Duration(milliseconds: 200);
  static const Duration md = Duration(milliseconds: 300);
  static const Duration lg = Duration(milliseconds: 500);
  static const Duration xl = Duration(milliseconds: 800);
}

/// Common strings
class AppStrings {
  // App titles
  static const String appName = 'PSX QuantAnalyst Pro';
  static const String appSubtitle = 'AI-Powered Stock Analysis';

  // Buttons
  static const String runAnalysis = 'Run Full Analysis';
  static const String close = 'Close';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String retry = 'Retry';

  // Tabs
  static const String technicalForecast = 'Technical Forecast';
  static const String fundamentals = 'Fundamentals';
  static const String monteCarlo = 'Monte Carlo';
  static const String news = 'News';

  // Status messages
  static const String loading = 'Loading...';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String noData = 'No data available';
  static const String offline = 'Offline mode';

  // Labels
  static const String selectAsset = 'Select Asset';
  static const String selectModel = 'Classifier Model';
  static const String startDate = 'Start Date';
  static const String endDate = 'End Date';
  static const String closePrice = 'Close (PKR)';
  static const String rsi = 'RSI (14)';
  static const String momentum = 'Momentum';
  static const String volatility = 'Volatility';
  static const String sector = 'Sector';
  static const String industry = 'Industry';
  static const String marketCap = 'Market Cap';
  static const String peRatio = 'P/E Ratio';
  static const String high52 = '52W High';

  // Prediction signals
  static const String buy = 'BUY';
  static const String sell = 'SELL';
  static const String neutral = 'NEUTRAL';
  static const String confidence = 'Confidence';

  // Error messages
  static const String connectionError = 'Connection Error: Unable to reach server';
  static const String timeoutError = 'Request timed out. Please try again.';
  static const String dataError = 'Failed to process data';
  static const String unknownError = 'An unknown error occurred';
}

/// API response status codes
class ApiStatusCodes {
  static const int success = 200;
  static const int created = 201;
  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int serverError = 500;
  static const int serviceUnavailable = 503;
}