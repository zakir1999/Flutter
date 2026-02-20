import 'package:flutter/material.dart';

import '../../data/models/task_model.dart';
import '../screens/add_task_screen.dart';
import '../screens/main_screen.dart';
import '../screens/task_details_screen.dart';

/// ═══════════════════════════════════════════════
/// App Router — সব route একজায়গায়
/// Named routes + onGenerateRoute pattern
/// ═══════════════════════════════════════════════
class AppRouter {
  // ── Route Names ──
  static const String main = '/';
  static const String addTask = '/add-task';
  static const String editTask = '/edit-task';
  static const String taskDetail = '/task-detail';

  // ── Route Generator ──
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case main:
        return _buildRoute(const MainScreen(), settings);

      case addTask:
        return _buildRoute(const AddTaskScreen(), settings);

      case editTask:
        final task = settings.arguments as TaskModel;
        return _buildRoute(AddTaskScreen(existingTask: task), settings);

      case taskDetail:
        final task = settings.arguments as TaskModel;
        return _buildRoute(TaskDetailScreen(task: task), settings);

      default:
        return _buildRoute(
          const Scaffold(
            body: Center(child: Text('Page not found 🔍')),
          ),
          settings,
        );
    }
  }

  // ── Custom Page Transition ──
  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}