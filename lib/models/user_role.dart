import 'package:flutter/material.dart';

/// Роль пользователя в приложении
enum UserRole {
  teacher,
  technician;

  /// Читаемое название роли
  String get title {
    switch (this) {
      case UserRole.teacher:
        return 'Преподаватель';
      case UserRole.technician:
        return 'Техник';
    }
  }

  /// Иконка роли
  IconData get icon {
    switch (this) {
      case UserRole.teacher:
        return Icons.person;
      case UserRole.technician:
        return Icons.build;
    }
  }

  /// Доступные вкладки навигации (индексы: 0 — преподаватель, 1 — техник, 2 — настройки)
  List<int> get availableTabs {
    switch (this) {
      case UserRole.teacher:
        return [0, 2];
      case UserRole.technician:
        return [1, 2];
    }
  }
}