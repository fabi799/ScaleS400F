import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/logging/log_sanitizer.dart';
import 'core/theme/app_theme.dart';
import 'features/shared/providers.dart';
import 'features/shell/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Captura global de errores con sanitización automática (ADR-008).
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint(
      '[ScaleS400F][FlutterError] ${sanitizeLogMessage(details.exceptionAsString())}',
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint(
      '[ScaleS400F][Uncaught] ${sanitizeLogMessage(error.toString())}',
    );
    return true;
  };

  runApp(const ProviderScope(child: ScaleS400App()));
}

class ScaleS400App extends ConsumerWidget {
  const ScaleS400App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'ScaleS400F',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const AppShell(),
    );
  }
}
