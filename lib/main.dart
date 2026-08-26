import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection_container.dart';

/// Single entry point for every environment. Environment behavior (API
/// base URL, pagination size, search debounce) comes entirely from
/// `--dart-define` values baked into [AppConfig] at build/run time - see
/// README.md for the Development/Staging/Production run commands.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const PostsApp());
}
