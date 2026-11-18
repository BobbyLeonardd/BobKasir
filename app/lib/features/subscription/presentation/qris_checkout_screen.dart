import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/theme/receipt_motif.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/timezone.dart';
import '../../shared/widgets/state_views.dart';
import '../data/subscription_repository.dart';
import '../state/subscription_controller.dart';

class QrisCheckoutScreen extends ConsumerStatefulWidget {
  final SubscriptionPaymentRecord payment;

  const QrisCheckoutScreen({
    super.key,
    required this.payment,
  });

  @override
  ConsumerState<QrisCheckoutScreen> createState() => _QrisCheckoutScreenState();
}

class _QrisCheckoutScreenState extends ConsumerState<QrisCheckoutScreen> {
  late SubscriptionPaymentRecord _payment;
  Timer? _countdownTimer;
  StreamSubscription<dynamic>? _socketSub;
  Duration _remaining = Duration.zero;
  bool _isPaid = false;
  String? _statusNotice;

  @override
  void initState() {
    super.initState();
    _payment = widget.payment;
    _isPaid = _payment.isPaid;
    _syncRemaining();
    _startTimer();
    _socketSub = ref.read(socketServiceProvider).events.listen((event) {
      if (event.event == 'subscription:updated' && mounted && !_isPaid) {
        final data = event.data;
        final eventInvoice =
            data is Map ? data['invoiceNumber']?.toString() : null;
        if (eventInvoice != null && eventInvoice == _payment.invoiceNumber) {
          _countdownTimer?.cancel();
          setState(() {
            _isPaid = true;
            _statusNotice = null;
          });
          unawaited(
            ref.read(subscriptionControllerProvider.notifier).refreshStatus(),
          );
        } else {
          unawaited(_checkPaymentStatus());
        }
      }
    });
  }

  @override
  void dispose() {
    _socketSub?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _syncRemaining() {
    final nowUtc = ref.read(subscriptionClockProvider)().toUtc();
    final diff = _payment.expiresAt.toUtc().difference(nowUtc);
    _remaining = diff.isNegative ? Duration.zero : diff;
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    if (_isPaid || _remaining <= Duration.zero) return;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _syncRemaining();
      setState(() {});
      if (_remaining <= Duration.zero) {
        timer.cancel();
      }
    });
  }

  String _formatCountdown(Duration d) {
    final totalSeconds = d.inSeconds < 0 ? 0 : d.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mm:$ss';
    }
    return '$mm:$ss';
  }

  Future<void> _checkPaymentStatus() async {
    setState(() => _statusNotice = null);
    final matched = await ref
        .read(subscriptionControllerProvider.notifier)
        .verifyInvoiceStatus(
          paymentId: _payment.id,
          invoiceNumber: _payment.invoiceNumber,
        );
    if (!mounted) return;
    if (matched != null && matched.isPaid) {
      _countdownTimer?.cancel();
      setState(() {
        _payment = matched;
        _isPaid = true;
        _statusNotice = null;
      });
      return;
    }
    final errorMsg = ref.read(subscriptionControllerProvider).errorMessage;
    if (errorMsg == null) {
      setState(() {
        if (matched != null) {
          _payment = matched;
        }
        _isPaid = false;
        _statusNotice =
            'Pembayaran untuk invoice ini masih menunggu konfirmasi.';
      });
    }
  }

  Future<void> _regenerateQr() async {
    final nextPayment = await ref
        .read(subscriptionControllerProvider.notifier)
        .startCheckout(_payment.plan);
    if (!mounted || nextPayment == null) return;
    setState(() {
      _payment = nextPayment;
      _isPaid = nextPayment.isPaid;
      _statusNotice = null;
    });
    _syncRemaining();
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final subUiState = ref.watch(subscriptionControllerProvider);
    final settings = ref.watch(storeSettingsStreamProvider).asData?.value;
    final storeTimezone = settings?.timezone ?? 'Asia/Jakarta';
    final tzLabel = timezoneShortLabel(storeTimezone);
    final paidNow = _isPaid || _payment.isPaid;
    final isExpired = !paidNow && _remaining <= Duration.zero;
    final expiresLocal = toStoreLocalDate(_payment.expiresAt, storeTimezone);

    return Scaffold(
      key: const Key('page_qris_checkout'),
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Pembayaran DOKU QRIS'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SerratedReceiptCard(
                showFooter: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Merchant: BobKasir',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Invoice ${_payment.invoiceNumber}',
                      textAlign: TextAlign.center,
                      style: BobKasirTextStyles.tabular(
                        theme.textTheme.bodySmall?.copyWith(color: colors.muted),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Divider(color: colors.divider, height: 1),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _payment.plan == 'weekly'
                                ? 'Paket Mingguan (7 hari)'
                                : 'Paket Bulanan (30 hari)',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(_payment.amount),
                          style: BobKasirTextStyles.tabular(
                            theme.textTheme.titleLarge?.copyWith(
                              color: colors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (paidNow) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BobKasirRadii.cardRadius,
                          border: Border.all(color: colors.success, width: 1.4),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 40,
                              color: colors.success,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Pembayaran Berhasil',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.success,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Paket toko Anda telah aktif dan siap digunakan.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop(true);
                          } else {
                            GoRouter.maybeOf(context)?.go(AppRoutes.subscription);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text('Selesai'),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BobKasirRadii.buttonRadius,
                          border: Border.all(
                            color: isExpired ? colors.danger : colors.warning,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                isExpired
                                    ? 'Kode QR kedaluwarsa'
                                    : 'Batas waktu bayar',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isExpired ? colors.danger : colors.text,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatCountdown(_remaining),
                              key: const Key('qris_countdown_text'),
                              style: BobKasirTextStyles.tabular(
                                theme.textTheme.titleMedium?.copyWith(
                                  color: isExpired ? colors.danger : colors.accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_payment.qrisString.trim().isEmpty)
                        ErrorStateView(
                          message: 'Data QRIS tidak tersedia pada invoice ini.',
                          onRetry: _regenerateQr,
                        )
                      else if (!isExpired)
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BobKasirRadii.cardRadius,
                              border: Border.all(color: colors.border),
                            ),
                            child: QrImageView(
                              data: _payment.qrisString,
                              version: QrVersions.auto,
                              size: 220,
                              backgroundColor: Colors.white,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Color(0xFF1C1510),
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Color(0xFF1C1510),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        'Pindai QRIS menggunakan mobile banking atau e-wallet. Berlaku sampai ${expiresLocal.hour.toString().padLeft(2, '0')}:${expiresLocal.minute.toString().padLeft(2, '0')} $tzLabel.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      if (_statusNotice != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceAlt,
                            borderRadius: BobKasirRadii.buttonRadius,
                            border: Border.all(color: colors.warning),
                          ),
                          child: Text(
                            _statusNotice!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (subUiState.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          subUiState.errorMessage!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (!isExpired)
                        ElevatedButton.icon(
                          key: const Key('qris_check_status_btn'),
                          onPressed: subUiState.isCheckingStatus
                              ? null
                              : _checkPaymentStatus,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          icon: subUiState.isCheckingStatus
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.onAccent,
                                  ),
                                )
                              : const Icon(Icons.sync_rounded),
                          label: const Text('Cek Status Pembayaran'),
                        )
                      else
                        ElevatedButton.icon(
                          key: const Key('qris_regenerate_btn'),
                          onPressed:
                              subUiState.isLoading ? null : _regenerateQr,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          icon: const Icon(Icons.qr_code_2_rounded),
                          label: const Text('Buat QR Baru'),
                        ),
                    ],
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
