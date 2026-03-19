import 'package:flutter/material.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/logger/app_logger.dart';
import '../../core/widgets/status_widget_factory.dart';
import '../../data/models/api_response.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _logger = AppLogger();
  final _analytics = AnalyticsService();

  RequestStatus _status = RequestStatus.loading;
  UserModel? _user;
  List<Map<String, dynamic>> _parsedResponses = [];

  final List<Map<String, dynamic>> _mockApiResponses = [
    {
      'type': 'user',
      'id': 42,
      'name': 'Алибек Сатыбалды',
      'email': 'alibek@example.com',
      'avatar_url': '',
    },
    {
      'type': 'task',
      'id': 101,
      'title': 'Задача из API',
      'completed': false,
      'priority': 'high',
    },
    {'type': 'error', 'status_code': 403, 'message': 'Доступ запрещен'},
    {'type': 'unknown_type', 'data': 'unexpected'},
  ];

  @override
  void initState() {
    super.initState();
    _logger.info('ProfileScreen opened', source: 'ProfileScreen');
    _analytics.screenView('profile');
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _status = RequestStatus.loading);
    await Future.delayed(const Duration(milliseconds: 500));

    final parsed = <Map<String, dynamic>>[];
    for (final json in _mockApiResponses) {
      final model = ApiResponseFactory.parse(json);
      _logger.debug(
        'ApiResponseFactory.parse(${json['type']}) -> ${model.runtimeType}',
        source: 'ProfileScreen',
      );
      parsed.add({'raw': json, 'model': model});
      if (model is UserModel) {
        _user = model;
      }
    }

    _analytics.track('profile_parsed', params: {'count': parsed.length});
    setState(() {
      _parsedResponses = parsed;
      _status = RequestStatus.success;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _status == RequestStatus.loading
          ? Center(
              child: StatusWidgetFactory.create(
                RequestStatus.loading,
                message: 'Парсинг API ответов...',
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_user != null) _buildUserCard(_user!),
                const SizedBox(height: 12),
                _buildParsedList(),
              ],
            ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(user.name.substring(0, 1))),
        title: Text(user.name),
        subtitle: Text('${user.email}\nid: ${user.id}'),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildParsedList() {
    return Card(
      child: Column(
        children: [
          const ListTile(
            title: Text('Factory: ApiResponseFactory'),
            subtitle: Text('Результаты парсинга по полю type'),
          ),
          const Divider(height: 1),
          ..._parsedResponses.map((entry) {
            final raw = entry['raw'] as Map<String, dynamic>;
            final model = entry['model'] as ApiModel;
            return ListTile(
              title: Text(model.runtimeType.toString()),
              subtitle: Text('type: ${raw['type']}'),
              trailing: _buildShortDescription(model),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildShortDescription(ApiModel model) {
    if (model is UserModel) {
      return Text('id ${model.id}');
    }
    if (model is TaskModel) {
      return Text(model.priority);
    }
    if (model is ApiErrorModel) {
      return Text('${model.statusCode}');
    }
    return const Text('unknown');
  }
}
