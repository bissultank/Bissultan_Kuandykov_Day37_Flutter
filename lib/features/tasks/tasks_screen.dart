import 'package:flutter/material.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/logger/app_logger.dart';
import '../../core/widgets/status_widget_factory.dart';
import '../../data/models/api_response.dart';
import '../../data/repositories/tasks_repository.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _logger = AppLogger();
  final _analytics = AnalyticsService();

  bool _isOnline = true;
  RequestStatus _status = RequestStatus.loading;
  List<TaskModel> _tasks = [];

  @override
  void initState() {
    super.initState();
    _logger.info('TasksScreen opened', source: 'TasksScreen');
    _analytics.screenView('tasks');
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _status = RequestStatus.loading);
    _logger.debug('Loading tasks. isOnline=$_isOnline', source: 'TasksScreen');

    try {
      final repo = TasksRepositoryFactory.create(isOnline: _isOnline);
      final tasks = await repo.getTasks();
      _logger.info('Loaded ${tasks.length} tasks', source: 'TasksScreen');
      _analytics.track(
        'tasks_loaded',
        params: {'count': tasks.length, 'source': _isOnline ? 'remote' : 'local'},
      );
      setState(() {
        _tasks = tasks;
        _status = RequestStatus.success;
      });
    } catch (e) {
      _logger.error('Load error: $e', source: 'TasksScreen');
      setState(() => _status = RequestStatus.error);
    }
  }

  void _toggleMode(bool value) {
    setState(() => _isOnline = value);
    _logger.info('Mode switched: ${_isOnline ? "online" : "offline"}', source: 'TasksScreen');
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final repositoryName =
        _isOnline ? 'RemoteTasksRepository' : 'LocalTasksRepository';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Factory: TasksRepositoryFactory'),
                  const SizedBox(height: 8),
                  Text('Текущий репозиторий: $repositoryName'),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Online mode'),
                    subtitle: Text(_isOnline ? 'Remote source' : 'Local source'),
                    value: _isOnline,
                    onChanged: _toggleMode,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_status == RequestStatus.loading)
            Center(
              child: StatusWidgetFactory.create(
                RequestStatus.loading,
                message: 'Загрузка задач...',
              ),
            )
          else if (_status == RequestStatus.error)
            Center(
              child: StatusWidgetFactory.create(
                RequestStatus.error,
                message: 'Ошибка загрузки задач',
                onRetry: _loadTasks,
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Список задач'),
                    subtitle: Text('Всего: ${_tasks.length}'),
                  ),
                  const Divider(height: 1),
                  ..._tasks.map(_buildTaskTile),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(TaskModel task) {
    final priorityLabel = task.priority.toUpperCase();
    return ListTile(
      leading: Icon(
        task.completed ? Icons.check_circle : Icons.radio_button_unchecked,
      ),
      title: Text(task.title),
      subtitle: Text('Priority: $priorityLabel'),
      trailing: task.completed
          ? const Icon(Icons.done_all, size: 18)
          : const Icon(Icons.schedule, size: 18),
    );
  }
}
