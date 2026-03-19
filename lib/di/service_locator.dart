// lib/di/service_locator.dart
//
// СРАВНЕНИЕ: DI через get_it vs чистый Singleton
//
// Плюсы DI (get_it):
// 1. Тестируемость — легко подменить любую зависимость на Mock
// 2. Явные зависимости — видно, что и откуда используется
// 3. Гибкость — один интерфейс, разные реализации (dev/prod)
// 4. Composition root — все зависимости регистрируются в одном месте
// 5. Lifecycle management — lazy/singleton/factory регистрации
//
// Минусы DI (get_it):
// 1. Бойлерплейт — нужно регистрировать каждую зависимость
// 2. Runtime ошибки — если забыл зарегистрировать, crash при вызове
// 3. Сложность для новичков — нужно понять концепцию контейнера
// 4. Неявный порядок — зависимости должны регистрироваться до использования
// 5. Тяжелее дебажить — цепочка зависимостей неочевидна без явного кода
//
// Плюсы чистого Singleton:
// 1. Простота — нет дополнительных пакетов, всё в одном классе
// 2. Везде доступен — MyClass() из любого файла
// 3. Гарантия единственности — встроена в язык (static final)
// 4. Нет runtime ошибок инициализации
// 5. Меньше кода и зависимостей
//
// Минусы чистого Singleton:
// 1. Сложно тестировать — нельзя заменить на Mock без рефакторинга
// 2. Глобальное состояние — скрытые зависимости между компонентами
// 3. Жёсткая связность — модуль знает о конкретном классе, не об интерфейсе
// 4. Состояние между тестами — static field живёт всё время выполнения
// 5. Нарушает SRP — класс сам управляет своим жизненным циклом

import 'package:get_it/get_it.dart';
import '../core/logger/app_logger.dart';
import '../core/analytics/analytics_service.dart';
import '../data/repositories/tasks_repository.dart';

final getIt = GetIt.instance;

/// Регистрируем все зависимости в одном месте (Composition Root)
void setupDependencies({bool isOnline = true}) {
  // Логгер — через DI можно заменить на MockLogger в тестах
  if (!getIt.isRegistered<AppLogger>()) {
    getIt.registerLazySingleton<AppLogger>(() => AppLogger());
  }

  // Аналитика
  if (!getIt.isRegistered<AnalyticsService>()) {
    getIt.registerLazySingleton<AnalyticsService>(() => AnalyticsService());
  }

  // Repository — Factory выбирает реализацию по isOnline
  if (!getIt.isRegistered<TasksRepository>()) {
    getIt.registerLazySingleton<TasksRepository>(
      () => TasksRepositoryFactory.create(isOnline: isOnline),
    );
  }
}
