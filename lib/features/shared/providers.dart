import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logging/diagnostic_logger.dart';
import '../../core/security/scale_credentials.dart';
import '../../core/security/secure_credentials_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/updates/release_update_checker.dart';
import '../../core/updates/release_update_installer.dart';
import '../../data/db/app_database.dart';
import '../../data/db/database_backup_service.dart';
import '../../data/export/data_exporter.dart';
import '../../data/export/full_backup_service.dart';
import '../../data/repositories/measurement_repository.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/analytics/comparison_engine.dart';
import '../../domain/body_composition/body_composition_calculator.dart';
import '../../domain/body_composition/healthy_ranges.dart';
import '../../domain/health/external_health_gateway.dart';
import '../../domain/importers/import_orchestrator.dart';
import '../../domain/models/body_tape_measurement.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/metric_definition.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/sync/sync_models.dart';
import '../../domain/transport/scale_transport.dart';
import '../../platform/desktop/noop_health_gateway.dart';
import '../../platform/health_android/health_connect_gateway.dart';
import '../../platform/platform_registry.dart';
import '../../sync/lan_wifi/lan_sync_client.dart';
import '../../sync/lan_wifi/lan_sync_server.dart';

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

final dataExporterProvider = Provider<DataExporter>(
  (ref) => const DataExporter(),
);

final importOrchestratorProvider = Provider<ImportOrchestrator>((ref) {
  return ImportOrchestrator(
    repository: ref.watch(measurementRepositoryProvider),
    backupService: ref.watch(backupServiceProvider),
    logger: ref.watch(diagnosticLoggerProvider),
  );
});

final lanSyncServerProvider = Provider<LanSyncServer>((ref) {
  final server = LanSyncServer(
    repository: ref.watch(measurementRepositoryProvider),
    credentialsStore: ref.watch(credentialsStoreProvider),
    logger: ref.watch(diagnosticLoggerProvider),
  );
  ref.onDispose(server.stop);
  return server;
});

final lanSyncClientProvider = Provider<LanSyncClient>((ref) {
  return LanSyncClient(
    repository: ref.watch(measurementRepositoryProvider),
    credentialsStore: ref.watch(credentialsStoreProvider),
    logger: ref.watch(diagnosticLoggerProvider),
  );
});

final syncPeersStreamProvider = StreamProvider<List<SyncPeerRecord>>((ref) {
  return ref.watch(measurementRepositoryProvider).watchSyncPeers();
});

final externalHealthGatewayProvider = Provider<ExternalHealthGateway>((ref) {
  if (PlatformRegistry.isAndroid) {
    return HealthConnectGateway(logger: ref.watch(diagnosticLoggerProvider));
  }
  return const NoopHealthGateway();
});

class HealthAutoSyncNotifier extends Notifier<bool> {
  static const _settingKey = 'health_auto_sync_enabled';
  bool _userChanged = false;

  @override
  bool build() {
    _hydrate();
    return false;
  }

  Future<void> _hydrate() async {
    try {
      final raw = await ref
          .read(measurementRepositoryProvider)
          .getSetting(_settingKey);
      if (!_userChanged && raw != null) {
        state = raw == 'true';
      }
    } catch (_) {}
  }

  void setEnabled(bool enabled) {
    _userChanged = true;
    state = enabled;
    unawaited(
      ref
          .read(measurementRepositoryProvider)
          .setSetting(_settingKey, enabled ? 'true' : 'false')
          .catchError((_) {}),
    );
  }
}

final healthAutoSyncEnabledProvider =
    NotifierProvider<HealthAutoSyncNotifier, bool>(HealthAutoSyncNotifier.new);

final analyticsEngineProvider = Provider<AnalyticsEngine>((ref) {
  return const AnalyticsEngine();
});

final comparisonEngineProvider = Provider<ComparisonEngine>((ref) {
  return const ComparisonEngine();
});

final releaseUpdateCheckerProvider = Provider<ReleaseUpdateChecker>((ref) {
  return const ReleaseUpdateChecker();
});

final releaseUpdateInstallerProvider = Provider<ReleaseUpdateInstaller>((ref) {
  return const ReleaseUpdateInstaller();
});

final fullBackupServiceProvider = Provider<FullBackupService>((ref) {
  return FullBackupService(
    database: ref.watch(appDatabaseProvider),
    repository: ref.watch(measurementRepositoryProvider),
    backupService: ref.watch(backupServiceProvider),
  );
});

class DashboardCustomizationState {
  const DashboardCustomizationState({
    this.hiddenMetricIds = const {},
    this.showHeroGoals = true,
  });

  final Set<MetricId> hiddenMetricIds;
  final bool showHeroGoals;

  DashboardCustomizationState copyWith({
    Set<MetricId>? hiddenMetricIds,
    bool? showHeroGoals,
  }) {
    return DashboardCustomizationState(
      hiddenMetricIds: hiddenMetricIds ?? this.hiddenMetricIds,
      showHeroGoals: showHeroGoals ?? this.showHeroGoals,
    );
  }
}

