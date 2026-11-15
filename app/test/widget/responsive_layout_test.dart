import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bobkasir/app.dart';
import 'package:bobkasir/core/database/app_database.dart';
import 'package:bobkasir/core/sync/sync_engine.dart';
import 'package:bobkasir/core/theme/bobkasir_theme.dart';
import 'package:bobkasir/features/shared/widgets/app_shell.dart';
import 'package:bobkasir/features/shared/widgets/numpad_kasir.dart';
import 'package:bobkasir/features/shared/widgets/pin_pad_modal.dart';
import 'package:bobkasir/features/shared/widgets/state_views.dart';

void main() {
  Future<void> setViewportSize(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  Widget wrapWithTheme(Widget child, ThemeData theme) {
    return MaterialApp(
      theme: theme,
      home: child,
    );
  }

  void expectMinTapTarget(WidgetTester tester, Finder finder, {String? reason}) {
    expect(finder, findsOneWidget, reason: reason);
    final size = tester.getSize(finder);
    expect(
      size.width,
      greaterThanOrEqualTo(48.0),
      reason:
          '${reason ?? finder.describeMatch(Plurality.one)} width (${size.width}) must be >= 48dp',
    );
    expect(
      size.height,
      greaterThanOrEqualTo(48.0),
      reason:
          '${reason ?? finder.describeMatch(Plurality.one)} height (${size.height}) must be >= 48dp',
    );
  }

  group('AppShell 3-Breakpoint Responsive & Theme Matrix', () {
    final sizes = <({String label, Size size, bool expectBottomNav, bool expectExtendedRail})>[
      (
        label: 'Phone Portrait (412x915)',
        size: const Size(412, 915),
        expectBottomNav: true,
        expectExtendedRail: false,
      ),
      (
        label: 'Small Tablet (768x1024)',
        size: const Size(768, 1024),
        expectBottomNav: false,
        expectExtendedRail: false,
      ),
      (
        label: 'Wide Landscape Tablet (1280x800)',
        size: const Size(1280, 800),
        expectBottomNav: false,
        expectExtendedRail: true,
      ),
    ];

    final themes = <({String label, ThemeMode mode, ThemeData data})>[
      (label: 'Light', mode: ThemeMode.light, data: BobKasirTheme.light()),
      (label: 'Dark', mode: ThemeMode.dark, data: BobKasirTheme.dark()),
    ];

    for (final vp in sizes) {
      for (final th in themes) {
        testWidgets(
          'renders without overflow at ${vp.label} in ${th.label} theme (owner + reservations)',
          (WidgetTester tester) async {
            await setViewportSize(tester, vp.size);

            await tester.pumpWidget(
              wrapWithTheme(
                AppShell(
                  storeName: 'Kedai Kopi Nusantara Jaya',
                  cashierName: 'Linda',
                  role: 'owner',
                  hasOpenShift: true,
                  enableReservations: true,
                  currentDestination: AppDestinationId.pos,
                  onDestinationSelected: (_) {},
                  syncStatus: const SyncStatus(
                    connectivity: true,
                    isSyncing: false,
                    pendingCount: 3,
                    needsApprovalCount: 1,
                  ),
                  isPrinterConnected: true,
                  themeMode: th.mode,
                  onToggleTheme: () {},
                  onSwitchCashierTap: () {},
                  onPrinterTap: () {},
                  onSyncApprovalTap: () {},
                  child: ListView.builder(
                    itemCount: 8,
                    itemBuilder: (context, index) => ListTile(
                      title: Text('Item Menu #$index'),
                      subtitle: const Text('Rp25.000'),
                    ),
                  ),
                ),
                th.data,
              ),
            );

            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.text('Kedai Kopi Nusantara Jaya'), findsOneWidget);
            expect(find.textContaining('BobKasir'), findsWidgets);
            expect(find.textContaining('by BobbyCompany'), findsWidgets);
            expect(find.text('Otorisasi Sinkron'), findsOneWidget);
            expect(find.text('Ganti Kasir (PIN)'), findsOneWidget);

            if (vp.expectBottomNav) {
              expect(find.byType(NavigationBar), findsOneWidget);
              expect(find.byType(NavigationRail), findsNothing);
            } else {
              expect(find.byType(NavigationBar), findsNothing);
              final railFinder = find.byType(NavigationRail);
              expect(railFinder, findsOneWidget);
              final rail = tester.widget<NavigationRail>(railFinder);
              expect(rail.extended, vp.expectExtendedRail);
            }

            expectMinTapTarget(
              tester,
              find.byKey(const Key('shell_switch_cashier_btn')),
              reason: 'Ganti Kasir (PIN) button',
            );
            expectMinTapTarget(
              tester,
              find.byKey(const Key('shell_theme_toggle_btn')),
              reason: 'Theme switcher button',
            );
            expectMinTapTarget(
              tester,
              find.byKey(const Key('shell_printer_chip_btn')),
              reason: 'Printer status chip',
            );
            expectMinTapTarget(
              tester,
              find.byKey(const Key('shell_sync_approval_btn')),
              reason: 'Otorisasi Sinkron button',
            );
          },
        );
      }
    }
  });

  group('AppShell Role & Reservation Navigation Rules', () {
    testWidgets('kasir sees 3 tabs when reservations disabled and 4 when enabled',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(412, 915));

      await tester.pumpWidget(
        wrapWithTheme(
          AppShell(
            storeName: 'Toko Berkah',
            cashierName: 'Siti',
            role: 'kasir',
            hasOpenShift: false,
            enableReservations: false,
            currentDestination: AppDestinationId.pos,
            onDestinationSelected: (_) {},
            syncStatus: const SyncStatus(connectivity: false, pendingCount: 0),
            isPrinterConnected: false,
            themeMode: ThemeMode.light,
            onToggleTheme: () {},
            onSwitchCashierTap: () {},
            child: const Center(child: Text('Body')),
          ),
          BobKasirTheme.light(),
        ),
      );

      final navBarOff = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(navBarOff.destinations.length, 3);
      expect(find.text('Reservasi'), findsNothing);
      expect(find.text('Dashboard'), findsNothing);
      expect(find.text('Produk'), findsNothing);
      expect(find.text('Belum Buka Shift'), findsOneWidget);
      expect(find.text('Printer Belum Terhubung'), findsOneWidget);
      expect(find.text('Otorisasi Sinkron'), findsNothing);

      await tester.pumpWidget(
        wrapWithTheme(
          AppShell(
            storeName: 'Toko Berkah',
            cashierName: 'Siti',
            role: 'kasir',
            hasOpenShift: true,
            enableReservations: true,
            currentDestination: AppDestinationId.pos,
            onDestinationSelected: (_) {},
            syncStatus: const SyncStatus(connectivity: true),
            isPrinterConnected: true,
            themeMode: ThemeMode.light,
            onToggleTheme: () {},
            onSwitchCashierTap: () {},
            child: const Center(child: Text('Body')),
          ),
          BobKasirTheme.light(),
        ),
      );

      final navBarOn = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(navBarOn.destinations.length, 4);
      expect(find.text('Reservasi'), findsOneWidget);
      expect(find.text('Shift Aktif'), findsOneWidget);
      expect(find.text('Printer Terhubung'), findsOneWidget);
    });

    for (final role in ['owner', 'manager']) {
      testWidgets(
          '$role sees 5 tabs when reservations disabled and 6 when enabled',
          (WidgetTester tester) async {
        await setViewportSize(tester, const Size(768, 1024));

        await tester.pumpWidget(
          wrapWithTheme(
            AppShell(
              storeName: 'Kedai Maju',
              cashierName: 'Budi',
              role: role,
              hasOpenShift: true,
              enableReservations: false,
              currentDestination: AppDestinationId.dashboard,
              onDestinationSelected: (_) {},
              syncStatus: const SyncStatus(),
              isPrinterConnected: true,
              themeMode: ThemeMode.light,
              onToggleTheme: () {},
              onSwitchCashierTap: () {},
              child: const Center(child: Text('Body')),
            ),
            BobKasirTheme.light(),
          ),
        );

        final railOff = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(railOff.destinations.length, 5);
        expect(find.text('Reservasi'), findsNothing);
        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Produk'), findsOneWidget);

        await tester.pumpWidget(
          wrapWithTheme(
            AppShell(
              storeName: 'Kedai Maju',
              cashierName: 'Budi',
              role: role,
              hasOpenShift: true,
              enableReservations: true,
              currentDestination: AppDestinationId.reservations,
              onDestinationSelected: (_) {},
              syncStatus: const SyncStatus(),
              isPrinterConnected: true,
              themeMode: ThemeMode.light,
              onToggleTheme: () {},
              onSwitchCashierTap: () {},
              child: const Center(child: Text('Body')),
            ),
            BobKasirTheme.light(),
          ),
        );

        final railOn = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(railOn.destinations.length, 6);
        expect(find.text('Reservasi'), findsOneWidget);
      });
    }

    testWidgets('status bar callbacks fire when tapped', (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));

      var switchedCashier = false;
      var toggledTheme = false;
      var tappedPrinter = false;
      var tappedApproval = false;

      await tester.pumpWidget(
        wrapWithTheme(
          AppShell(
            storeName: 'Warung Rasa',
            cashierName: 'Andi',
            role: 'manager',
            hasOpenShift: true,
            enableReservations: false,
            currentDestination: AppDestinationId.pos,
            onDestinationSelected: (_) {},
            syncStatus: const SyncStatus(
              connectivity: true,
              pendingCount: 2,
              needsApprovalCount: 2,
            ),
            isPrinterConnected: false,
            themeMode: ThemeMode.light,
            onToggleTheme: () => toggledTheme = true,
            onSwitchCashierTap: () => switchedCashier = true,
            onPrinterTap: () => tappedPrinter = true,
            onSyncApprovalTap: () => tappedApproval = true,
            child: const SizedBox.shrink(),
          ),
          BobKasirTheme.light(),
        ),
      );

      await tester.tap(find.byKey(const Key('shell_switch_cashier_btn')));
      await tester.tap(find.byKey(const Key('shell_theme_toggle_btn')));
      await tester.tap(find.byKey(const Key('shell_printer_chip_btn')));
      await tester.tap(find.byKey(const Key('shell_sync_approval_btn')));
      await tester.pump();

      expect(switchedCashier, isTrue);
      expect(toggledTheme, isTrue);
      expect(tappedPrinter, isTrue);
      expect(tappedApproval, isTrue);
    });
  });

  group('NumpadKasir Widget Tests', () {
    testWidgets('quick cash, digits, backspace, clear work and all buttons are >= 48x48',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(412, 915));

      String current = '';
      await tester.pumpWidget(
        wrapWithTheme(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(current, key: const Key('numpad_output')),
                      NumpadKasir(
                        value: current,
                        showQuickCash: true,
                        exactAmount: 68200,
                        onChanged: (next) => setState(() => current = next),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          BobKasirTheme.light(),
        ),
      );

      expect(tester.takeException(), isNull);

      for (final d in ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '00']) {
        expectMinTapTarget(
          tester,
          find.byKey(Key('numpad_key_$d')),
          reason: 'Numpad key $d',
        );
      }
      expectMinTapTarget(
        tester,
        find.byKey(const Key('numpad_backspace')),
        reason: 'Numpad backspace',
      );
      expectMinTapTarget(
        tester,
        find.byKey(const Key('numpad_clear')),
        reason: 'Numpad clear',
      );
      for (final quickLabel in ['Uang Pas', 'Rp20.000', 'Rp50.000', 'Rp100.000']) {
        expectMinTapTarget(
          tester,
          find.widgetWithText(OutlinedButton, quickLabel),
          reason: 'Quick cash $quickLabel',
        );
      }

      await tester.tap(find.byKey(const Key('numpad_key_5')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('numpad_key_00')));
      await tester.pump();
      expect(current, '500');

      await tester.tap(find.byKey(const Key('numpad_backspace')));
      await tester.pump();
      expect(current, '50');

      await tester.tap(find.byKey(const Key('numpad_clear')));
      await tester.pump();
      expect(current, '');

      await tester.tap(find.text('Uang Pas'));
      await tester.pump();
      expect(current, '68200');

      await tester.tap(find.text('Rp20.000'));
      await tester.pump();
      expect(current, '20000');

      await tester.tap(find.text('Rp50.000'));
      await tester.pump();
      expect(current, '50000');

      await tester.tap(find.text('Rp100.000'));
      await tester.pump();
      expect(current, '100000');
    });

    testWidgets('supportsDecimal handles Indonesian comma input accurately',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(412, 915));

      String current = '';
      await tester.pumpWidget(
        wrapWithTheme(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: NumpadKasir(
                    value: current,
                    supportsDecimal: true,
                    showQuickCash: false,
                    onChanged: (next) => setState(() => current = next),
                  ),
                );
              },
            ),
          ),
          BobKasirTheme.dark(),
        ),
      );

      expectMinTapTarget(
        tester,
        find.byKey(const Key('numpad_key_,')),
        reason: 'Decimal comma key',
      );

      await tester.tap(find.byKey(const Key('numpad_key_1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('numpad_key_,')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('numpad_key_5')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('numpad_key_,')));
      await tester.pump();
      expect(current, '1,5');

      await tester.tap(find.byKey(const Key('numpad_backspace')));
      await tester.pump();
      expect(current, '1,');
    });
  });

  group('PinPadModal Widget Tests', () {
    testWidgets('submits entered PIN and renders async error without overflow at 412x915',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(412, 915));

      String? submittedPin;
      var attempts = 0;

      await tester.pumpWidget(
        wrapWithTheme(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    submittedPin = await PinPadModal.show(
                      context,
                      title: 'Otorisasi Supervisor',
                      subtitle: 'Masukkan PIN Manager/Owner untuk menyetujui diskon.',
                      onVerify: (pin) async {
                        attempts++;
                        if (pin == '0123') {
                          return 'PIN supervisor salah. Silakan coba lagi.';
                        }
                        return null;
                      },
                    );
                  },
                  child: const Text('Buka PIN'),
                ),
              ),
            ),
          ),
          BobKasirTheme.light(),
        ),
      );

      await tester.tap(find.text('Buka PIN'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Otorisasi Supervisor'), findsOneWidget);

      // Leading zero must be preserved in PIN mode.
      for (final d in ['0', '1', '2', '3']) {
        await tester.tap(find.byKey(Key('numpad_key_$d')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const Key('pin_pad_confirm_btn')));
      await tester.pumpAndSettle();

      expect(attempts, 1);
      expect(find.text('PIN supervisor salah. Silakan coba lagi.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('numpad_clear')));
      await tester.pump();
      for (final d in ['4', '5', '6', '7']) {
        await tester.tap(find.byKey(Key('numpad_key_$d')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const Key('pin_pad_confirm_btn')));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(submittedPin, '4567');
      expect(tester.takeException(), isNull);
    });
  });

  group('StateViews Widget Tests', () {
    testWidgets('LoadingStateView, EmptyStateView, and ErrorStateView render cleanly',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(412, 915));

      var emptyActionCalled = false;
      var retryCalled = false;

      await tester.pumpWidget(
        wrapWithTheme(
          Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const LoadingStateView(message: 'Memuat katalog produk...'),
                  EmptyStateView(
                    icon: Icons.inventory_2_outlined,
                    title: 'Belum ada produk',
                    message: 'Tambahkan produk pertama agar kasir bisa mulai berjualan.',
                    actionLabel: 'Tambah Produk',
                    onAction: () => emptyActionCalled = true,
                  ),
                  ErrorStateView(
                    message: 'Koneksi ke server gagal.',
                    onRetry: () => retryCalled = true,
                  ),
                ],
              ),
            ),
          ),
          BobKasirTheme.dark(),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Memuat katalog produk...'), findsOneWidget);
      expect(find.text('Belum ada produk'), findsOneWidget);
      expect(find.text('Koneksi ke server gagal.'), findsOneWidget);

      final actionBtn = find.widgetWithText(ElevatedButton, 'Tambah Produk');
      final retryBtn = find.widgetWithText(ElevatedButton, 'Coba Lagi');
      expectMinTapTarget(tester, actionBtn, reason: 'EmptyStateView action button');
      expectMinTapTarget(tester, retryBtn, reason: 'ErrorStateView retry button');

      await tester.tap(actionBtn);
      await tester.tap(retryBtn);
      expect(emptyActionCalled, isTrue);
      expect(retryCalled, isTrue);
    });

    testWidgets(
        'OfflineBanner and ApprovalRequiredBanner wrap cleanly without overflow at width 320 and 1.3x text scale',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(320, 640));

      var syncTapped = false;
      var authorizeTapped = false;

      await tester.pumpWidget(
        wrapWithTheme(
          MediaQuery.withClampedTextScaling(
            minScaleFactor: 1.3,
            maxScaleFactor: 1.3,
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    OfflineBanner(
                      pendingCount: 99999,
                      onSyncTap: () => syncTapped = true,
                    ),
                    const SizedBox(height: 12),
                    const OfflineBanner(pendingCount: 0),
                    const SizedBox(height: 12),
                    ApprovalRequiredBanner(
                      pendingApprovalCount: 99999,
                      onAuthorizeTap: () => authorizeTapped = true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          BobKasirTheme.light(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Perangkat offline. 99999 data menunggu dikirim ke server.'),
        findsOneWidget,
      );
      expect(
        find.text('Perangkat sedang offline. Transaksi tetap berjalan lokal.'),
        findsOneWidget,
      );
      expect(
        find.text('Perlu otorisasi supervisor (99999 antrean sinkron)'),
        findsOneWidget,
      );

      final syncBtn = find.widgetWithText(OutlinedButton, 'Coba Sinkron');
      final authBtn = find.byKey(const Key('shell_sync_approval_btn'));
      expectMinTapTarget(tester, syncBtn, reason: 'OfflineBanner sync button');
      expectMinTapTarget(
        tester,
        authBtn,
        reason: 'ApprovalRequiredBanner authorize button',
      );

      await tester.tap(syncBtn);
      await tester.tap(authBtn);
      await tester.pump();
      expect(syncTapped, isTrue);
      expect(authorizeTapped, isTrue);

      // Verify wide width (>= 460 * 1.3) renders inline Row cleanly without overflow.
      await setViewportSize(tester, const Size(768, 640));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('GoRouter Redirect Guards', () {
    Future<String> pumpWithGuard(
      WidgetTester tester,
      RouterGuardState guard,
      String initialLocation,
    ) async {
      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            ...defaultBobKasirOverrides(),
            routerGuardProvider.overrideWithValue(guard),
            initialRouteLocationProvider.overrideWithValue(initialLocation),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return const BobKasirApp();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      return router.routeInformationProvider.value.uri.path;
    }

    testWidgets('unauthenticated state redirects /pos to /login',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));
      final path = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: false,
          isSubscriptionLocked: true,
        ),
        AppRoutes.pos,
      );
      expect(path, AppRoutes.login);
    });

    testWidgets('kasir attempting /dashboard or /catalog redirects to /pos',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));
      final dashPath = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: true,
          role: 'kasir',
        ),
        AppRoutes.dashboard,
      );
      expect(dashPath, AppRoutes.pos);

      final catPath = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: true,
          role: 'kasir',
        ),
        AppRoutes.catalog,
      );
      expect(catPath, AppRoutes.pos);
    });

    testWidgets('enableReservations false redirects /reservations to /pos',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));
      final blockedPath = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: true,
          role: 'owner',
          enableReservations: false,
        ),
        AppRoutes.reservations,
      );
      expect(blockedPath, AppRoutes.pos);

      final allowedPath = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: true,
          role: 'owner',
          enableReservations: true,
        ),
        AppRoutes.reservations,
      );
      expect(allowedPath, AppRoutes.reservations);
    });

    testWidgets('locked authenticated session redirects /pos to /subscription',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));
      final lockedPath = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: true,
          role: 'owner',
          isSubscriptionLocked: true,
        ),
        AppRoutes.pos,
      );
      expect(lockedPath, AppRoutes.subscription);
    });

    testWidgets(
        'routerGuardProvider stays uninitialized on AsyncLoading holding /splash and recovers on data or error',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));

      final sessionController = StreamController<LocalSession?>();
      addTearDown(sessionController.close);

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            ...defaultBobKasirOverrides(),
            activeSessionStreamProvider
                .overrideWith((ref) => sessionController.stream),
            storeSettingsStreamProvider
                .overrideWithValue(const AsyncData(null)),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return const BobKasirApp();
            },
          ),
        ),
      );
      await tester.pump();

      expect(container.read(routerGuardProvider).isInitialized, isFalse);
      expect(
        container.read(routerProvider).routeInformationProvider.value.uri.path,
        AppRoutes.splash,
      );
      expect(find.byKey(const Key('page_splash')), findsOneWidget);

      sessionController.add(null);
      await tester.pumpAndSettle();

      expect(container.read(routerGuardProvider).isInitialized, isTrue);
      expect(container.read(routerGuardProvider).isAuthenticated, isFalse);
      expect(
        container.read(routerProvider).routeInformationProvider.value.uri.path,
        AppRoutes.login,
      );
      expect(find.byKey(const Key('page_login')), findsOneWidget);

      // Authenticated session emission moves router cleanly into /pos.
      sessionController.add(
        LocalSession(
          id: 'default',
          activeStoreId: 'store-1',
          activeUserId: 'user-1',
          activeDeviceId: 'device-1',
          activeUserRole: 'owner',
          activeUserName: 'Budi',
          activeStoreName: 'Kedai Nusantara',
          subscriptionStatus: 'active',
          lastSyncSeq: 0,
          hppHydrated: false,
          updatedAt: DateTime(2026, 11, 15),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(routerGuardProvider).isInitialized, isTrue);
      expect(container.read(routerGuardProvider).isAuthenticated, isTrue);
      expect(
        container.read(routerProvider).routeInformationProvider.value.uri.path,
        AppRoutes.pos,
      );
    });

    testWidgets(
        'routerGuardProvider initializes on stream error instead of locking /splash',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));

      final sessionController = StreamController<LocalSession?>();
      addTearDown(sessionController.close);

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            ...defaultBobKasirOverrides(),
            activeSessionStreamProvider
                .overrideWith((ref) => sessionController.stream),
            storeSettingsStreamProvider
                .overrideWithValue(const AsyncData(null)),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return const BobKasirApp();
            },
          ),
        ),
      );
      await tester.pump();

      expect(container.read(routerGuardProvider).isInitialized, isFalse);
      expect(
        container.read(routerProvider).routeInformationProvider.value.uri.path,
        AppRoutes.splash,
      );

      sessionController.addError(StateError('sqlite init error'));
      await tester.pumpAndSettle();

      expect(container.read(routerGuardProvider).isInitialized, isTrue);
      expect(container.read(routerGuardProvider).isAuthenticated, isFalse);
      expect(
        container.read(routerProvider).routeInformationProvider.value.uri.path,
        AppRoutes.login,
      );
    });

    testWidgets(
        'subroute prefix guards block /catalog/new and /reservations/res-1 without sibling false matches',
        (WidgetTester tester) async {
      await setViewportSize(tester, const Size(1280, 800));

      final blockedCatalogSubroute = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: true,
          role: 'kasir',
        ),
        '${AppRoutes.catalog}/new',
      );
      expect(blockedCatalogSubroute, AppRoutes.pos);

      final blockedReservationSubroute = await pumpWithGuard(
        tester,
        const RouterGuardState(
          isAuthenticated: true,
          role: 'owner',
          enableReservations: false,
        ),
        '${AppRoutes.reservations}/res-1',
      );
      expect(blockedReservationSubroute, AppRoutes.pos);

      const kasirGuard = RouterGuardState(
        isAuthenticated: true,
        role: 'kasir',
      );
      expect(
        evaluateAppRedirect(
          guard: kasirGuard,
          matchedLocation: '${AppRoutes.catalog}/new',
        ),
        AppRoutes.pos,
      );
      expect(
        evaluateAppRedirect(
          guard: kasirGuard,
          matchedLocation: '${AppRoutes.dashboard}/export',
        ),
        AppRoutes.pos,
      );
      expect(
        evaluateAppRedirect(
          guard: kasirGuard,
          matchedLocation: '/dashboard-foo',
        ),
        isNull,
      );

      const ownerNoResGuard = RouterGuardState(
        isAuthenticated: true,
        role: 'owner',
        enableReservations: false,
      );
      expect(
        evaluateAppRedirect(
          guard: ownerNoResGuard,
          matchedLocation: '${AppRoutes.reservations}/res-1',
        ),
        AppRoutes.pos,
      );
      expect(
        evaluateAppRedirect(
          guard: ownerNoResGuard,
          matchedLocation: '/reservations-summary',
        ),
        isNull,
      );

      const ownerResGuard = RouterGuardState(
        isAuthenticated: true,
        role: 'owner',
        enableReservations: true,
      );
      expect(
        evaluateAppRedirect(
          guard: ownerResGuard,
          matchedLocation: '${AppRoutes.reservations}/res-1',
        ),
        isNull,
      );

      const lockedOwnerGuard = RouterGuardState(
        isAuthenticated: true,
        role: 'owner',
        isSubscriptionLocked: true,
        enableReservations: true,
      );
      expect(
        evaluateAppRedirect(
          guard: lockedOwnerGuard,
          matchedLocation: '${AppRoutes.catalog}/new',
        ),
        AppRoutes.subscription,
      );
      expect(
        evaluateAppRedirect(
          guard: lockedOwnerGuard,
          matchedLocation: '${AppRoutes.reservations}/res-1',
        ),
        AppRoutes.subscription,
      );
      expect(
        evaluateAppRedirect(
          guard: lockedOwnerGuard,
          matchedLocation: '${AppRoutes.orders}/ord-1',
        ),
        isNull,
      );
    });
  });
}
