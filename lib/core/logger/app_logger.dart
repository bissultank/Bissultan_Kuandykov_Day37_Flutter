// lib/core/logger/app_logger.dart
//
// ПАТТЕРН: Singleton
// AppLogger — единственный экземпляр логгера для всего приложения.
// Используется в 3 местах: HomeScreen, TasksScreen, ProfileScreen.

enum LogLevel { debug, info, warning, error }

class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final String source;
  final String message;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.source,
    required this.message,
  });

  String get levelLabel {
    switch (level) {
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARN';
      case LogLevel.error:
        return 'ERROR';
    }
  }

  @override
  String toString() =>
      '[${timestamp.toIso8601String()}][$levelLabel][$source] $message';
}

class AppLogger {
  // Единственный экземпляр (eager initialization)
  static final AppLogger _instance = AppLogger._internal();

  // Factory-конструктор всегда возвращает один и тот же объект
  factory AppLogger() => _instance;

  // Приватный конструктор
  AppLogger._internal();

  final List<LogEntry> _logs = [];

  List<LogEntry> get logs => List.unmodifiable(_logs);

  void debug(String message, {String source = 'app'}) =>
      _log(LogLevel.debug, message, source);

  void info(String message, {String source = 'app'}) =>
      _log(LogLevel.info, message, source);

  void warning(String message, {String source = 'app'}) =>
      _log(LogLevel.warning, message, source);

  void error(String message, {String source = 'app'}) =>
      _log(LogLevel.error, message, source);

  void _log(LogLevel level, String message, String source) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      source: source,
      message: message,
    );
    _logs.add(entry);
    // ignore: avoid_print
    print(entry);
  }

  void clear() => _logs.clear();
}
