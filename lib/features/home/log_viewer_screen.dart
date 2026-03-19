import 'package:flutter/material.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/logger/app_logger.dart';

class LogViewerScreen extends StatelessWidget {
  const LogViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final logger = AppLogger();
    final analytics = AnalyticsService();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Logs & Analytics'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Logs'),
              Tab(text: 'Events'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _LogsTab(logs: logger.logs),
            _EventsTab(events: analytics.events),
          ],
        ),
      ),
    );
  }
}

class _LogsTab extends StatelessWidget {
  final List<LogEntry> logs;

  const _LogsTab({required this.logs});

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return const Center(child: Text('Логов пока нет'));
    }

    return ListView.separated(
      itemCount: logs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, index) {
        final log = logs[logs.length - 1 - index];
        return ListTile(
          dense: true,
          title: Text('[${log.levelLabel}] ${log.message}'),
          subtitle: Text('${log.source} • ${_formatTime(log.timestamp)}'),
        );
      },
    );
  }
}

class _EventsTab extends StatelessWidget {
  final List<AnalyticsEvent> events;

  const _EventsTab({required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Center(child: Text('Событий пока нет'));
    }

    return ListView.separated(
      itemCount: events.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, index) {
        final event = events[events.length - 1 - index];
        return ListTile(
          dense: true,
          title: Text(event.name),
          subtitle: Text(
            event.params.isEmpty
                ? _formatTime(event.timestamp)
                : '${event.params} • ${_formatTime(event.timestamp)}',
          ),
        );
      },
    );
  }
}

String _formatTime(DateTime dateTime) {
  final hh = dateTime.hour.toString().padLeft(2, '0');
  final mm = dateTime.minute.toString().padLeft(2, '0');
  final ss = dateTime.second.toString().padLeft(2, '0');
  return '$hh:$mm:$ss';
}
