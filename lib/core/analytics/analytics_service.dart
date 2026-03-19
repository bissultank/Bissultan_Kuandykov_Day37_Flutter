// lib/core/analytics/analytics_service.dart
//
// ПАТТЕРН: Singleton
// AnalyticsService — единственный экземпляр сервиса аналитики.

import '../logger/app_logger.dart';

class AnalyticsEvent {
  final String name;
  final Map<String, dynamic> params;
  final DateTime timestamp;

  AnalyticsEvent({
    required this.name,
    this.params = const {},
  }) : timestamp = DateTime.now();
}

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();

  factory AnalyticsService() => _instance;

  AnalyticsService._internal();

  final _logger = AppLogger();
  final List<AnalyticsEvent> _events = [];

  List<AnalyticsEvent> get events => List.unmodifiable(_events);

  void track(String eventName, {Map<String, dynamic> params = const {}}) {
    final event = AnalyticsEvent(name: eventName, params: params);
    _events.add(event);
    _logger.info(
      'Track: $eventName ${params.isEmpty ? "" : params}',
      source: 'Analytics',
    );
  }

  void screenView(String screenName) {
    track('screen_view', params: {'screen': screenName});
  }

  void clear() => _events.clear();
}
