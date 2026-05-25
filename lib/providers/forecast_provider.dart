/// lib/providers/forecast_provider.dart
/// State management for forecast data and user interactions

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../models/forecast_model.dart';
import '../models/fundamental_model.dart';
import '../models/monte_carlo_model.dart';
import '../services/api_service.dart';
import 'package:dio/dio.dart';

class ForecastProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger _logger = Logger();

  // Data
  List<Asset> _assets = [];
  List<MLModel> _models = [];
  ForecastResponse? _forecastData;
  FundamentalData? _fundamentalData;
  MonteCarloResponse? _monteCarloData;

  // UI State
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _errorMessage;
  String? _successMessage;
  String _loadingMessage = 'Processing...';

  // User selections
  String _selectedAsset = 'LUCK';
  String _selectedModel = 'Random_Forest';
  DateTime _startDate = DateTime(2023, 1, 1);
  DateTime _endDate = DateTime.now();

  ForecastProvider(this.apiService);

  // ============ GETTERS ============
  List<Asset> get assets => _assets;
  List<MLModel> get models => _models;
  ForecastResponse? get forecastData => _forecastData;
  FundamentalData? get fundamentalData => _fundamentalData;
  MonteCarloResponse? get monteCarloData => _monteCarloData;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String get loadingMessage => _loadingMessage;
  String get selectedAsset => _selectedAsset;
  String get selectedModel => _selectedModel;
  DateTime get startDate => _startDate;
  DateTime get endDate => _endDate;

  bool get hasData => _forecastData != null;
  bool get isReady => _assets.isNotEmpty && _models.isNotEmpty;

  // ============ OPERATIONS ============

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();
    try {
      final isHealthy = await apiService.healthCheck();
      if (!isHealthy) {
        _errorMessage = 'Backend server is not responding.';
        _isInitializing = false;
        notifyListeners();
        return;
      }
      _assets = await apiService.getAssets();
      _models = await apiService.getModels();
    } catch (e) {
      _errorMessage = 'Failed to initialize: $e';
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> runForecast() async {
    if (!isReady) return;

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    _loadingMessage = 'Connecting to Quant Server...';
    notifyListeners();

    try {
      _updateLoading('Fetching Historical Price Data...');
      _forecastData = await apiService.getForecast(
        ticker: _selectedAsset,
        model: _selectedModel,
        startDate: _startDate.toString().split(' ')[0],
        endDate: _endDate.toString().split(' ')[0],
      );

      _updateLoading('Running Technical Indicators...');
      _fundamentalData = await apiService.getFundamentals(_selectedAsset);

      if (_forecastData != null) {
        _updateLoading('Generating Monte Carlo Simulations...');
        await _runMonteCarloSimulation();
      }

      _updateLoading('Finalizing Analysis Report...');
      await Future.delayed(const Duration(milliseconds: 500)); // Smooth transition

      _successMessage = 'Analysis completed successfully!';
    } catch (e) {
      _errorMessage = 'Analysis failed: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _updateLoading(String msg) {
    _loadingMessage = msg;
    notifyListeners();
  }

  Future<void> _runMonteCarloSimulation() async {
    try {
      _monteCarloData = await apiService.getMonteCarlo(
        ticker: _selectedAsset,
        days: 30,
        simulations: 100,
        lastPrice: _forecastData!.technicalData.closePrice,
        volatility: _forecastData!.technicalData.volatility,
      );
    } catch (e) {
      _logger.w('Monte Carlo failed: $e');
    }
  }

  void setSelectedAsset(String asset) {
    _selectedAsset = asset;
    _forecastData = null;
    notifyListeners();
  }

  void setSelectedModel(String model) {
    _selectedModel = model;
    notifyListeners();
  }

  void setDateRange(DateTime start, DateTime end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void clearError() { _errorMessage = null; notifyListeners(); }
  void clearSuccess() { _successMessage = null; notifyListeners(); }
  
  String get selectedAssetName => _assets.firstWhere((a) => a.symbol == _selectedAsset, orElse: () => Asset(symbol: _selectedAsset, name: _selectedAsset)).name;

  bool get hasMonteCarlo => _monteCarloData != null;
}
