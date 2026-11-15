import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/sync/sync_engine.dart';
import '../../../core/theme/bobkasir_theme.dart';
import 'state_views.dart';

enum AppDestinationId {
  pos,
  orders,
  dashboard,
  catalog,
  reservations,
  settings,
}

class AppNavDestination {
  final AppDestinationId id;
  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const AppNavDestination({
    required this.id,
    required this.route,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

const List<AppNavDestination> kAllAppDestinations = [
  AppNavDestination(
    id: AppDestinationId.pos,
    route: '/pos',
    label: 'Kasir',
    icon: Icons.point_of_sale_outlined,
    selectedIcon: Icons.point_of_sale,
  ),
  AppNavDestination(
    id: AppDestinationId.orders,
    route: '/orders',
    label: 'Riwayat',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
  ),
  AppNavDestination(
    id: AppDestinationId.dashboard,
    route: '/dashboard',
    label: 'Dashboard',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics,
  ),
  AppNavDestination(
    id: AppDestinationId.catalog,
    route: '/catalog',
    label: 'Produk',
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2,
  ),
  AppNavDestination(
    id: AppDestinationId.reservations,
    route: '/reservations',
    label: 'Reservasi',
    icon: Icons.event_seat_outlined,
    selectedIcon: Icons.event_seat,
  ),
  AppNavDestination(
    id: AppDestinationId.settings,
    route: '/settings',
    label: 'Pengaturan',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  ),
];

List<AppNavDestination> buildRoleDestinations({
  required String role,
  required bool enableReservations,
}) {
  final normalized = role.trim().toLowerCase();
  final canManage = normalized == 'owner' || normalized == 'manager';

  return [
    kAllAppDestinations[0], // Kasir
    kAllAppDestinations[1], // Riwayat
    if (canManage) kAllAppDestinations[2], // Dashboard
    if (canManage) kAllAppDestinations[3], // Produk
    if (enableReservations) kAllAppDestinations[4], // Reservasi
    kAllAppDestinations[5], // Pengaturan
  ];
}

String roleDisplayLabel(String role) {
  switch (role.trim().toLowerCase()) {
    case 'owner':
      return 'Owner';
    case 'manager':
      return 'Manager';
    default:
      return 'Kasir';
  }
}

class AppShell extends StatelessWidget {
  static const double compactBreakpoint = 600.0;
  static const double wideBreakpoint = 960.0;

  final String storeName;
  final String cashierName;
  final String role;
  final bool hasOpenShift;
  final bool enableReservations;
  final AppDestinationId currentDestination;
  final ValueChanged<AppDestinationId> onDestinationSelected;
  final SyncStatus syncStatus;
  final bool isPrinterConnected;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onSwitchCashierTap;
  final VoidCallback? onPrinterTap;
  final VoidCallback? onSyncApprovalTap;
  final VoidCallback? onSyncTap;
  final VoidCallback? onShiftTap;
  final Widget child;

  const AppShell({
    super.key,
    required this.storeName,
    required this.cashierName,
    required this.role,
    required this.hasOpenShift,
    required this.enableReservations,
    required this.currentDestination,
    required this.onDestinationSelected,
    required this.syncStatus,
    required this.isPrinterConnected,
    required this.themeMode,
    required this.onToggleTheme,
    required this.onSwitchCashierTap,
    this.onPrinterTap,
    this.onSyncApprovalTap,
    this.onSyncTap,
    this.onShiftTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final destinations = buildRoleDestinations(
      role: role,
      enableReservations: enableReservations,
    );
    final rawIndex = destinations.indexWhere((d) => d.id == currentDestination);
    final safeIndex = rawIndex >= 0 ? rawIndex : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isPhone = width < compactBreakpoint;
        final isWide = width > wideBreakpoint;

        final statusStrip = _GlobalStatusHeader(
          isCompactPhone: isPhone,
          showBrandBadge: !isWide,
          storeName: storeName,
          cashierName: cashierName,
          role: role,
          hasOpenShift: hasOpenShift,
          syncStatus: syncStatus,
          isPrinterConnected: isPrinterConnected,
          themeMode: themeMode,
          onToggleTheme: onToggleTheme,
          onSwitchCashierTap: onSwitchCashierTap,
          onPrinterTap: onPrinterTap,
          onSyncApprovalTap: onSyncApprovalTap,
          onSyncTap: onSyncTap,
          onShiftTap: onShiftTap,
        );

        if (isPhone) {
          return Scaffold(
            backgroundColor: colors.bg,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  statusStrip,
                  Expanded(child: child),
                ],
              ),
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(color: colors.divider, width: 1),
                  ),
                ),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: colors.surface,
                    indicatorColor: colors.surfaceAlt,
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                    iconTheme: WidgetStateProperty.resolveWith((states) {
                      final selected = states.contains(WidgetState.selected);
                      return IconThemeData(
                        color: selected ? colors.text : colors.muted,
                        size: 22,
                      );
                    }),
                    labelTextStyle: WidgetStateProperty.resolveWith((states) {
                      final selected = states.contains(WidgetState.selected);
                      return TextStyle(
                        fontFamily: BobKasirTheme.fontFamily,
                        fontSize: 11,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected ? colors.text : colors.muted,
                      );
                    }),
                  ),
                  child: NavigationBar(
                    selectedIndex: safeIndex,
                    onDestinationSelected: (idx) {
                      onDestinationSelected(destinations[idx].id);
                    },
                    destinations: [
                      for (final dest in destinations)
                        NavigationDestination(
                          icon: Icon(dest.icon),
                          selectedIcon: Icon(dest.selectedIcon),
                          label: dest.label,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: colors.bg,
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ResponsiveNavigationRail(
                  extended: isWide,
                  destinations: destinations,
                  selectedIndex: rawIndex >= 0 ? rawIndex : null,
                  onDestinationSelected: (idx) {
                    onDestinationSelected(destinations[idx].id);
                  },
                ),
                VerticalDivider(width: 1, thickness: 1, color: colors.divider),
                Expanded(
                  child: Column(
                    children: [
                      statusStrip,
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ResponsiveNavigationRail extends StatelessWidget {
  final bool extended;
  final List<AppNavDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const _ResponsiveNavigationRail({
    required this.extended,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Container(
      color: colors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minNeededHeight = destinations.length * 72.0 + 132.0;
          final railHeight = math.max(constraints.maxHeight, minNeededHeight);

          return SingleChildScrollView(
            child: SizedBox(
              height: railHeight,
              child: NavigationRail(
                extended: extended,
                minWidth: 80,
                minExtendedWidth: 208,
                backgroundColor: colors.surface,
                indicatorColor: colors.surfaceAlt,
                indicatorShape: RoundedRectangleBorder(
                  borderRadius: BobKasirRadii.buttonRadius,
                  side: BorderSide(color: colors.border, width: 1),
                ),
                labelType: extended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                selectedIconTheme: IconThemeData(color: colors.text, size: 22),
                unselectedIconTheme:
                    IconThemeData(color: colors.muted, size: 22),
                selectedLabelTextStyle: TextStyle(
                  fontFamily: BobKasirTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
                unselectedLabelTextStyle: TextStyle(
                  fontFamily: BobKasirTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.muted,
                ),
                leading: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: extended ? 12 : 8,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: extended
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.text,
                          borderRadius: BobKasirRadii.buttonRadius,
                        ),
                        child: Text(
                          extended ? 'BobKasir' : 'BK',
                          style: TextStyle(
                            fontFamily: BobKasirTheme.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: colors.surface,
                          ),
                        ),
                      ),
                      if (extended) ...[
                        const SizedBox(height: 6),
                        Text(
                          'by BobbyCompany',
                          style: TextStyle(
                            fontFamily: BobKasirTheme.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                destinations: [
                  for (final dest in destinations)
                    NavigationRailDestination(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      icon: Icon(dest.icon),
                      selectedIcon: Icon(dest.selectedIcon),
                      label: Text(dest.label),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GlobalStatusHeader extends StatelessWidget {
  final bool isCompactPhone;
  final bool showBrandBadge;
  final String storeName;
  final String cashierName;
  final String role;
  final bool hasOpenShift;
  final SyncStatus syncStatus;
  final bool isPrinterConnected;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onSwitchCashierTap;
  final VoidCallback? onPrinterTap;
  final VoidCallback? onSyncApprovalTap;
  final VoidCallback? onSyncTap;
  final VoidCallback? onShiftTap;

  const _GlobalStatusHeader({
    required this.isCompactPhone,
    required this.showBrandBadge,
    required this.storeName,
    required this.cashierName,
    required this.role,
    required this.hasOpenShift,
    required this.syncStatus,
    required this.isPrinterConnected,
    required this.themeMode,
    required this.onToggleTheme,
    required this.onSwitchCashierTap,
    this.onPrinterTap,
    this.onSyncApprovalTap,
    this.onSyncTap,
    this.onShiftTap,
  });

  String _buildSyncText() {
    final pendingSuffix =
        syncStatus.pendingCount > 0 ? ' (${syncStatus.pendingCount} antre)' : '';
    if (syncStatus.isSyncing) {
      return 'Menyinkronkan$pendingSuffix';
    }
    if (syncStatus.connectivity) {
      return 'Online$pendingSuffix';
    }
    return 'Offline$pendingSuffix';
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            Theme.of(context).brightness == Brightness.dark);
    final effectiveStoreName =
        storeName.trim().isEmpty ? 'Toko BobKasir' : storeName.trim();
    final effectiveCashier =
        cashierName.trim().isEmpty ? 'Kasir' : cashierName.trim();
    final roleText = roleDisplayLabel(role);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompactPhone ? 12 : 16,
        vertical: isCompactPhone ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(color: colors.divider, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showBrandBadge) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.text,
                    borderRadius: BobKasirRadii.badgeRadius,
                  ),
                  child: Text(
                    'BobKasir',
                    style: TextStyle(
                      fontFamily: BobKasirTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: colors.surface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      effectiveStoreName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$effectiveCashier ($roleText) - by BobbyCompany',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _HeaderActionButton(
                key: const Key('shell_theme_toggle_btn'),
                colors: colors,
                icon: isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                label: isDark ? 'Terang' : 'Gelap',
                tooltip: isDark ? 'Ganti ke Mode Terang' : 'Ganti ke Mode Gelap',
                onPressed: onToggleTheme,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _StatusChip(
                key: const Key('shell_shift_pill'),
                colors: colors,
                icon: hasOpenShift
                    ? Icons.check_circle_outline
                    : Icons.schedule_outlined,
                label: hasOpenShift ? 'Shift Aktif' : 'Belum Buka Shift',
                borderColor: hasOpenShift ? colors.success : colors.warning,
                iconColor: hasOpenShift ? colors.success : colors.warning,
                onTap: onShiftTap,
              ),
              _StatusChip(
                key: const Key('shell_sync_chip'),
                colors: colors,
                icon: syncStatus.isSyncing
                    ? Icons.sync
                    : syncStatus.connectivity
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_outlined,
                label: _buildSyncText(),
                borderColor:
                    syncStatus.connectivity ? colors.border : colors.danger,
                iconColor:
                    syncStatus.connectivity ? colors.success : colors.danger,
                onTap: onSyncTap,
              ),
              _HeaderActionButton(
                key: const Key('shell_printer_chip_btn'),
                colors: colors,
                icon: isPrinterConnected
                    ? Icons.print_outlined
                    : Icons.print_disabled_outlined,
                label: isPrinterConnected
                    ? 'Printer Terhubung'
                    : 'Printer Belum Terhubung',
                borderColor:
                    isPrinterConnected ? colors.success : colors.border,
                iconColor: isPrinterConnected ? colors.success : colors.muted,
                onPressed: onPrinterTap ?? () {},
              ),
              _HeaderActionButton(
                key: const Key('shell_switch_cashier_btn'),
                colors: colors,
                icon: Icons.badge_outlined,
                label: 'Ganti Kasir (PIN)',
                onPressed: onSwitchCashierTap,
              ),
            ],
          ),
          if (syncStatus.needsApprovalCount > 0) ...[
            const SizedBox(height: 8),
            ApprovalRequiredBanner(
              pendingApprovalCount: syncStatus.needsApprovalCount,
              onAuthorizeTap: onSyncApprovalTap,
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final BobKasirColors colors;
  final IconData icon;
  final String label;
  final String? tooltip;
  final Color? borderColor;
  final Color? iconColor;
  final VoidCallback onPressed;

  const _HeaderActionButton({
    super.key,
    required this.colors,
    required this.icon,
    required this.label,
    this.tooltip,
    this.borderColor,
    this.iconColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        backgroundColor: colors.surface,
        foregroundColor: colors.text,
        side: BorderSide(color: borderColor ?? colors.border, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BobKasirRadii.buttonRadius,
        ),
        textStyle: BobKasirTextStyles.tabular(
          const TextStyle(
            fontFamily: BobKasirTheme.fontFamily,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      icon: Icon(icon, size: 17, color: iconColor ?? colors.text),
      label: Text(label),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

class _StatusChip extends StatelessWidget {
  final BobKasirColors colors;
  final IconData icon;
  final String label;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const _StatusChip({
    super.key,
    required this.colors,
    required this.icon,
    required this.label,
    required this.borderColor,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (onTap != null) {
      return OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          backgroundColor: colors.surfaceAlt,
          foregroundColor: colors.text,
          side: BorderSide(color: borderColor, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BobKasirRadii.badgeRadius,
          ),
          textStyle: BobKasirTextStyles.tabular(
            const TextStyle(
              fontFamily: BobKasirTheme.fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        icon: Icon(icon, size: 17, color: iconColor),
        label: Text(label),
      );
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BobKasirRadii.badgeRadius,
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: BobKasirTextStyles.tabular(
              TextStyle(
                fontFamily: BobKasirTheme.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
