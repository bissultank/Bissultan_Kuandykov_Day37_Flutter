// lib/data/repositories/tasks_repository.dart
//
// ПАТТЕРН: Factory — выбор реализации репозитория по режиму (online/offline)

import '../models/api_response.dart';

// --- Абстрактный интерфейс ---
abstract class TasksRepository {
  Future<List<TaskModel>> getTasks();
  Future<void> addTask(TaskModel task);
}

// --- Локальная реализация (Drift / SQLite) ---
class LocalTasksRepository implements TasksRepository {
  final List<TaskModel> _store = [
    const TaskModel(id: 1, title: 'Изучить Singleton', completed: true, priority: 'high'),
    const TaskModel(id: 2, title: 'Изучить Factory', completed: false, priority: 'high'),
    const TaskModel(id: 3, title: 'Написать тесты', completed: false, priority: 'medium'),
  ];

  @override
  Future<List<TaskModel>> getTasks() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_store);
  }

  @override
  Future<void> addTask(TaskModel task) async {
    _store.add(task);
  }
}

// --- Удалённая реализация (Firestore / REST API) ---
class RemoteTasksRepository implements TasksRepository {
  @override
  Future<List<TaskModel>> getTasks() async {
    // Имитация сетевого запроса
    await Future.delayed(const Duration(milliseconds: 800));
    return const [
      TaskModel(id: 10, title: 'Задача из облака #1', completed: false, priority: 'high'),
      TaskModel(id: 11, title: 'Задача из облака #2', completed: true, priority: 'low'),
      TaskModel(id: 12, title: 'Задача из облака #3', completed: false, priority: 'medium'),
    ];
  }

  @override
  Future<void> addTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 400));
    // POST /api/tasks
  }
}

// --- ФАБРИКА репозиториев ---
class TasksRepositoryFactory {
  static TasksRepository create({required bool isOnline}) {
    if (isOnline) {
      return RemoteTasksRepository();
    } else {
      return LocalTasksRepository();
    }
  }
}
