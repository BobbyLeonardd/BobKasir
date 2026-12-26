import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'core/network/api_error.dart';
import 'core/sync/sync_engine.dart';
import 'core/theme/bobkasir_theme.dart';
import 'features/auth/presentation/accept_invite_screen.dart';
import 'features/auth/presentation/forgot_password_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/onboarding_dialog.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/auth/presentation/switch_cashier_modal.dart';
import 'features/pos/presentation/pos_screen.dart';
import 'features/shared/widgets/app_shell.dart';
import 'features/shared/widgets/pin_pad_modal.dart';
import 'features/subscription/data/subscription_repository.dart';
import 'features/subscription/presentation/qris_checkout_screen.dart';
import 'features/subscription/presentation/subscription_banners.dart';
import 'features/subscription/presentation/subscription_screen.dart';
import 'features/subscription/state/subscription_controller.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String acceptInvite = '/accept-invite';
  static const String forgotPassword = '/forgot-password';
  static const String subscription = '/subscription';
  static const String subscriptionQris = '/subscription/qris';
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
  final subGuard = ref.watch(subscriptionGuardProvider);

  final userId = session?.activeUserId;
  final storeId = session?.activeStoreId;
  final isAuthenticated = userId != null &&
      userId.isNotEmpty &&
      storeId != null &&
      storeId.isNotEmpty;
  final isLocked = isAuthenticated &&
      (session?.subscriptionStatus == 'locked' || subGuard.isLocked);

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
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.acceptInvite,
        builder: (context, state) => const AcceptInviteScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (context, state) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: AppRoutes.subscriptionQris,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is SubscriptionPaymentRecord) {
            return QrisCheckoutScreen(payment: extra);
          }
          return const SubscriptionScreen();
        },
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
            builder: (context, state) => Consumer(
              builder: (_, routeRef, _) =>
                  routeRef.watch(routerGuardProvider).isSubscriptionLocked
                      ? const SubscriptionLockedView()
                      : const PosScreen(),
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

class _AppShellContainer extends ConsumerStatefulWidget {
  final String matchedLocation;
  final Widget child;

  const _AppShellContainer({
    required this.matchedLocation,
    required this.child,
  });

  @override
  ConsumerState<_AppShellContainer> createState() => _AppShellContainerState();
}

class _AppShellContainerState extends ConsumerState<_AppShellContainer> {
  String? _checkedOnboardingStoreId;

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

  void _maybeCheckTrialOnboarding({
    required String? storeId,
    required String storeName,
    required String? subscriptionPlan,
    required String? role,
    required bool isLocked,
  }) {
    if (storeId == null ||
        storeId.isEmpty ||
        isLocked ||
        subscriptionPlan != 'trial' ||
        (role ?? '').toLowerCase() != 'owner') {
      return;
    }
    if (_checkedOnboardingStoreId == storeId) return;
    _checkedOnboardingStoreId = storeId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      OnboardingDialog.showIfUnseen(
        context,
        ref,
        storeId: storeId,
        storeName: storeName,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final guard = ref.watch(routerGuardProvider);
    final session = ref.watch(activeSessionStreamProvider).asData?.value;
    final activeShift = ref.watch(activeShiftStreamProvider).asData?.value;
    final syncStatus = ref.watch(syncStatusProvider);
    final isPrinterConnected = ref.watch(printerConnectedProvider);
    final themeMode = ref.watch(themeModeProvider);

    final storeName = session?.activeStoreName ?? 'Toko BobKasir';
    final cashierName = session?.activeUserName ?? 'Kasir';

    _maybeCheckTrialOnboarding(
      storeId: session?.activeStoreId,
      storeName: storeName,
      subscriptionPlan: session?.subscriptionPlan,
      role: session?.activeUserRole,
      isLocked: guard.isSubscriptionLocked,
    );

    return AppShell(
      storeName: storeName,
      cashierName: cashierName,
      role: guard.role,
      hasOpenShift: activeShift != null,
      enableReservations: guard.enableReservations,
      currentDestination: _destinationForLocation(widget.matchedLocation),
      onDestinationSelected: (dest) {
        final target = kAllAppDestinations.firstWhere((d) => d.id == dest);
        context.go(target.route);
      },
      syncStatus: syncStatus,
      isPrinterConnected: isPrinterConnected,
      themeMode: themeMode,
      onToggleTheme: () => ref.read(themeModeProvider.notifier).toggle(),
      onSwitchCashierTap: () => SwitchCashierModal.show(context, ref),
      onPrinterTap: () => context.go(AppRoutes.settings),
      onShiftTap: () => context.go(AppRoutes.shifts),
      onSyncTap: () => ref.read(syncEngineProvider).syncNow(),
      onSyncApprovalTap: () async {
        final db = ref.read(appDatabaseProvider);
        final rows = await (db.select(db.syncOutbox)
              ..where((s) => s.status.equals('needs_approval'))
              ..orderBy([(s) => OrderingTerm.asc(s.id)])
              ..limit(1))
            .get();
        if (!context.mounted) return;
        if (rows.isEmpty) {
          await ref.read(syncEngineProvider).refreshCounts();
          return;
        }
        final targetRow = rows.first;
        final subtitle = targetRow.approvalAction == 'open_bill_void'
            ? 'Masukkan PIN Manager atau Owner untuk mengesahkan void item Open Bill.'
            : 'Masukkan PIN Manager atau Owner untuk mengesahkan antrean sinkron.';
        await PinPadModal.show(
          context,
          title: 'Otorisasi Sinkron',
          subtitle: subtitle,
          onVerify: (pin) async {
            try {
              await ref
                  .read(syncEngineProvider)
                  .resolveNeedsApproval(targetRow.id, pin);
              return null;
            } on AppApiException catch (e) {
              if (e.isNetworkError) {
                return 'Perlu koneksi internet untuk otorisasi sinkronisasi.';
              }
              return e.message;
            } on Exception catch (e) {
              return e.toString();
            }
          },
        );
      },
      child: Column(
        children: [
          const SubscriptionGraceBanner(),
          if (session != null) const SubscriptionTrialBanner(),
          Expanded(child: widget.child),
        ],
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
