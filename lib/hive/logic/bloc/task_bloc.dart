import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

/// ═══════════════════════════════════════════════
/// Task BLoC — সব Business Logic এখানে
///
/// Event আসে → Logic চলে → State বের হয়
/// ═══════════════════════════════════════════════
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _repository;

  TaskBloc(this._repository) : super(const TaskState()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTaskComplete>(_onToggleTask);
    on<ChangeStatusFilter>(_onChangeStatusFilter);
    on<ChangeCategoryFilter>(_onChangeCategoryFilter);
    on<SearchTasks>(_onSearchTasks);
  }

  // ── Load all tasks ──
  void _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) {
    final tasks = _repository.getAllTasks();
    emit(state.copyWith(
      allTasks: tasks,
      filteredTasks: _applyFilters(
        tasks,
        state.statusFilter,
        state.selectedCategory,
        state.searchQuery,
      ),
      isLoading: false,
      clearError: true,
    ));
  }

  // ── Add task ──
  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    try {
      await _repository.addTask(event.task);
      add(LoadTasks());
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to add task'));
    }
  }

  // ── Update task ──
  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    try {
      await _repository.updateTask(event.task);
      add(LoadTasks());
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update task'));
    }
  }

  // ── Delete task ──
  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    try {
      await _repository.deleteTask(event.id);
      add(LoadTasks());
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete task'));
    }
  }

  // ── Toggle complete ──
  Future<void> _onToggleTask(
      ToggleTaskComplete event,
      Emitter<TaskState> emit,
      ) async {
    try {
      await _repository.toggleTask(event.id);
      add(LoadTasks());
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update task'));
    }
  }

  // ── Change status filter ──
  void _onChangeStatusFilter(
      ChangeStatusFilter event,
      Emitter<TaskState> emit,
      ) {
    emit(state.copyWith(
      statusFilter: event.filter,
      filteredTasks: _applyFilters(
        state.allTasks,
        event.filter,
        state.selectedCategory,
        state.searchQuery,
      ),
    ));
  }

  // ── Change category filter ──
  void _onChangeCategoryFilter(
      ChangeCategoryFilter event,
      Emitter<TaskState> emit,
      ) {
    emit(state.copyWith(
      selectedCategory: event.category,
      clearCategory: event.category == null,
      filteredTasks: _applyFilters(
        state.allTasks,
        state.statusFilter,
        event.category,
        state.searchQuery,
      ),
    ));
  }

  // ── Search ──
  void _onSearchTasks(SearchTasks event, Emitter<TaskState> emit) {
    emit(state.copyWith(
      searchQuery: event.query,
      filteredTasks: _applyFilters(
        state.allTasks,
        state.statusFilter,
        state.selectedCategory,
        event.query,
      ),
    ));
  }

  // ═══════════════════════════════════
  // 🔍 Filter Logic — সব filter একসাথে apply করে
  // ═══════════════════════════════════
  List<TaskModel> _applyFilters(
      List<TaskModel> tasks,
      TaskStatusFilter statusFilter,
      String? category,
      String query,
      ) {
    var result = List<TaskModel>.from(tasks);

    // Status Filter
    switch (statusFilter) {
      case TaskStatusFilter.pending:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case TaskStatusFilter.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case TaskStatusFilter.all:
        break;
    }

    // Category Filter
    if (category != null) {
      result = result.where((t) => t.category == category).toList();
    }

    // Search
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result.where((t) {
        return t.title.toLowerCase().contains(q) ||
            (t.description?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    // Sort: incomplete first, then by date
    result.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });

    return result;
  }
}