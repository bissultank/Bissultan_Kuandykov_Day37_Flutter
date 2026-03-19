// test/patterns_test.dart
//
// Тесты подтверждают:
// 1. Singleton не создаётся повторно (один экземпляр)
// 2. Factory возвращает правильный виджет по enum
// 3. ApiResponseFactory корректно парсит разные типы
// 4. TasksRepositoryFactory выбирает правильную реализацию

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_patterns_app/core/logger/app_logger.dart';
import 'package:flutter_patterns_app/core/analytics/analytics_service.dart';
import 'package:flutter_patterns_app/core/widgets/status_widget_factory.dart';
import 'package:flutter_patterns_app/data/models/api_response.dart';
import 'package:flutter_patterns_app/data/repositories/tasks_repository.dart';

void main() {
  // ============================================================
  // ГРУППА 1: Singleton — AppLogger
  // ============================================================
  group('AppLogger Singleton', () {
    test('всегда возвращает один и тот же экземпляр', () {
      final logger1 = AppLogger();
      final logger2 = AppLogger();
      final logger3 = AppLogger();

      // Все три переменные указывают на один объект
      expect(identical(logger1, logger2), isTrue);
      expect(identical(logger2, logger3), isTrue);
      expect(logger1 == logger2, isTrue);
    });

    test('hashCode одинаков у всех экземпляров', () {
      final logger1 = AppLogger();
      final logger2 = AppLogger();

      expect(logger1.hashCode, equals(logger2.hashCode));
    });

    test('состояние разделяется между "экземплярами"', () {
      final logger1 = AppLogger();
      final logger2 = AppLogger();

      logger1.clear();
      logger1.info('тестовое сообщение', source: 'test');

      // logger2 видит то же сообщение, потому что это один объект
      expect(logger2.logs.length, equals(1));
      expect(logger2.logs.first.message, equals('тестовое сообщение'));
      expect(logger2.logs.first.source, equals('test'));

      logger1.clear();
    });

    test('логгер корректно записывает разные уровни', () {
      final logger = AppLogger();
      logger.clear();

      logger.debug('debug msg', source: 'test');
      logger.info('info msg', source: 'test');
      logger.warning('warning msg', source: 'test');
      logger.error('error msg', source: 'test');

      expect(logger.logs.length, equals(4));
      expect(logger.logs[0].level, equals(LogLevel.debug));
      expect(logger.logs[1].level, equals(LogLevel.info));
      expect(logger.logs[2].level, equals(LogLevel.warning));
      expect(logger.logs[3].level, equals(LogLevel.error));

      logger.clear();
    });

    test('logs возвращает неизменяемый список', () {
      final logger = AppLogger();
      logger.clear();
      logger.info('test');

      expect(() => logger.logs.add(
        LogEntry(
          timestamp: DateTime.now(),
          level: LogLevel.info,
          source: 'test',
          message: 'external',
        ),
      ), throwsUnsupportedError);

      logger.clear();
    });
  });

  // ============================================================
  // ГРУППА 2: Singleton — AnalyticsService
  // ============================================================
  group('AnalyticsService Singleton', () {
    test('всегда возвращает один и тот же экземпляр', () {
      final a1 = AnalyticsService();
      final a2 = AnalyticsService();

      expect(identical(a1, a2), isTrue);
    });

    test('события разделяются между "экземплярами"', () {
      final a1 = AnalyticsService();
      final a2 = AnalyticsService();
      a1.clear();

      a1.track('test_event');
      expect(a2.events.length, equals(1));
      expect(a2.events.first.name, equals('test_event'));

      a1.clear();
    });

    test('screenView записывает событие screen_view', () {
      final analytics = AnalyticsService();
      analytics.clear();

      analytics.screenView('home');

      expect(analytics.events.length, equals(1));
      expect(analytics.events.first.name, equals('screen_view'));
      expect(analytics.events.first.params['screen'], equals('home'));

      analytics.clear();
    });
  });

  // ============================================================
  // ГРУППА 3: Factory — StatusWidgetFactory
  // ============================================================
  group('StatusWidgetFactory', () {
    test('создаёт LoadingStatusWidget для RequestStatus.loading', () {
      final widget = StatusWidgetFactory.create(RequestStatus.loading);
      expect(widget, isA<LoadingStatusWidget>());
    });

    test('создаёт SuccessStatusWidget для RequestStatus.success', () {
      final widget = StatusWidgetFactory.create(RequestStatus.success);
      expect(widget, isA<SuccessStatusWidget>());
    });

    test('создаёт ErrorStatusWidget для RequestStatus.error', () {
      final widget = StatusWidgetFactory.create(RequestStatus.error);
      expect(widget, isA<ErrorStatusWidget>());
    });

    test('передаёт message в созданный виджет', () {
      final widget = StatusWidgetFactory.create(
        RequestStatus.success,
        message: 'Готово!',
      ) as SuccessStatusWidget;

      expect(widget.message, equals('Готово!'));
    });

    test('передаёт onRetry в ErrorStatusWidget', () {
      bool called = false;
      final widget = StatusWidgetFactory.create(
        RequestStatus.error,
        onRetry: () => called = true,
      ) as ErrorStatusWidget;

      widget.onRetry?.call();
      expect(called, isTrue);
    });

    testWidgets('виджеты рендерятся без ошибок', (tester) async {
      for (final status in RequestStatus.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: StatusWidgetFactory.create(status),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  // ============================================================
  // ГРУППА 4: Factory — ApiResponseFactory
  // ============================================================
  group('ApiResponseFactory', () {
    test('парсит тип "user" в UserModel', () {
      final json = {
        'type': 'user',
        'id': 1,
        'name': 'Тест',
        'email': 'test@test.com',
        'avatar_url': '',
      };

      final model = ApiResponseFactory.parse(json);

      expect(model, isA<UserModel>());
      final user = model as UserModel;
      expect(user.id, equals(1));
      expect(user.name, equals('Тест'));
      expect(user.email, equals('test@test.com'));
    });

    test('парсит тип "task" в TaskModel', () {
      final json = {
        'type': 'task',
        'id': 5,
        'title': 'Написать тесты',
        'completed': true,
        'priority': 'high',
      };

      final model = ApiResponseFactory.parse(json);

      expect(model, isA<TaskModel>());
      final task = model as TaskModel;
      expect(task.id, equals(5));
      expect(task.title, equals('Написать тесты'));
      expect(task.completed, isTrue);
      expect(task.priority, equals('high'));
    });

    test('парсит тип "error" в ApiErrorModel', () {
      final json = {
        'type': 'error',
        'status_code': 404,
        'message': 'Not Found',
      };

      final model = ApiResponseFactory.parse(json);

      expect(model, isA<ApiErrorModel>());
      final error = model as ApiErrorModel;
      expect(error.statusCode, equals(404));
      expect(error.message, equals('Not Found'));
    });

    test('возвращает UnknownModel для неизвестного типа', () {
      final json = {'type': 'something_weird', 'data': 123};

      final model = ApiResponseFactory.parse(json);

      expect(model, isA<UnknownModel>());
      expect((model as UnknownModel).rawType, equals('something_weird'));
    });

    test('возвращает UnknownModel при отсутствии поля type', () {
      final json = {'id': 1, 'name': 'без типа'};

      final model = ApiResponseFactory.parse(json);

      expect(model, isA<UnknownModel>());
    });

    test('parseList корректно обрабатывает список', () {
      final list = [
        {'type': 'user', 'id': 1, 'name': 'A', 'email': 'a@a.com'},
        {'type': 'task', 'id': 2, 'title': 'T', 'completed': false},
        {'type': 'error', 'status_code': 500, 'message': 'ISE'},
      ];

      final models = ApiResponseFactory.parseList(list);

      expect(models.length, equals(3));
      expect(models[0], isA<UserModel>());
      expect(models[1], isA<TaskModel>());
      expect(models[2], isA<ApiErrorModel>());
    });
  });

  // ============================================================
  // ГРУППА 5: Factory — TasksRepositoryFactory
  // ============================================================
  group('TasksRepositoryFactory', () {
    test('возвращает RemoteTasksRepository при isOnline: true', () {
      final repo = TasksRepositoryFactory.create(isOnline: true);
      expect(repo, isA<RemoteTasksRepository>());
    });

    test('возвращает LocalTasksRepository при isOnline: false', () {
      final repo = TasksRepositoryFactory.create(isOnline: false);
      expect(repo, isA<LocalTasksRepository>());
    });

    test('LocalTasksRepository возвращает данные', () async {
      final repo = TasksRepositoryFactory.create(isOnline: false);
      final tasks = await repo.getTasks();

      expect(tasks, isNotEmpty);
      expect(tasks.first, isA<TaskModel>());
    });

    test('RemoteTasksRepository возвращает данные', () async {
      final repo = TasksRepositoryFactory.create(isOnline: true);
      final tasks = await repo.getTasks();

      expect(tasks, isNotEmpty);
      expect(tasks.first, isA<TaskModel>());
    });
  });
}
