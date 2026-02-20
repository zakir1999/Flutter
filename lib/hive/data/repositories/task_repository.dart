import 'package:hive/hive.dart';
import '../models/task_model.dart';

/// ═══════════════════════════════════════════════
/// Task Repository — Hive CRUD Operations
///
/// Hive Box কে সরাসরি ব্যবহার না করে
/// Repository দিয়ে wrap করা হয়েছে (Clean Architecture)
/// ═══════════════════════════════════════════════
class TaskRepository {
  final Box<TaskModel> _box;

  TaskRepository(this._box);

  // ── READ ──
  List<TaskModel> getAllTasks() {
    final tasks = _box.values.toList();
    tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return tasks;
  }

  TaskModel? getTask(String id) => _box.get(id);

  // ── CREATE ──
  Future<void> addTask(TaskModel task) async {
    await _box.put(task.id, task);
  }

  // ── UPDATE ──
  Future<void> updateTask(TaskModel task) async {
    await _box.put(task.id, task);
  }

  // ── DELETE ──
  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  // ── TOGGLE COMPLETE ──
  Future<TaskModel> toggleTask(String id) async {
    final task = _box.get(id);
    if (task == null) throw Exception('Task not found');

    final updated = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
      clearCompletedAt: task.isCompleted,
    );
    await _box.put(id, updated);
    return updated;
  }

  // ── CLEAR ALL ──
  Future<void> clearAll() async {
    await _box.clear();
  }

  // ── STATS ──
  int get totalCount => _box.length;

  int get completedCount =>
      _box.values.where((t) => t.isCompleted).length;

  int get pendingCount =>
      _box.values.where((t) => !t.isCompleted).length;

  int get overdueCount =>
      _box.values.where((t) => t.isOverdue).length;

  Map<String, int> get categoryBreakdown {
    final map = <String, int>{};
    for (final task in _box.values) {
      map[task.category] = (map[task.category] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> get categoryCompletedBreakdown {
    final map = <String, int>{};
    for (final task in _box.values.where((t) => t.isCompleted)) {
      map[task.category] = (map[task.category] ?? 0) + 1;
    }
    return map;
  }
}