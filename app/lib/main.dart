import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/database/app_database.dart';
import 'core/database/session_secure_store.dart';
import 'core/network/socket_service.dart';
import 'core/platform/device_info_port.dart';
import 'core/platform/push_notif_port.dart';
import 'core/sync/sync_engine.dart';

export 'app.dart' show BobKasirApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnv();
  final db = AppDatabase();
  final secureStore = SessionSecureStore();
  final deviceInfo = PersistentDeviceInfoPort(
    db: db,
    secureStorage: secureStore,
  );
  await deviceInfo.getDeviceIdentity();

  final pushNotifPort = FirebasePushNotifPort();
  await pushNotifPort.tryInit();

  final socketService = DefaultSocketService(appConfig: config);

  final container = ProviderContainer(
    overrides: [
      ...defaultBobKasirOverrides(),
      appConfigProvider.overrideWithValue(config),
      appDatabaseProvider.overrideWith((ref) {
        ref.onDispose(() {
          unawaited(db.close());
        });
        return db;
      }),
      sessionSecureStoreProvider.overrideWithValue(secureStore),
      deviceInfoPortProvider.overrideWithValue(deviceInfo),
      pushNotifPortProvider.overrideWith((ref) {
        ref.onDispose(() {
          unawaited(pushNotifPort.dispose());
        });
        return pushNotifPort;
      }),
      socketServiceProvider.overrideWith((ref) {
        ref.onDispose(socketService.dispose);
        return socketService;
      }),
    ],
  );

  await container.read(themeModeProvider.notifier).hydrateFromDb(db);
  unawaited(container.read(syncEngineProvider).refreshCounts());

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BobKasirApp(),
    ),
  );
}
