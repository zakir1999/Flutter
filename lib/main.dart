import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/di/service_locator.dart';
import 'data/models/task_model.dart';


/// ═══════════════════════════════════════════════
/// App এর Entry Point
/// এখানে Hive initialize, Adapter register,
/// Box open, এবং GetIt setup হবে
/// ═══════════════════════════════════════════════
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar transparent করা
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  // ✅ Step 1: Hive Initialize
  await Hive.initFlutter();

  // ✅ Step 2: সব Adapter Register
  Hive.registerAdapter(PriorityAdapter());
  Hive.registerAdapter(TaskModelAdapter());

  // ✅ Step 3: সব Box Open
  await Hive.openBox<TaskModel>('tasks_box');
  await Hive.openBox('settings_box');

  // ✅ Step 4: GetIt দিয়ে Dependency Injection Setup
  setupServiceLocator();

  // ✅ Step 5: App চালু!
  runApp(const TaskifyApp());
}