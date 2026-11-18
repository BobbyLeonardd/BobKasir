import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../shared/widgets/pin_pad_modal.dart';
import '../state/auth_controller.dart';

/// Shared tablet cashier switcher enforcing open-shift and online-only guards.
class SwitchCashierModal extends ConsumerStatefulWidget {
  const SwitchCashierModal({super.key});

  /// Runs shift-open guard -> online guard -> staff picker -> PIN modal.
  static Future<bool> show(BuildContext context, WidgetRef ref) async {
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    final hasOpenShift = activeShift != null ||
        await ref.read(authControllerProvider.notifier).hasOpenShiftOnDevice();

    if (!context.mounted) return false;

    if (hasOpenShift) {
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
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Tutup'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                final router = GoRouter.maybeOf(context);
                router?.go(AppRoutes.shifts);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Buka Menu Shift'),
            ),
          ],
        ),
      );
      return false;
    }

    final isOnline =
        await ref.read(authControllerProvider.notifier).checkOnlineForSwitch();
    if (!context.mounted) return false;
    if (!isOnline) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Perlu Koneksi Internet'),
          content: const Text(
            'Hubungkan internet untuk ganti akun kasir. Ganti akun tidak tersedia saat offline.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
      return false;
    }

    final selected = await showDialog<StaffDirectoryData>(
      context: context,
      builder: (_) => const SwitchCashierModal(),
    );
    if (selected == null || !context.mounted) return false;

    final verifiedPin = await PinPadModal.show(
      context,
      title: 'Ganti Kasir (PIN)',
      subtitle: 'Masukkan PIN untuk ${selected.name} (${selected.role.toUpperCase()})',
      onVerify: (pin) => ref.read(authControllerProvider.notifier).switchCashierPin(
            targetUserId: selected.id,
            pin: pin,
          ),
    );
    return verifiedPin != null;
  }

  @override
  ConsumerState<SwitchCashierModal> createState() => _SwitchCashierModalState();
}

class _SwitchCashierModalState extends ConsumerState<SwitchCashierModal> {
  bool _loadingRemote = false;
  String? _remoteError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureStaffLoaded());
  }

  Future<void> _ensureStaffLoaded() async {
    if (!mounted) return;
    if (!ref.read(connectivityStatusProvider)) return;
    await _refreshStaff();
  }

  Future<void> _refreshStaff() async {
    setState(() {
      _loadingRemote = true;
      _remoteError = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).fetchStaffPinDirectory();
    } catch (_) {
      if (mounted) {
        setState(() {
          _remoteError = 'Gagal memuat daftar staf dari server.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loadingRemote = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final staffAsync = ref.watch(staffDirectoryStreamProvider);
    final session = ref.watch(activeSessionStreamProvider).asData?.value;
    final activeStaff = (staffAsync.asData?.value ?? const <StaffDirectoryData>[])
        .where((s) => s.status == 'active')
        .toList();

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BobKasirRadii.cardRadius,
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pilih Akun Staf',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Muat ulang staf',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: _loadingRemote ? null : _refreshStaff,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              Text(
                'Pilih kasir, manager, atau owner yang akan bertugas lalu masukkan PIN.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.muted,
                    ),
              ),
              const SizedBox(height: 12),
              if (_remoteError != null) ...[
                Text(
                  _remoteError!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.danger,
                      ),
                ),
                const SizedBox(height: 8),
              ],
              if (_loadingRemote && activeStaff.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (activeStaff.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Text(
                        'Belum ada staf aktif dengan PIN.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.muted,
                            ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _refreshStaff,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text('Muat Ulang Daftar Staf'),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: activeStaff.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final member = activeStaff[idx];
                      final isCurrent = member.id == session?.activeUserId;
                      return Material(
                        color: colors.surfaceAlt,
                        borderRadius: BobKasirRadii.buttonRadius,
                        child: InkWell(
                          key: Key('switch_staff_item_${member.id}'),
                          borderRadius: BobKasirRadii.buttonRadius,
                          onTap: () => Navigator.of(context).pop(member),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 56),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BobKasirRadii.buttonRadius,
                              border: Border.all(
                                color: isCurrent ? colors.accent : colors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        member.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: colors.text,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        member.role.toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(color: colors.muted),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isCurrent)
                                  Text(
                                    'Aktif',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: colors.accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: colors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
