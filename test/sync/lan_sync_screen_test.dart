import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/sync/sync_models.dart';
import 'package:scale_s400_local/features/shared/providers.dart';
import 'package:scale_s400_local/features/sync/lan_sync_screen.dart';

void main() {
  testWidgets(
    'LanSyncScreen renders paired device name horizontally on narrow phone width',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final peer = SyncPeerRecord(
        peerDeviceId: 'pc-01',
        displayName: 'Windows-PC-Casa',
        lastKnownIp: '192.168.1.42',
        port: 41401,
        pairedAtUtc: DateTime.utc(2026, 12, 21),
        lastSyncCursorUtc: DateTime.utc(2026, 12, 21, 1, 30),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            syncPeersStreamProvider.overrideWith((ref) => Stream.value([peer])),
          ],
          child: const MaterialApp(home: LanSyncScreen()),
        ),
      );

      await tester.pumpAndSettle();

      final nameFinder = find.text('Windows-PC-Casa');
      expect(nameFinder, findsOneWidget);
      expect(find.text('Sincronizar'), findsOneWidget);

      final nameSize = tester.getSize(nameFinder);
      expect(
        nameSize.width,
        greaterThan(120),
        reason: 'El nombre del dispositivo no debe comprimirse en vertical',
      );
      expect(
        nameSize.height,
        lessThan(48),
        reason: 'El nombre debe mostrarse en horizontal (1-2 líneas máximo)',
      );
    },
  );
}
