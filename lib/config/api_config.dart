/// lib/config/api_config.dart
/// Configuration for API endpoints and backend connection settings

class ApiConfig {
  /// Base URL for API requests
  /// For Android Emulator: http://10.0.2.2:5000/api/
  /// For Physical Device: http://YOUR_PC_IP:5000/api/
  static const String baseUrl = 'http://10.7.96.73:5000/api/';

  /// API Endpoints
  static const String healthCheck = 'health';
  static const String getAssets = 'assets';
  static const String forecast = 'forecast';
  static String fundamentals(String ticker) => 'fundamentals/$ticker';
  static const String monteCarlos = 'monte-carlo';
  static const String models = 'models';

  /// Timeout settings (in seconds)
  static const int timeoutSeconds = 30;

  /// Network configuration
  static const int maxRetries = 3;
  static const int retryDelayMs = 1000;

  /// API Version
  static const String apiVersion = 'v1';

  /// User Agent
  static const String userAgent = 'PSXQuantAnalyst/1.0.0';

  /// Change this method to switch between emulator and physical device
  static String getBaseUrl({bool isPhysicalDevice = false, String? deviceIp}) {
    if (isPhysicalDevice && deviceIp != null) {
      return 'http://$deviceIp:5000/api/';
    }
    // Default: Android Emulator
    return 'http://10.0.2.2:5000/api/';
  }
}
