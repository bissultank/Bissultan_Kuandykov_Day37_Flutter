// lib/core/widgets/status_widget_factory.dart
//
// ПАТТЕРН: Factory
// Фабрика создаёт виджеты статуса (loading / success / error) по enum.

import 'package:flutter/material.dart';

// Enum состояний
enum RequestStatus { loading, success, error }

// Абстрактный интерфейс (базовый класс виджета статуса)
abstract class StatusWidgetBase extends StatelessWidget {
  const StatusWidgetBase({super.key});
}

// --- Конкретные реализации ---

class LoadingStatusWidget extends StatusWidgetBase {
  final String? message;

  const LoadingStatusWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message ?? 'Загрузка...',
            style: TextStyle(
              color: Colors.blue.shade800,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class SuccessStatusWidget extends StatusWidgetBase {
  final String? message;

  const SuccessStatusWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green.shade600,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            message ?? 'Успешно!',
            style: TextStyle(
              color: Colors.green.shade800,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class ErrorStatusWidget extends StatusWidgetBase {
  final String? message;
  final VoidCallback? onRetry;

  const ErrorStatusWidget({super.key, this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.red.shade600,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            message ?? 'Произошла ошибка',
            style: TextStyle(
              color: Colors.red.shade800,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh, size: 16, color: Colors.red.shade700),
              label: Text(
                'Повторить',
                style: TextStyle(color: Colors.red.shade700, fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --- ФАБРИКА ---

class StatusWidgetFactory {
  // Статический метод создаёт нужный виджет по enum
  static StatusWidgetBase create(
    RequestStatus status, {
    String? message,
    VoidCallback? onRetry,
  }) {
    switch (status) {
      case RequestStatus.loading:
        return LoadingStatusWidget(message: message);
      case RequestStatus.success:
        return SuccessStatusWidget(message: message);
      case RequestStatus.error:
        return ErrorStatusWidget(message: message, onRetry: onRetry);
    }
  }
}
