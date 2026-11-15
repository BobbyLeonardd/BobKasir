import 'package:flutter/material.dart';

import '../../../core/theme/bobkasir_theme.dart';
import 'numpad_kasir.dart';

class PinPadModal extends StatefulWidget {
  final String title;
  final String? subtitle;
  final int minLength;
  final int maxLength;
  final String confirmLabel;
  final String cancelLabel;
  final String? initialError;
  final Future<String?> Function(String pin)? onVerify;

  const PinPadModal({
    super.key,
    this.title = 'Masukkan PIN',
    this.subtitle,
    this.minLength = 4,
    this.maxLength = 6,
    this.confirmLabel = 'Konfirmasi',
    this.cancelLabel = 'Batal',
    this.initialError,
    this.onVerify,
  });

  static Future<String?> show(
    BuildContext context, {
    String title = 'Masukkan PIN',
    String? subtitle,
    int minLength = 4,
    int maxLength = 6,
    String confirmLabel = 'Konfirmasi',
    String cancelLabel = 'Batal',
    String? initialError,
    Future<String?> Function(String pin)? onVerify,
    bool barrierDismissible = true,
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => PinPadModal(
        title: title,
        subtitle: subtitle,
        minLength: minLength,
        maxLength: maxLength,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        initialError: initialError,
        onVerify: onVerify,
      ),
    );
  }

  @override
  State<PinPadModal> createState() => _PinPadModalState();
}

class _PinPadModalState extends State<PinPadModal> {
  String _pin = '';
  String? _errorText;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _errorText = widget.initialError;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (_pin.length < widget.minLength) {
      setState(() {
        _errorText = 'PIN minimal ${widget.minLength} digit.';
      });
      return;
    }

    if (widget.onVerify == null) {
      Navigator.of(context).pop(_pin);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      final error = await widget.onVerify!(_pin);
      if (!mounted) return;
      if (error == null || error.trim().isEmpty) {
        Navigator.of(context).pop(_pin);
      } else {
        setState(() {
          _isSubmitting = false;
          _errorText = error;
        });
      }
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    final canConfirm = _pin.length >= widget.minLength && !_isSubmitting;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BobKasirRadii.cardRadius,
        side: BorderSide(color: colors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.lock_outline, size: 22, color: colors.text),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    key: const Key('pin_pad_close_btn'),
                    tooltip: 'Tutup',
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(null),
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (widget.subtitle != null &&
                  widget.subtitle!.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  widget.subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.muted,
                      ),
                ),
              ],
              const SizedBox(height: 16),
              Semantics(
                label: '${_pin.length} dari ${widget.maxLength} digit PIN terisi',
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceAlt,
                    borderRadius: BobKasirRadii.inputRadius,
                    border: Border.all(
                      color: _errorText != null ? colors.danger : colors.border,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.maxLength; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < _pin.length
                                ? colors.accent
                                : colors.surface,
                            border: Border.all(
                              color: i < _pin.length
                                  ? colors.accent
                                  : colors.border,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('pin_pad_error_box'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceAlt,
                    borderRadius: BobKasirRadii.buttonRadius,
                    border: Border.all(color: colors.danger, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 18,
                        color: colors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorText!,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              NumpadKasir(
                value: _pin,
                supportsDecimal: false,
                showQuickCash: false,
                showDoubleZero: false,
                allowLeadingZeros: true,
                maxLength: widget.maxLength,
                enabled: !_isSubmitting,
                onChanged: (next) {
                  setState(() {
                    _pin = next;
                    if (_errorText != null) _errorText = null;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('pin_pad_cancel_btn'),
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(null),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(widget.cancelLabel),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('pin_pad_confirm_btn'),
                      onPressed: canConfirm ? _submit : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: _isSubmitting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onAccent,
                              ),
                            )
                          : Text(widget.confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
