import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart'
    show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app_router.dart';
import 'core/config/app_config.dart';
import 'core/database/app_database.dart';
import 'core/database/session_secure_store.dart';
import 'core/network/api_client.dart';
import 'core/network/socket_service.dart';
import 'core/platform/device_info_port.dart';
import 'core/platform/printer_service.dart';
import 'core/sync/sync_engine.dart';
import 'core/theme/bobkasir_theme.dart';

export 'app_router.dart'
    show
        AppRoutes,
        RouterGuardState,
        evaluateAppRedirect,
        initialRouteLocationProvider,
        routerGuardProvider,
        routerProvider;

bool get _isFlutterTest => Platform.environment.containsKey('FLUTTER_TEST');

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnv());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  if (_isFlutterTest) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }
  final db = _isFlutterTest
      ? AppDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        )
      : AppDatabase();
  ref.onDispose(() {
    unawaited(db.close());
  });
  return db;
});

final sessionSecureStoreProvider = Provider<SecureTokenStorage>((ref) {
  if (_isFlutterTest) {
    return InMemorySecureTokenStorage();
  }
  return SessionSecureStore();
});

final socketServiceProvider = Provider<SocketService>((ref) {
  final config = ref.watch(appConfigProvider);
  final service = DefaultSocketService(appConfig: config);
  ref.onDispose(service.dispose);
  return service;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokenStorage = ref.watch(sessionSecureStoreProvider);
  final deviceInfo = ref.watch(deviceInfoPortProvider);
  return DioApiClient(
    appConfig: config,
    tokenStorage: tokenStorage,
    deviceFingerprintProvider: () => deviceInfo.cachedFingerprint,
    onSessionRevoked: () {
      unawaited(ref.read(appDatabaseProvider).clearAllStoreTables());
      ref.read(socketServiceProvider).disconnect();
    },
  );
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const String prefKey = 'theme_mode';

  @override
  ThemeMode build() => ThemeMode.light;

  Future<void> hydrateFromDb(AppDatabase db) async {
    try {
      final raw = await db.getPref(prefKey);
      if (raw == 'dark' || raw == '"dark"') {
        state = ThemeMode.dark;
      } else if (raw == 'light' || raw == '"light"') {
        state = ThemeMode.light;
      }
    } on Exception {
      // Fall back to default light theme if preference lookup fails.
    }
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    if (!_isFlutterTest) {
      final db = ref.read(appDatabaseProvider);
      unawaited(
        db.setPref(prefKey, mode == ThemeMode.dark ? 'dark' : 'light'),
      );
    }
  }

  void toggle() {
    setThemeMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class PrinterConnectedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setConnected(bool connected) {
    state = connected;
  }

  Future<void> refresh() async {
    final connected = await ref.read(printerServiceProvider).isConnected();
    state = connected;
  }
}

final printerConnectedProvider =
    NotifierProvider<PrinterConnectedNotifier, bool>(
  PrinterConnectedNotifier.new,
);

final activeSessionStreamProvider = StreamProvider<LocalSession?>((ref) {
  return ref.watch(appDatabaseProvider).watchActiveSession();
});

final storeSettingsStreamProvider =
    StreamProvider<StoreSettingsLocalData?>((ref) {
  return ref.watch(appDatabaseProvider).watchStoreSettings();
});

final activeShiftStreamProvider = StreamProvider<Shift?>((ref) {
  final session = ref.watch(activeSessionStreamProvider).asData?.value;
  final deviceId = session?.activeDeviceId;
  if (deviceId == null || deviceId.isEmpty) {
    return Stream<Shift?>.value(null);
  }
  return ref.watch(appDatabaseProvider).watchActiveShiftForDevice(deviceId);
});

List<Override> defaultBobKasirOverrides() {
  return [
    deviceInfoPortProvider.overrideWith((ref) {
      return PersistentDeviceInfoPort(
        db: ref.watch(appDatabaseProvider),
        secureStorage: ref.watch(sessionSecureStoreProvider),
      );
    }),
    syncEngineProvider.overrideWith((ref) {
      final engine = SyncEngine(
        db: ref.watch(appDatabaseProvider),
        apiClient: ref.watch(apiClientProvider),
        appConfig: ref.watch(appConfigProvider),
      );
      ref.onDispose(engine.dispose);
      return engine;
    }),
  ];
}

class BobKasirApp extends StatelessWidget {
  final List<Override> overrides;

  const BobKasirApp({
    super.key,
    this.overrides = const [],
  });

  @override
  Widget build(BuildContext context) {
    final hasParentScope =
        context.findAncestorWidgetOfExactType<ProviderScope>() != null ||
            context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
                null;

    if (hasParentScope && overrides.isEmpty) {
      return const _BobKasirRouterApp();
    }

    return ProviderScope(
      overrides: [
        ...defaultBobKasirOverrides(),
        ...overrides,
      ],
      child: const _BobKasirRouterApp(),
    );
  }
}

class _BobKasirRouterApp extends ConsumerWidget {
  const _BobKasirRouterApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'BobKasir',
      debugShowCheckedModeBanner: false,
      theme: BobKasirTheme.light(),
      darkTheme: BobKasirTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
