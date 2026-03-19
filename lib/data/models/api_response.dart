// lib/data/models/api_response.dart
//
// ПАТТЕРН: Factory в реальной задаче
// Фабрика для парсинга ответов API по типу ('user', 'task', 'error').

import 'package:equatable/equatable.dart';

// --- Базовая модель ---
abstract class ApiModel extends Equatable {
  const ApiModel();
}

// --- Конкретные модели ---

class UserModel extends ApiModel {
  final int id;
  final String name;
  final String email;
  final String avatarUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
  });

  @override
  List<Object?> get props => [id, name, email, avatarUrl];
}

class TaskModel extends ApiModel {
  final int id;
  final String title;
  final bool completed;
  final String priority;

  const TaskModel({
    required this.id,
    required this.title,
    required this.completed,
    required this.priority,
  });

  @override
  List<Object?> get props => [id, title, completed, priority];
}

class ApiErrorModel extends ApiModel {
  final int statusCode;
  final String message;

  const ApiErrorModel({required this.statusCode, required this.message});

  @override
  List<Object?> get props => [statusCode, message];
}

class UnknownModel extends ApiModel {
  final String rawType;
  const UnknownModel(this.rawType);

  @override
  List<Object?> get props => [rawType];
}

// --- ФАБРИКА для парсинга ответов API ---

class ApiResponseFactory {
  /// Создаёт нужную модель по полю 'type' из JSON-ответа API
  static ApiModel parse(Map<String, dynamic> json) {
    final type = json['type'] as String?;

    switch (type) {
      case 'user':
        return UserModel(
          id: json['id'] as int,
          name: json['name'] as String,
          email: json['email'] as String,
          avatarUrl: json['avatar_url'] as String? ?? '',
        );

      case 'task':
        return TaskModel(
          id: json['id'] as int,
          title: json['title'] as String,
          completed: json['completed'] as bool? ?? false,
          priority: json['priority'] as String? ?? 'medium',
        );

      case 'error':
        return ApiErrorModel(
          statusCode: json['status_code'] as int? ?? 500,
          message: json['message'] as String? ?? 'Unknown error',
        );

      default:
        return UnknownModel(type ?? 'null');
    }
  }

  /// Парсинг списка ответов
  static List<ApiModel> parseList(List<Map<String, dynamic>> jsonList) {
    return jsonList.map(parse).toList();
  }
}
