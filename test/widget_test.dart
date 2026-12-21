import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/core/security/secure_credentials_store.dart';
import 'package:scale_s400_local/data/db/app_database.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';
import 'package:scale_s400_local/domain/transport/mock_scale_transport.dart';
import 'package:scale_s400_local/features/shared/providers.dart';
import 'package:scale_s400_local/main.dart';

void main() {
  testWidgets('ScaleS400App renders dashboard and navigation cleanly', (
    tester,
  ) async {
    final profile = UserProfile(
      uuid: 'u-widget',
      name: 'Widget Tester',
      sex: Sex.male,
      birthDate: DateTime.utc(1992, 6, 15),
      heightCm: 178,
      targetWeightKg: 75.0,
      targetFatPercent: 16.0,
      updatedAtUtc: DateTime.utc(2026, 12, 20),
    );
    final mock = MockScaleTransport();
    final measurements = mock.generate12MonthHistory(
      profile: profile,
      endUtc: DateTime.utc(2026, 12, 20),
    );
    final testDb = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) {
            ref.onDispose(testDb.close);
            return testDb;
          }),
          scaleTransportProvider.overrideWith((ref) {
            ref.onDispose(mock.dispose);
            return mock;
          }),
          credentialsStoreProvider.overrideWithValue(
            InMemoryCredentialsStore(),
          ),
          activeProfileProvider.overrideWith((ref) => Stream.value(profile)),
          measurementsStreamProvider.overrideWith(
            (ref) => Stream.value(measurements),
          ),
          bodyTapeMeasurementsStreamProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: const ScaleS400App(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Hoy'), findsWidgets);
    expect(find.text('Gráficas'), findsWidgets);
    expect(find.text('Historial'), findsWidgets);
    expect(find.text('Ajustes'), findsWidgets);
    expect(find.textContaining('Tendencia SMA 7d'), findsOneWidget);
  });
}
