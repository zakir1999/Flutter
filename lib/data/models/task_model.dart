// lib/data/models/task_model.dart

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

// ✅ এই নাম EXACTLY মিলতে হবে — task_model.g.dart
part 'task_model.g.dart';

/// ═══════════════════════════════════════════════
/// Priority Enum
/// ═══════════════════════════════════════════════
@HiveType(typeId: 0)
enum Priority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

/// ═══════════════════════════════════════════════
/// Task Model
/// ═══════════════════════════════════════════════
@HiveType(typeId: 1)
class TaskModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final Priority priority;

  @HiveField(5)
  final bool isCompleted;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime? dueDate;

  @HiveField(8)
  final DateTime? completedAt;

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    this.priority = Priority.medium,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    Priority? priority,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? completedAt,
    bool clearDescription = false,
    bool clearDueDate = false,
    bool clearCompletedAt = false,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: clearDescription ? null : (description ?? this.description),
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  @override
  List<Object?> get props => [
    id, title, description, category, priority,
    isCompleted, createdAt, dueDate, completedAt,
  ];
}