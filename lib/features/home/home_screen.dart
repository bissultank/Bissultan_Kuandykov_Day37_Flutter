import 'package:flutter/material.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/logger/app_logger.dart';
import '../../core/widgets/status_widget_factory.dart';
import '../profile/profile_screen.dart';
import '../tasks/tasks_screen.dart';
import 'log_viewer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _logger = AppLogger();
  final _analytics = AnalyticsService();

  RequestStatus _demoStatus = RequestStatus.loading;

  @override
  void initState() {
    super.initState();
    _logger.info('HomeScreen opened', source: 'HomeScreen');
    _analytics.screenView('home');
  }

  void _setStatus(RequestStatus value) {
    setState(() {
      _demoStatus = value;
    });
    _logger.info('Status changed: $_demoStatus', source: 'HomeScreen');
    _analytics.track('status_changed', params: {'status': _demoStatus.name});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Patterns Demo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Logs',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LogViewerScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSingletonCard(context),
          const SizedBox(height: 12),
          _buildStatusFactoryCard(),
          const SizedBox(height: 12),
          _buildNavigationCard(context),
        ],
      ),
    );
  }

  Widget _buildSingletonCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Singleton: AppLogger + AnalyticsService',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Один экземпляр сервисов используется на всех экранах.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Событий аналитики: ${_analytics.events.length}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    _logger.info('Home action tap', source: 'HomeScreen');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Лог добавлен')),
                    );
                  },
                  icon: const Icon(Icons.article_outlined),
                  label: const Text('Добавить лог'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    _analytics.track('home_button_tap');
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Событие аналитики добавлено')),
                    );
                  },
                  icon: const Icon(Icons.analytics_outlined),
                  label: const Text('Добавить событие'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFactoryCard() {
    const statusTitles = {
      RequestStatus.loading: 'loading',
      RequestStatus.success: 'success',
      RequestStatus.error: 'error',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Factory: StatusWidgetFactory'),
            const SizedBox(height: 8),
            SegmentedButton<RequestStatus>(
              segments: RequestStatus.values
                  .map(
                    (status) => ButtonSegment<RequestStatus>(
                      value: status,
                      label: Text(statusTitles[status]!),
                    ),
                  )
                  .toList(),
              selected: {_demoStatus},
              onSelectionChanged: (selection) => _setStatus(selection.first),
            ),
            const SizedBox(height: 12),
            Center(
              child: StatusWidgetFactory.create(
                _demoStatus,
                message: _demoStatus == RequestStatus.loading
                    ? 'Загрузка данных...'
                    : _demoStatus == RequestStatus.success
                        ? 'Данные успешно загружены'
                        : 'Ошибка запроса',
                onRetry: _demoStatus == RequestStatus.error
                    ? () => _setStatus(RequestStatus.loading)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationCard(BuildContext context) {
    return Card(
      child: Column(
        children: [
          const ListTile(
            title: Text('Навигация'),
            subtitle: Text('Проверка паттернов на других экранах'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.task_outlined),
            title: const Text('Tasks Screen'),
            subtitle: const Text('Factory репозитория + Singleton'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TasksScreen()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile Screen'),
            subtitle: const Text('Factory парсинга API + Singleton'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
