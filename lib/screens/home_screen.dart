/// lib/screens/home_screen.dart
/// Main application screen with modern sliver-based interface

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../providers/forecast_provider.dart';
import '../widgets/metric_card.dart';
import '../widgets/signal_box.dart';
import '../widgets/chart_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;
  bool _isControlsExpanded = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _pageController = PageController();

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      if (_pageController.hasClients && _pageController.page?.round() != _tabController.index) {
        _pageController.animateToPage(
          _tabController.index,
          duration: AppDurations.md,
          curve: Curves.easeInOut,
        );
      }
    });

    // Initialize provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ForecastProvider>().initialize();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ForecastProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.darkBg,
          body: Container(
            decoration: const BoxDecoration(gradient: AppGradients.backgroundGradient),
            child: SafeArea(
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    _buildSliverAppBar(provider, innerBoxIsScrolled),
                    SliverToBoxAdapter(
                      child: _buildCollapsibleControls(provider),
                    ),
                    if (provider.hasData)
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SliverTabBarDelegate(
                          TabBar(
                            controller: _tabController,
                            labelColor: AppColors.accentBlue,
                            unselectedLabelColor: AppColors.grey,
                            indicatorColor: AppColors.accentBlue,
                            indicatorWeight: 3,
                            indicatorSize: TabBarIndicatorSize.label,
                            tabs: const [
                              Tab(text: 'Forecast'),
                              Tab(text: 'Funds'),
                              Tab(text: 'Simulation'),
                              Tab(text: 'News'),
                            ],
                          ),
                        ),
                      ),
                  ];
                },
                body: _buildMainContent(provider),
              ),
            ),
          ),
          drawer: _buildDrawer(),
          floatingActionButton: provider.hasData && !_isControlsExpanded
              ? FloatingActionButton(
            onPressed: () => setState(() => _isControlsExpanded = true),
            backgroundColor: AppColors.accentBlue,
            child: const Icon(Icons.tune, color: AppColors.darkBg),
          )
              : null,
        );
      },
    );
  }

  Widget _buildSliverAppBar(ForecastProvider provider, bool innerBoxIsScrolled) {
    return SliverAppBar(
      expandedHeight: 80.0,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.darkBg.withValues(alpha: 0.9),
      elevation: 0,
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            provider.selectedAssetName,
            style: AppTypography.titleMedium.copyWith(fontSize: 18),
          ),
          if (provider.hasData && innerBoxIsScrolled)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: SignalBadge(
                signal: provider.forecastData!.prediction.signal,
                confidence: provider.forecastData!.prediction.confidence,
                compact: true,
              ),
            ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(_isControlsExpanded ? Icons.expand_less : Icons.settings_input_component),
          onPressed: () => setState(() => _isControlsExpanded = !_isControlsExpanded),
        ),
      ],
    );
  }

  Widget _buildCollapsibleControls(ForecastProvider provider) {
    return AnimatedCrossFade(
      firstChild: _buildControlPanel(provider),
      secondChild: const SizedBox.shrink(),
      crossFadeState: _isControlsExpanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      duration: AppDurations.md,
    );
  }

  Widget _buildControlPanel(ForecastProvider provider) {
    return Container(
      margin: const EdgeInsets.all(AppPadding.md),
      padding: const EdgeInsets.all(AppPadding.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: const [AppShadows.medium],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _buildDropdownField('Asset', _buildAssetDropdown(provider))),
              const SizedBox(width: AppPadding.md),
              Expanded(child: _buildDropdownField('Model', _buildModelDropdown(provider))),
            ],
          ),
          const SizedBox(height: AppPadding.md),
          _buildDateRangeSection(provider),
          const SizedBox(height: AppPadding.lg),
          _buildRunButton(provider),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTypography.labelSmall.copyWith(color: AppColors.accentBlue, letterSpacing: 1.2)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _buildRunButton(ForecastProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: provider.isLoading ? null : () {
          provider.runForecast();
          setState(() => _isControlsExpanded = false);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentBlue,
          foregroundColor: AppColors.darkBg,
          elevation: 4,
          shadowColor: AppColors.accentBlue.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        ),
        child: provider.isLoading
            ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.darkBg),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt),
            SizedBox(width: 8),
            Text('ANALYZE PERFORMANCE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(ForecastProvider provider) {
    if (provider.isInitializing) return _buildLoadingState();

    return Column(
      children: [
        // Top-level progress bar when partial data is being refreshed
        if (provider.isLoading && provider.hasData)
          const LinearProgressIndicator(
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.accentBlue),
            minHeight: 2,
          ),
          
        if (provider.errorMessage != null)
          _buildBanner(provider.errorMessage!, AppColors.error, () => provider.clearError()),

        if (provider.successMessage != null)
          _buildBanner(provider.successMessage!, AppColors.success, () => provider.clearSuccess()),

        Expanded(
          child: provider.isLoading && !provider.hasData
              ? _buildProcessingState(provider)
              : provider.hasData
              ? PageView(
            controller: _pageController,
            onPageChanged: (index) {
              if (_tabController.index != index) {
                _tabController.animateTo(index);
              }
            },
            children: [
              _buildForecastTab(provider),
              _buildFundamentalsTab(provider),
              _buildMonteCarloTab(provider),
              _buildNewsTab(provider),
            ],
          )
              : _buildEmptyState(provider),
        ),
      ],
    );
  }

  Widget _buildAssetDropdown(ForecastProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppPadding.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: provider.selectedAsset,
          isExpanded: true,
          dropdownColor: AppColors.mediumBg,
          items: provider.assets.map((a) => DropdownMenuItem(
              value: a.symbol,
              child: Text(a.symbol, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold))
          )).toList(),
          onChanged: (v) => v != null ? provider.setSelectedAsset(v) : null,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.accentBlue),
        ),
      ),
    );
  }

  Widget _buildModelDropdown(ForecastProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppPadding.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: provider.selectedModel,
          isExpanded: true,
          dropdownColor: AppColors.mediumBg,
          items: provider.models.map((m) => DropdownMenuItem(
              value: m.id,
              child: Text(m.name, overflow: TextOverflow.ellipsis, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold))
          )).toList(),
          onChanged: (v) => v != null ? provider.setSelectedModel(v) : null,
          icon: const Icon(Icons.psychology, size: 18, color: AppColors.accentBlue),
        ),
      ),
    );
  }

  Widget _buildDateRangeSection(ForecastProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildDateField(
            label: 'FROM',
            date: provider.startDate,
            onTap: () => _selectStartDate(context, provider),
          ),
        ),
        const SizedBox(width: AppPadding.md),
        Expanded(
          child: _buildDateField(
            label: 'TO',
            date: provider.endDate,
            onTap: () => _selectEndDate(context, provider),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({required String label, required DateTime date, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppPadding.sm),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelSmall.copyWith(fontSize: 9, color: AppColors.grey)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_month, size: 14, color: AppColors.accentBlue),
                const SizedBox(width: 6),
                Text(
                    "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
                    style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold)
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForecastTab(ForecastProvider provider) {
    final forecast = provider.forecastData!;
    final tech = forecast.technicalData;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppPadding.md),
      child: Column(
        children: [
          SignalBox(
            signal: forecast.prediction.signal,
            confidence: forecast.prediction.confidence,
            onShareTap: () {},
          ),
          const SizedBox(height: AppPadding.lg),

          _buildSectionHeader('Market Vitals', Icons.insights),
          const SizedBox(height: AppPadding.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppPadding.md,
            crossAxisSpacing: AppPadding.md,
            childAspectRatio: 1.6,
            children: [
              MetricCard(label: 'Last Close', value: tech.closePrice.toStringAsFixed(2), unit: 'PKR', highlighted: true),
              MetricCardWithChange(label: 'Daily Change', value: tech.priceChange.toStringAsFixed(2), changePercent: tech.priceChange),
              MetricCard(label: 'RSI (14)', value: tech.rsi.toStringAsFixed(1), valueColor: tech.rsi > 70 ? AppColors.bearish : tech.rsi < 30 ? AppColors.bullish : AppColors.accentBlue),
              MetricCard(label: 'Volatility', value: tech.volatility.toStringAsFixed(4)),
            ],
          ),
          const SizedBox(height: AppPadding.lg),

          _buildSectionHeader('Price Action', Icons.show_chart),
          const SizedBox(height: AppPadding.md),
          CandlestickChart(chartData: forecast.chartData, ticker: forecast.ticker),
          const SizedBox(height: AppPadding.lg),

          _buildSectionHeader('Momentum Gauge', Icons.speed),
          const SizedBox(height: AppPadding.md),
          RSIChart(rsiValue: tech.rsi),
        ],
      ),
    );
  }

  Widget _buildFundamentalsTab(ForecastProvider provider) {
    final fund = provider.fundamentalData;
    
    if (fund == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Fetching company data...', style: AppTypography.bodySmall),
          ],
        ),
      );
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppPadding.md),
      child: Column(
        children: [
          _buildGlassCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppPadding.md),
                  decoration: BoxDecoration(color: AppColors.accentBlue.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: Text(fund.sectorEmoji, style: const TextStyle(fontSize: 32)),
                ),
                const SizedBox(width: AppPadding.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fund.name, style: AppTypography.titleMedium),
                      Text(fund.sector, style: AppTypography.labelSmall.copyWith(color: AppColors.accentBlue)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppPadding.lg),
          _buildSectionHeader('Company Profile', Icons.business_center),
          const SizedBox(height: AppPadding.md),
          _buildGlassCard(
            child: Column(
              children: [
                _buildInfoRow('Market Capitalization', fund.marketCap),
                _buildInfoRow('P/E Ratio', fund.peRatio),
                _buildInfoRow('52-Week High', fund.high52),
                _buildInfoRow('Industry', fund.industry),
              ],
            ),
          ),
          const SizedBox(height: AppPadding.lg),
          _buildSectionHeader('Business Summary', Icons.description),
          const SizedBox(height: AppPadding.md),
          _buildGlassCard(child: Text(fund.summary, style: AppTypography.bodySmall.copyWith(height: 1.6))),
        ],
      ),
    );
  }

  Widget _buildMonteCarloTab(ForecastProvider provider) {
    if (provider.isLoading && !provider.hasMonteCarlo) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Simulating price paths...', style: AppTypography.bodySmall),
          ],
        ),
      );
    }
    
    if (!provider.hasMonteCarlo) {
      return const Center(child: Text('Monte Carlo simulation not available', style: AppTypography.bodySmall));
    }
    
    final mc = provider.monteCarloData!;
    final stats = mc.getStats();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppPadding.md),
      child: Column(
        children: [
          _buildSectionHeader('Simulation Results', Icons.analytics),
          const SizedBox(height: AppPadding.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppPadding.md,
            crossAxisSpacing: AppPadding.md,
            childAspectRatio: 1.6,
            children: [
              MetricCard(label: 'Simulated Average', value: stats.avgPrice.toStringAsFixed(2)),
              MetricCard(label: 'Median Projection', value: stats.medianPrice.toStringAsFixed(2)),
              MetricCard(label: 'Potential Bottom', value: stats.minPrice.toStringAsFixed(2)),
              MetricCard(label: 'Potential Peak', value: stats.maxPrice.toStringAsFixed(2)),
            ],
          ),
          const SizedBox(height: AppPadding.lg),
          _buildSectionHeader('Price Movement Probabilities', Icons.balance),
          const SizedBox(height: AppPadding.md),
          Row(
            children: [
              Expanded(child: _buildProbabilityBox('BULLISH', mc.getProbabilityAboveCurrent(), AppColors.bullish)),
              const SizedBox(width: AppPadding.md),
              Expanded(child: _buildProbabilityBox('BEARISH', mc.getProbabilityBelowCurrent(), AppColors.bearish)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProbabilityBox(String label, double val, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppPadding.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(label, style: AppTypography.labelSmall.copyWith(color: color, fontSize: 10)),
          const SizedBox(height: 4),
          Text('${val.toStringAsFixed(1)}%', style: AppTypography.titleLarge.copyWith(color: color, fontSize: 24)),
        ],
      ),
    );
  }

  Widget _buildNewsTab(ForecastProvider provider) {
    if (provider.isLoading && provider.fundamentalData == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final news = provider.fundamentalData?.news ?? [];
    
    if (news.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.newspaper, size: 48, color: AppColors.grey.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              provider.isLoading ? 'Fetching latest news...' : 'No news found for this asset',
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppPadding.md),
      itemCount: news.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: AppPadding.md),
        child: _buildGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(news[i].sourceEmoji),
                  const SizedBox(width: 8),
                  Text(news[i].source, style: AppTypography.labelSmall.copyWith(color: AppColors.accentBlue)),
                  const Spacer(),
                  Text(news[i].date, style: AppTypography.labelSmall),
                ],
              ),
              const SizedBox(height: 10),
              Text(news[i].title, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accentBlue, size: 16),
        const SizedBox(width: 8),
        Text(title.toUpperCase(), style: AppTypography.labelLarge.copyWith(letterSpacing: 1.5, color: AppColors.grey, fontSize: 11)),
        const Expanded(child: Divider(indent: 16, color: Colors.white10)),
      ],
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppPadding.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: child,
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.labelMedium.copyWith(color: AppColors.grey)),
          Text(value, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildLoadingState() => const Center(child: CircularProgressIndicator(color: AppColors.accentBlue));

  Widget _buildProcessingState(ForecastProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            height: 80,
            width: 80,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accentBlue),
            ),
          ),
          const SizedBox(height: AppPadding.xl),
          Text(
            'Analyzing Market Performance...',
            style: AppTypography.titleMedium.copyWith(color: AppColors.accentBlue),
          ),
          const SizedBox(height: AppPadding.md),
          Text(
            provider.loadingMessage,
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppPadding.sm),
          const Text(
            'Running ML models and simulations',
            style: TextStyle(color: Colors.white24, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ForecastProvider p) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.analytics_outlined, size: 80, color: AppColors.accentBlue.withValues(alpha: 0.1)),
        const SizedBox(height: AppPadding.lg),
        const Text('No Active Analysis', style: AppTypography.titleMedium),
        const SizedBox(height: 8),
        const Text('Configure parameters and start analysis', style: AppTypography.bodySmall),
      ],
    ),
  );

  Widget _buildBanner(String msg, Color color, VoidCallback close) => Container(
    padding: const EdgeInsets.all(AppPadding.md),
    margin: const EdgeInsets.all(AppPadding.md),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Row(children: [Icon(Icons.info_outline, color: color, size: 20), const SizedBox(width: 12), Expanded(child: Text(msg, style: TextStyle(color: color, fontSize: 13))), IconButton(icon: Icon(Icons.close, size: 18, color: color), onPressed: close)]),
  );

  Drawer _buildDrawer() => Drawer(
    backgroundColor: AppColors.darkBg,
    child: ListView(
      children: [
        const DrawerHeader(
          decoration: BoxDecoration(gradient: AppGradients.backgroundGradient),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_graph, color: AppColors.accentBlue, size: 36),
              SizedBox(height: 8),
              Text('QuantAnalyst Pro', style: AppTypography.titleMedium),
              Text('Next-Gen Trading Intelligence', style: AppTypography.labelSmall),
            ],
          ),
        ),
        ListTile(leading: const Icon(Icons.dashboard_outlined, color: AppColors.accentBlue), title: const Text('Market Dashboard'), onTap: () => Navigator.pop(context)),
        const Divider(color: Colors.white10),
        ListTile(leading: const Icon(Icons.settings_outlined, color: AppColors.grey), title: const Text('Preferences'), onTap: () => Navigator.pop(context)),
      ],
    ),
  );

  Future<void> _selectStartDate(BuildContext c, ForecastProvider p) async {
    final d = await showDatePicker(context: c, initialDate: p.startDate, firstDate: DateTime(2022), lastDate: p.endDate);
    if (d != null) p.setDateRange(d, p.endDate);
  }

  Future<void> _selectEndDate(BuildContext c, ForecastProvider p) async {
    final d = await showDatePicker(context: c, initialDate: p.endDate, firstDate: p.startDate, lastDate: DateTime.now());
    if (d != null) p.setDateRange(p.startDate, d);
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverTabBarDelegate(this._tabBar);
  final TabBar _tabBar;
  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.darkBg.withValues(alpha: 0.95),
      child: _tabBar,
    );
  }
  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => _tabBar != oldDelegate._tabBar;
}