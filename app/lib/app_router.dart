import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'core/sync/sync_engine.dart';
import 'core/theme/bobkasir_theme.dart';
import 'core/theme/receipt_motif.dart';
import 'features/shared/widgets/app_shell.dart';
import 'features/shared/widgets/pin_pad_modal.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String acceptInvite = '/accept-invite';
  static const String forgotPassword = '/forgot-password';
  static const String subscription = '/subscription';
  static const String pos = '/pos';
  static const String orders = '/orders';
  static const String dashboard = '/dashboard';
  static const String catalog = '/catalog';
  static const String reservations = '/reservations';
  static const String settings = '/settings';
  static const String shifts = '/shifts';

  static const Set<String> publicAuthRoutes = {
    splash,
    login,
    register,
    acceptInvite,
    forgotPassword,
  };
}

@immutable
class RouterGuardState {
  final bool isInitialized;
  final bool isAuthenticated;
  final String role;
  final bool isSubscriptionLocked;
  final bool enableReservations;

  const RouterGuardState({
    this.isInitialized = true,
    this.isAuthenticated = false,
    this.role = 'kasir',
    this.isSubscriptionLocked = false,
    this.enableReservations = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RouterGuardState &&
          other.isInitialized == isInitialized &&
          other.isAuthenticated == isAuthenticated &&
          other.role == role &&
          other.isSubscriptionLocked == isSubscriptionLocked &&
          other.enableReservations == enableReservations;

  @override
  int get hashCode => Object.hash(
        isInitialized,
        isAuthenticated,
        role,
        isSubscriptionLocked,
        enableReservations,
      );
}

bool _matchesRoutePrefix(String location, String prefix) {
  return location == prefix || location.startsWith('$prefix/');
}

String? evaluateAppRedirect({
  required RouterGuardState guard,
  required String matchedLocation,
}) {
  if (!guard.isInitialized) {
    return _matchesRoutePrefix(matchedLocation, AppRoutes.splash)
        ? null
        : AppRoutes.splash;
  }

  if (!guard.isAuthenticated) {
    final allowedUnauth = _matchesRoutePrefix(matchedLocation, AppRoutes.login) ||
        _matchesRoutePrefix(matchedLocation, AppRoutes.register) ||
        _matchesRoutePrefix(matchedLocation, AppRoutes.acceptInvite) ||
        _matchesRoutePrefix(matchedLocation, AppRoutes.forgotPassword);
    return allowedUnauth ? null : AppRoutes.login;
  }

  final role = guard.role.trim().toLowerCase();
  final canManageStore = role == 'owner' || role == 'manager';

  if (AppRoutes.publicAuthRoutes
          .any((route) => _matchesRoutePrefix(matchedLocation, route)) ||
      matchedLocation == '/') {
    return guard.isSubscriptionLocked ? AppRoutes.subscription : AppRoutes.pos;
  }

  if (guard.isSubscriptionLocked) {
    final allowedLocked =
        _matchesRoutePrefix(matchedLocation, AppRoutes.subscription) ||
            _matchesRoutePrefix(matchedLocation, AppRoutes.settings) ||
            _matchesRoutePrefix(matchedLocation, AppRoutes.orders) ||
            (_matchesRoutePrefix(matchedLocation, AppRoutes.dashboard) &&
                canManageStore);
    return allowedLocked ? null : AppRoutes.subscription;
  }

  if ((_matchesRoutePrefix(matchedLocation, AppRoutes.dashboard) ||
          _matchesRoutePrefix(matchedLocation, AppRoutes.catalog)) &&
      !canManageStore) {
    return AppRoutes.pos;
  }

  if (_matchesRoutePrefix(matchedLocation, AppRoutes.reservations) &&
      !guard.enableReservations) {
    return AppRoutes.pos;
  }

  return null;
}

final initialRouteLocationProvider = Provider<String>((ref) => AppRoutes.pos);

final routerGuardProvider = Provider<RouterGuardState>((ref) {
  final sessionAsync = ref.watch(activeSessionStreamProvider);
  final session = sessionAsync.asData?.value;
  final settings = ref.watch(storeSettingsStreamProvider).asData?.value;

  final userId = session?.activeUserId;
  final storeId = session?.activeStoreId;
  final isAuthenticated = userId != null &&
      userId.isNotEmpty &&
      storeId != null &&
      storeId.isNotEmpty;
  final isLocked = session?.subscriptionStatus == 'locked';

  return RouterGuardState(
    // Hold /splash only while the initial session query is loading.
    isInitialized: sessionAsync.hasValue || sessionAsync.hasError,
    isAuthenticated: isAuthenticated,
    role: session?.activeUserRole ?? 'kasir',
    isSubscriptionLocked: isLocked,
    enableReservations: settings?.enableReservations ?? false,
  );
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<RouterGuardState>(routerGuardProvider, (prev, next) {
    if (prev != next) {
      refreshNotifier.notify();
    }
  });
  ref.onDispose(refreshNotifier.dispose);

  final initialLocation = ref.watch(initialRouteLocationProvider);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final guard = ref.read(routerGuardProvider);
      return evaluateAppRedirect(
        guard: guard,
        matchedLocation: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const _SplashPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const _LoginPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const _AuthRoutePlaceholderScreen(
          pageKey: Key('page_register'),
          title: 'Daftar Akun Owner',
          description: 'Pendaftaran toko baru dan verifikasi OTP email.',
        ),
      ),
      GoRoute(
        path: AppRoutes.acceptInvite,
        builder: (context, state) => const _AuthRoutePlaceholderScreen(
          pageKey: Key('page_accept_invite'),
          title: 'Aktivasi Undangan Staf',
          description: 'Masukkan OTP undangan serta buat kata sandi dan PIN.',
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const _AuthRoutePlaceholderScreen(
          pageKey: Key('page_forgot_password'),
          title: 'Reset Kata Sandi',
          description: 'Pulihkan akses akun menggunakan kode OTP email.',
        ),
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (context, state) => const _SubscriptionPlaceholderScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => _AppShellContainer(
          matchedLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.pos,
            builder: (context, state) => const _WorkspacePlaceholderScreen(
              pageKey: Key('page_pos'),
              title: 'Kasir',
              description: 'Area transaksi kasir, keranjang struk, dan pembayaran.',
            ),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => const _WorkspacePlaceholderScreen(
              pageKey: Key('page_orders'),
              title: 'Riwayat Pesanan',
              description: 'Daftar transaksi lunas, open bill, dan cetak ulang struk.',
            ),
          ),
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const _WorkspacePlaceholderScreen(
              pageKey: Key('page_dashboard'),
              title: 'Dashboard Penjualan',
              description: 'Ringkasan penjualan bersih, grafik transaksi, dan ekspor laporan.',
            ),
          ),
          GoRoute(
            path: AppRoutes.catalog,
            builder: (context, state) => const _WorkspacePlaceholderScreen(
              pageKey: Key('page_catalog'),
              title: 'Produk & Stok',
              description: 'Kelola kategori, produk, varian, harga modal, dan stok.',
            ),
          ),
          GoRoute(
            path: AppRoutes.reservations,
            builder: (context, state) => const _WorkspacePlaceholderScreen(
              pageKey: Key('page_reservations'),
              title: 'Reservasi Meja',
              description: 'Daftar reservasi tamu, DP, dan check-in ke open bill.',
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const _WorkspacePlaceholderScreen(
              pageKey: Key('page_settings'),
              title: 'Pengaturan Toko',
              description: 'Printer Bluetooth, tampilan struk, mode usaha, dan cadangan offline.',
            ),
          ),
          GoRoute(
            path: AppRoutes.shifts,
            builder: (context, state) => const _WorkspacePlaceholderScreen(
              pageKey: Key('page_shifts'),
              title: 'Shift & Kas Laci',
              description: 'Buka/tutup shift, catatan kas masuk/keluar, dan laporan shift.',
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _AppShellContainer extends ConsumerWidget {
  final String matchedLocation;
  final Widget child;

  const _AppShellContainer({
    required this.matchedLocation,
    required this.child,
  });

  AppDestinationId _destinationForLocation(String location) {
    if (_matchesRoutePrefix(location, AppRoutes.orders)) {
      return AppDestinationId.orders;
    }
    if (_matchesRoutePrefix(location, AppRoutes.dashboard)) {
      return AppDestinationId.dashboard;
    }
    if (_matchesRoutePrefix(location, AppRoutes.catalog)) {
      return AppDestinationId.catalog;
    }
    if (_matchesRoutePrefix(location, AppRoutes.reservations)) {
      return AppDestinationId.reservations;
    }
    if (_matchesRoutePrefix(location, AppRoutes.settings)) {
      return AppDestinationId.settings;
    }
    return AppDestinationId.pos;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guard = ref.watch(routerGuardProvider);
    final session = ref.watch(activeSessionStreamProvider).asData?.value;
    final activeShift = ref.watch(activeShiftStreamProvider).asData?.value;
    final syncStatus = ref.watch(syncStatusProvider);
    final isPrinterConnected = ref.watch(printerConnectedProvider);
    final themeMode = ref.watch(themeModeProvider);

    final storeName = session?.activeStoreName ?? 'Toko BobKasir';
    final cashierName = session?.activeUserName ?? 'Kasir';

    return AppShell(
      storeName: storeName,
      cashierName: cashierName,
      role: guard.role,
      hasOpenShift: activeShift != null,
      enableReservations: guard.enableReservations,
      currentDestination: _destinationForLocation(matchedLocation),
      onDestinationSelected: (dest) {
        final target = kAllAppDestinations.firstWhere((d) => d.id == dest);
        context.go(target.route);
      },
      syncStatus: syncStatus,
      isPrinterConnected: isPrinterConnected,
      themeMode: themeMode,
      onToggleTheme: () => ref.read(themeModeProvider.notifier).toggle(),
      onSwitchCashierTap: () async {
        if (activeShift != null) {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Shift Masih Aktif'),
              content: const Text(
                'Tutup Shift terlebih dahulu sebelum mengganti akun kasir.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Tutup'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.go(AppRoutes.shifts);
                  },
                  child: const Text('Buka Menu Shift'),
                ),
              ],
            ),
          );
          return;
        }
        await PinPadModal.show(
          context,
          title: 'Ganti Kasir (PIN)',
          subtitle: 'Masukkan PIN kasir atau manager yang akan bertugas.',
        );
      },
      onPrinterTap: () => context.go(AppRoutes.settings),
      onShiftTap: () => context.go(AppRoutes.shifts),
      onSyncTap: () => ref.read(syncEngineProvider).syncNow(),
      onSyncApprovalTap: () async {
        await PinPadModal.show(
          context,
          title: 'Otorisasi Sinkron',
          subtitle:
              'Masukkan PIN Manager atau Owner untuk mengesahkan antrean sinkron.',
        );
      },
      child: child,
    );
  }
}

class _SplashPlaceholderScreen extends StatelessWidget {
  const _SplashPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    return Scaffold(
      key: const Key('page_splash'),
      backgroundColor: colors.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'BobKasir',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'by BobbyCompany',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.muted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginPlaceholderScreen extends StatelessWidget {
  const _LoginPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Scaffold(
      key: const Key('page_login'),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: SerratedReceiptCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'BobKasir v0.4',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'by BobbyCompany',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => context.go(AppRoutes.register),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Daftar Toko Baru'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => context.go(AppRoutes.acceptInvite),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Saya Diundang Sebagai Staf'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.forgotPassword),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Lupa Kata Sandi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthRoutePlaceholderScreen extends StatelessWidget {
  final Key pageKey;
  final String title;
  final String description;

  const _AuthRoutePlaceholderScreen({
    required this.pageKey,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Scaffold(
      key: pageKey,
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.muted,
                            ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => context.go(AppRoutes.login),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text('Kembali ke Halaman Masuk'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubscriptionPlaceholderScreen extends ConsumerWidget {
  const _SubscriptionPlaceholderScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final guard = ref.watch(routerGuardProvider);

    return Scaffold(
      key: const Key('page_subscription'),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Langganan BobKasir',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        guard.isSubscriptionLocked
                            ? 'Masa aktif langganan toko berakhir. Perpanjang paket untuk melanjutkan transaksi.'
                            : 'Kelola status paket mingguan atau bulanan toko.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.muted,
                            ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => context.go(AppRoutes.settings),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text('Buka Pengaturan & Ekspor'),
                      ),
                      if (!guard.isSubscriptionLocked) ...[
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => context.go(AppRoutes.pos),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          child: const Text('Kembali ke Kasir'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkspacePlaceholderScreen extends StatelessWidget {
  final Key pageKey;
  final String title;
  final String description;

  const _WorkspacePlaceholderScreen({
    required this.pageKey,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Padding(
      key: pageKey,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.muted,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
