// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:hive_flutter/hive_flutter.dart';
//
// import 'app.dart';
// import 'hive/core/di/service_locator.dart';
// import 'hive/data/models/task_model.dart';
//
//
// /// ═══════════════════════════════════════════════
// /// App এর Entry Point
// /// এখানে Hive initialize, Adapter register,
// /// Box open, এবং GetIt setup হবে
// /// ═══════════════════════════════════════════════
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Status bar transparent করা
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
//   );
//
//   // ✅ Step 1: Hive Initialize
//   await Hive.initFlutter();
//
//   // ✅ Step 2: সব Adapter Register
//   Hive.registerAdapter(PriorityAdapter());
//   Hive.registerAdapter(TaskModelAdapter());
//
//   // ✅ Step 3: সব Box Open
//   await Hive.openBox<TaskModel>('tasks_box');
//   await Hive.openBox('settings_box');
//
//   // ✅ Step 4: GetIt দিয়ে Dependency Injection Setup
//   setupServiceLocator();
//
//   // ✅ Step 5: App চালু!
//   runApp(const TaskifyApp());
// }


import 'package:flutter/material.dart';
import 'package:hive_use/thread/home_screen.dart';


void main() {
  runApp(const ThreadMasterApp());
}

class ThreadMasterApp extends StatelessWidget {
  const ThreadMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thread Master',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        colorSchemeSeed: const Color(0xFF6C63FF),
        cardTheme: CardThemeData(
          color: const Color(0xFF1D1F33),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}


