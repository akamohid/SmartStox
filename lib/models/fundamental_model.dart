/// lib/models/fundamental_model.dart
/// Models for company fundamental data

class FundamentalData {
  final String name;
  final String sector;
  final String industry;
  final String marketCap;
  final String peRatio;
  final String high52;
  final String summary;
  final List<NewsItem> news;

  FundamentalData({
    required this.name,
    required this.sector,
    required this.industry,
    required this.marketCap,
    required this.peRatio,
    required this.high52,
    required this.summary,
    required this.news,
  });

  factory FundamentalData.fromJson(Map<String, dynamic> json) {
    return FundamentalData(
      name: json['name'] ?? 'Unknown',
      sector: json['sector'] ?? 'N/A',
      industry: json['industry'] ?? 'N/A',
      marketCap: json['market_cap'] ?? 'N/A',
      peRatio: json['pe_ratio'] ?? 'N/A',
      high52: json['high_52'] ?? 'N/A',
      summary: json['summary'] ?? '',
      news: _parseNews(json['news']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sector': sector,
      'industry': industry,
      'market_cap': marketCap,
      'pe_ratio': peRatio,
      'high_52': high52,
      'summary': summary,
      'news': news.map((e) => e.toJson()).toList(),
    };
  }

  static List<NewsItem> _parseNews(dynamic data) {
    if (data is! List) return [];
    return data
        .map((e) {
      try {
        return NewsItem.fromJson(e);
      } catch (e) {
        return null;
      }
    })
        .whereType<NewsItem>()
        .toList();
  }

  /// Get sector emoji based on type
  String get sectorEmoji {
    final lower = sector.toLowerCase();
    if (lower.contains('cement') || lower.contains('construction')) return '🏗️';
    if (lower.contains('energy') || lower.contains('oil') || lower.contains('gas')) {
      return '⚡';
    }
    if (lower.contains('bank') || lower.contains('financial')) return '🏦';
    if (lower.contains('tech')) return '💻';
    if (lower.contains('pharma') || lower.contains('health')) return '💊';
    if (lower.contains('retail') || lower.contains('consumer')) return '🛒';
    return '📊';
  }

  /// Check if PE ratio is available
  bool get hasPeRatio => peRatio != 'N/A' && peRatio.isNotEmpty;

  /// Parse PE ratio as double
  double get peRatioValue {
    try {
      return double.parse(peRatio);
    } catch (e) {
      return 0.0;
    }
  }

  @override
  String toString() => 'FundamentalData(name: $name, sector: $sector)';
}

class NewsItem {
  final String title;
  final String source;
  final String date;

  NewsItem({
    required this.title,
    required this.source,
    required this.date,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      title: json['title'] ?? '',
      source: json['source'] ?? 'Unknown',
      date: json['date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'source': source,
      'date': date,
    };
  }

  /// Get source emoji
  String get sourceEmoji {
    final lower = source.toLowerCase();
    if (lower.contains('psx') || lower.contains('notice')) return '📋';
    if (lower.contains('dawn') || lower.contains('geo') || lower.contains('geo news')) {
      return '📰';
    }
    if (lower.contains('times') || lower.contains('financial times')) return '📄';
    if (lower.contains('profit') || lower.contains('magazine')) return '📑';
    if (lower.contains('recorder') || lower.contains('business')) return '💼';
    return '📌';
  }

  /// Truncate title if too long
  String get truncatedTitle {
    if (title.length <= 80) return title;
    return '${title.substring(0, 80)}...';
  }

  @override
  String toString() => 'NewsItem(title: $title, source: $source)';
}

/// Sentiment data for news
class NewsSentiment {
  final double bullishPercent;
  final double neutralPercent;
  final double bearishPercent;
  final double confidence;
  final int sourcesAnalyzed;

  NewsSentiment({
    required this.bullishPercent,
    required this.neutralPercent,
    required this.bearishPercent,
    required this.confidence,
    required this.sourcesAnalyzed,
  });

  factory NewsSentiment.fromJson(Map<String, dynamic> json) {
    return NewsSentiment(
      bullishPercent: (json['bullish_percent'] ?? 0).toDouble(),
      neutralPercent: (json['neutral_percent'] ?? 0).toDouble(),
      bearishPercent: (json['bearish_percent'] ?? 0).toDouble(),
      confidence: (json['confidence'] ?? 0).toDouble(),
      sourcesAnalyzed: json['sources_analyzed'] ?? 0,
    );
  }

  /// Get dominant sentiment
  String get dominantSentiment {
    if (bullishPercent > neutralPercent && bullishPercent > bearishPercent) {
      return 'BULLISH';
    }
    if (bearishPercent > neutralPercent && bearishPercent > bullishPercent) {
      return 'BEARISH';
    }
    return 'NEUTRAL';
  }

  /// Get sentiment emoji
  String get sentimentEmoji {
    if (dominantSentiment == 'BULLISH') return '📈';
    if (dominantSentiment == 'BEARISH') return '📉';
    return '➡️';
  }

  @override
  String toString() =>
      'NewsSentiment($dominantSentiment, confidence: $confidence%, sources: $sourcesAnalyzed)';
}