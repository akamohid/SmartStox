/// lib/services/api_service.dart
/// Handles all API communication with Flask backend

import 'dart:math';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../config/api_config.dart';
import '../models/forecast_model.dart';
import '../models/fundamental_model.dart';
import '../models/monte_carlo_model.dart';

class ApiService {
  late Dio _dio;
  final Logger logger = Logger();

  ApiService() {
    _initializeDio();
  }

  /// Initialize Dio HTTP client with configuration
  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: ApiConfig.timeoutSeconds),
        receiveTimeout: const Duration(seconds: ApiConfig.timeoutSeconds),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent': ApiConfig.userAgent,
        },
      ),
    );

    // Add request interceptor for logging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) {
          logger.d(object);
        },
      ),
    );

    // Add error interceptor for handling errors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException error, handler) {
          logger.e('API Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  /// Check API health status
  Future<bool> healthCheck() async {
    try {
      logger.i('Performing health check...');
      final response = await _dio.get(ApiConfig.healthCheck);
      return response.statusCode == 200;
    } on DioException catch (e) {
      logger.e('Health check failed: ${e.message}');
      return false;
    } catch (e) {
      logger.e('Unexpected error during health check: $e');
      return false;
    }
  }

  /// Get list of available assets
  Future<List<Asset>> getAssets() async {
    try {
      logger.i('Fetching available assets...');
      final response = await _dio.get(ApiConfig.getAssets);

      if (response.statusCode == 200 && response.data is List) {
        final assets = (response.data as List)
            .map((item) {
          try {
            return Asset.fromJson(item as Map<String, dynamic>);
          } catch (e) {
            logger.w('Failed to parse asset: $e');
            return null;
          }
        })
            .whereType<Asset>()
            .toList();

        logger.i('Successfully fetched ${assets.length} assets');
        return assets;
      }

      logger.w('Invalid response format for assets');
      return [];
    } on DioException catch (e) {
      logger.e('Error fetching assets: ${e.message}');
      rethrow;
    } catch (e) {
      logger.e('Unexpected error fetching assets: $e');
      rethrow;
    }
  }

  /// Get list of available ML models
  Future<List<MLModel>> getModels() async {
    try {
      logger.i('Fetching available models...');
      final response = await _dio.get(ApiConfig.models);

      if (response.statusCode == 200 && response.data is List) {
        final models = (response.data as List)
            .map((item) {
          try {
            return MLModel.fromJson(item as Map<String, dynamic>);
          } catch (e) {
            logger.w('Failed to parse model: $e');
            return null;
          }
        })
            .whereType<MLModel>()
            .toList();

        logger.i('Successfully fetched ${models.length} models');
        return models;
      }

      logger.w('Invalid response format for models');
      return [];
    } on DioException catch (e) {
      logger.e('Error fetching models: ${e.message}');
      rethrow;
    } catch (e) {
      logger.e('Unexpected error fetching models: $e');
      rethrow;
    }
  }

  /// Get forecast for a specific ticker
  Future<ForecastResponse> getForecast({
    required String ticker,
    required String model,
    required String startDate,
    required String endDate,
  }) async {
    try {
      logger.i('Fetching forecast for $ticker with model $model');

      final requestData = {
        'ticker': ticker,
        'model': model,
        'start_date': startDate,
        'end_date': endDate,
      };

      final response = await _dio.post(
        ApiConfig.forecast,
        data: requestData,
      );

      if (response.statusCode == 200) {
        return ForecastResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
      }

      throw Exception('Failed to fetch forecast: ${response.statusCode}');
    } on DioException catch (e) {
      logger.e('Dio error fetching forecast: ${e.message}');
      rethrow;
    } catch (e) {
      logger.e('Unexpected error fetching forecast: $e');
      rethrow;
    }
  }

  /// Get company fundamental data
  Future<FundamentalData> getFundamentals(String ticker) async {
    try {
      final response = await _dio.get(ApiConfig.fundamentals(ticker));

      if (response.statusCode == 200) {
        return FundamentalData.fromJson(
          response.data as Map<String, dynamic>,
        );
      }

      throw Exception('Failed to fetch fundamentals: ${response.statusCode}');
    } on DioException catch (e) {
      logger.e('Dio error fetching fundamentals: ${e.message}');
      rethrow;
    } catch (e) {
      logger.e('Unexpected error fetching fundamentals: $e');
      rethrow;
    }
  }

  /// Run Monte Carlo simulation
  Future<MonteCarloResponse> getMonteCarlo({
    required String ticker,
    required int days,
    required int simulations,
    required double lastPrice,
    required double volatility,
  }) async {
    try {
      final requestData = {
        'ticker': ticker,
        'days': days,
        'simulations': simulations,
        'last_price': lastPrice,
        'volatility': volatility,
      };

      final response = await _dio.post(
        ApiConfig.monteCarlos,
        data: requestData,
      );

      if (response.statusCode == 200) {
        return MonteCarloResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
      }

      throw Exception('Failed to run Monte Carlo: ${response.statusCode}');
    } on DioException catch (e) {
      logger.e('Dio error running Monte Carlo: ${e.message}');
      rethrow;
    } catch (e) {
      logger.e('Unexpected error running Monte Carlo: $e');
      rethrow;
    }
  }

  /// Perform retry with exponential backoff
  Future<T> retryRequest<T>(
      Future<T> Function() request, {
        int maxRetries = ApiConfig.maxRetries,
        int delayMs = ApiConfig.retryDelayMs,
      }) async {
    int attempts = 0;

    while (attempts < maxRetries) {
      try {
        return await request();
      } on DioException catch (e) {
        attempts++;
        if (attempts >= maxRetries) rethrow;

        // Fixed backoff logic: delayMs * 2^(attempts-1)
        final delay = Duration(milliseconds: (delayMs * pow(2, attempts - 1)).toInt());
        logger.w('Retry $attempts/$maxRetries in ${delay.inSeconds}s...');
        await Future.delayed(delay);
      }
    }
    throw Exception('Max retries exceeded');
  }

  void close() {
    _dio.close();
  }
}
