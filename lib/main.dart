import 'package:flutter/material.dart';

import 'app/app.dart';
import 'dependencies.dart';

Future<void> main() async {
  // Needed because StorageService uses a plugin before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await buildDependencies();
  runApp(App(dependencies: dependencies));
}