class DashboardCustomizationNotifier
    extends Notifier<DashboardCustomizationState> {
  static const _settingKey = 'dashboard_customization';
  bool _userChanged = false;

  @override
  DashboardCustomizationState build() {
    _hydrate();
    return const DashboardCustomizationState();
  }

  Future<void> _hydrate() async {
    try {
      final raw = await ref
          .read(measurementRepositoryProvider)
          .getSetting(_settingKey);
      if (_userChanged || raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final showGoals = decoded['show_hero_goals'] as bool? ?? true;
      final hiddenNames =
          (decoded['hidden_metrics'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toSet();
      final hiddenIds = MetricId.values
          .where((id) => hiddenNames.contains(id.name))
          .toSet();
      state = DashboardCustomizationState(
        hiddenMetricIds: hiddenIds,
        showHeroGoals: showGoals,
      );
    } catch (_) {}
  }

  void _persist(DashboardCustomizationState next) {
    final payload = jsonEncode({
      'show_hero_goals': next.showHeroGoals,
      'hidden_metrics': next.hiddenMetricIds.map((e) => e.name).toList(),
    });
    unawaited(
      ref
          .read(measurementRepositoryProvider)
          .setSetting(_settingKey, payload)
          .catchError((_) {}),
    );
  }

  void toggleMetric(MetricId id) {
    _userChanged = true;
    final next = Set<MetricId>.from(state.hiddenMetricIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    final updated = state.copyWith(hiddenMetricIds: next);
    state = updated;
    _persist(updated);
  }

  void setShowHeroGoals(bool show) {
    _userChanged = true;
    final updated = state.copyWith(showHeroGoals: show);
    state = updated;
    _persist(updated);
  }

  void resetAll() {
    _userChanged = true;
    const updated = DashboardCustomizationState();
    state = updated;
    _persist(updated);
  }
}

final dashboardCustomizationProvider =
    NotifierProvider<
      DashboardCustomizationNotifier,
      DashboardCustomizationState
    >(DashboardCustomizationNotifier.new);

final bodyCompositionCalculatorProvider = Provider<BodyCompositionCalculator>(
  (ref) => const BodyCompositionCalculator(),
);

final healthyRangeEvaluatorProvider = Provider<HealthyRangeEvaluator>(
  (ref) => const HealthyRangeEvaluator(),
);

class ThemePresetNotifier extends Notifier<AppThemePreset> {
  bool _userChanged = false;

  @override
  AppThemePreset build() {
    _hydrate();
    return AppThemePreset.instrumentS400;
  }

  Future<void> _hydrate() async {
    final savedId = await ref
        .read(credentialsStoreProvider)
        .loadThemePresetId();
    if (!_userChanged && savedId != null && savedId.isNotEmpty) {
      state = AppThemePreset.fromId(savedId);
    }
  }

  Future<void> setPreset(AppThemePreset preset) async {
    _userChanged = true;
    state = preset;
    await ref.read(credentialsStoreProvider).saveThemePresetId(preset.id);
  }
}

final themePresetProvider =
    NotifierProvider<ThemePresetNotifier, AppThemePreset>(
      ThemePresetNotifier.new,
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
  static const _settingKey = 'simulator_enabled';
  bool _userChanged = false;

  @override
  bool build() {
    _hydrate();
    // Por defecto false en Android (BLE real) y en Windows (DesktopNoBleTransport)
    return false;
  }

  Future<void> _hydrate() async {
    try {
      final raw = await ref
          .read(measurementRepositoryProvider)
          .getSetting(_settingKey);
      if (!_userChanged && raw != null) {
        state = raw == 'true';
      }
    } catch (_) {}
  }

  void setEnabled(bool enabled) {
    _userChanged = true;
    state = enabled;
    unawaited(
      ref
          .read(measurementRepositoryProvider)
          .setSetting(_settingKey, enabled ? 'true' : 'false')
          .catchError((_) {}),
    );
  }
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

/// Inicializa el perfil por defecto en SQLite sin inyectar datos simulados
/// automáticamente (los datos demo se cargan solo bajo demanda desde Ajustes).
final appBootstrapProvider = FutureProvider<UserProfile>((ref) async {
  final repo = ref.watch(measurementRepositoryProvider);
  return repo.getOrCreateDefaultProfile();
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
  final showMock = ref.watch(simulatorEnabledProvider);
  final profile = profileAsync.value;
  if (profile == null) {
    return Stream.value(const <Measurement>[]);
  }
  final stream = ref
      .watch(measurementRepositoryProvider)
      .watchActiveMeasurements(profile.uuid);
  if (showMock) {
    return stream;
  }
  return stream.map(
    (list) => list.where((m) => m.captureSource != CaptureSource.mock).toList(),
  );
});

final bodyTapeMeasurementsStreamProvider =
    StreamProvider<List<BodyTapeMeasurement>>((ref) {
      final profile = ref.watch(activeProfileProvider).value;
      if (profile == null) {
        return Stream.value(const <BodyTapeMeasurement>[]);
      }
      return ref
          .watch(measurementRepositoryProvider)
          .watchActiveBodyTapeMeasurements(profile.uuid);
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
