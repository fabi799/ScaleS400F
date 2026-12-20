import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logging/diagnostic_logger.dart';
import '../../core/security/scale_credentials.dart';
import '../../core/security/secure_credentials_store.dart';
import '../../data/db/app_database.dart';
import '../../data/db/database_backup_service.dart';
import '../../data/repositories/measurement_repository.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/body_composition/body_composition_calculator.dart';
import '../../domain/body_composition/healthy_ranges.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/transport/mock_scale_transport.dart';
import '../../domain/transport/scale_transport.dart';
import '../../platform/platform_registry.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final measurementRepositoryProvider = Provider<MeasurementRepository>((ref) {
  return MeasurementRepository(ref.watch(appDatabaseProvider));
});

final diagnosticLoggerProvider = Provider<DiagnosticLogger>((ref) {
  return DiagnosticLogger(ref.watch(measurementRepositoryProvider));
});

final credentialsStoreProvider = Provider<SecureCredentialsStore>((ref) {
  return FlutterSecureCredentialsStore();
});

class ScaleCredentialsNotifier extends AsyncNotifier<ScaleCredentials> {
  @override
  Future<ScaleCredentials> build() {
    return ref.watch(credentialsStoreProvider).loadScaleCredentials();
  }

  Future<void> save(ScaleCredentials credentials) async {
    await ref.read(credentialsStoreProvider).saveScaleCredentials(credentials);
    state = AsyncData(credentials);
  }

  Future<void> clear() async {
    await ref.read(credentialsStoreProvider).clearScaleCredentials();
    state = const AsyncData(ScaleCredentials());
  }
}

final scaleCredentialsProvider =
    AsyncNotifierProvider<ScaleCredentialsNotifier, ScaleCredentials>(
      ScaleCredentialsNotifier.new,
    );

final backupServiceProvider = Provider<DatabaseBackupService>((ref) {
  return DatabaseBackupService(ref.watch(appDatabaseProvider));
});

final analyticsEngineProvider = Provider<AnalyticsEngine>((ref) {
  return const AnalyticsEngine();
});

final bodyCompositionCalculatorProvider = Provider<BodyCompositionCalculator>(
  (ref) => const BodyCompositionCalculator(),
);

final healthyRangeEvaluatorProvider = Provider<HealthyRangeEvaluator>(
  (ref) => const HealthyRangeEvaluator(),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark;

  void setMode(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class SimulatorEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => !PlatformRegistry.isAndroid;

  void setEnabled(bool enabled) => state = enabled;
}

final simulatorEnabledProvider =
    NotifierProvider<SimulatorEnabledNotifier, bool>(
      SimulatorEnabledNotifier.new,
    );

final scaleTransportProvider = Provider<ScaleTransport>((ref) {
  final useMock = ref.watch(simulatorEnabledProvider);
  final transport = PlatformRegistry.createTransport(
    useMockSimulator: useMock,
    credentialsStore: ref.watch(credentialsStoreProvider),
    logger: ref.watch(diagnosticLoggerProvider),
    calculator: ref.watch(bodyCompositionCalculatorProvider),
  );
  ref.onDispose(transport.dispose);
  return transport;
});

final diagnosticLogsStreamProvider =
    StreamProvider.family<List<DiagnosticLogEntry>, String?>((ref, category) {
      return ref
          .watch(measurementRepositoryProvider)
          .watchDiagnosticLogs(category: category);
    });

/// Inicializa el perfil por defecto y siembra 12 meses de histórico demo
/// la primera vez que la base de datos está vacía.
final appBootstrapProvider = FutureProvider<UserProfile>((ref) async {
  final repo = ref.watch(measurementRepositoryProvider);
  final profile = await repo.getOrCreateDefaultProfile();
  final count = await repo.countActiveMeasurements(profile.uuid);
  if (count == 0) {
    final mock = MockScaleTransport(
      calculator: ref.read(bodyCompositionCalculatorProvider),
    );
    final demoHistory = mock.generate12MonthHistory(profile: profile);
    await repo.insertBatch(demoHistory);
    await mock.dispose();
  }
  return profile;
});

final activeProfileProvider = StreamProvider<UserProfile?>((ref) {
  final boot = ref.watch(appBootstrapProvider);
  if (boot.isLoading) {
    return const Stream.empty();
  }
  return ref.watch(measurementRepositoryProvider).watchPrimaryProfile();
});

final measurementsStreamProvider = StreamProvider<List<Measurement>>((ref) {
  final profileAsync = ref.watch(activeProfileProvider);
  final profile = profileAsync.value;
  if (profile == null) {
    return Stream.value(const <Measurement>[]);
  }
  return ref
      .watch(measurementRepositoryProvider)
      .watchActiveMeasurements(profile.uuid);
});

final overviewSummaryProvider = Provider<OverviewSummary>((ref) {
  final profile = ref.watch(activeProfileProvider).value;
  final measurements = ref.watch(measurementsStreamProvider).value ?? const [];
  if (profile == null) {
    return const OverviewSummary(
      latest: null,
      sma7d: null,
      deltaVsYesterday: null,
      deltaVsSma7d: null,
      deltaVs30d: null,
      streakDays: 0,
      weeklyPaceKg: null,
      weightGoalProgress: null,
      fatGoalProgress: null,
    );
  }
  return ref
      .watch(analyticsEngineProvider)
      .buildOverview(measurements, profile);
});
