import 'package:flutter/material.dart';

import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/utils/money.dart';

class NumpadKasir extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmit;
  final String submitLabel;
  final bool supportsDecimal;
  final bool showQuickCash;
  final int? exactAmount;
  final VoidCallback? onExactAmountTap;
  final List<int> quickCashAmounts;
  final ValueChanged<int>? onQuickCashSelected;
  final bool showDoubleZero;
  final bool allowLeadingZeros;
  final int maxLength;
  final int maxDecimalPlaces;
  final bool enabled;

  const NumpadKasir({
    super.key,
    required this.value,
    required this.onChanged,
    this.onSubmit,
    this.submitLabel = 'OK',
    this.supportsDecimal = false,
    this.showQuickCash = false,
    this.exactAmount,
    this.onExactAmountTap,
    this.quickCashAmounts = const [20000, 50000, 100000],
    this.onQuickCashSelected,
    this.showDoubleZero = true,
    this.allowLeadingZeros = false,
    this.maxLength = 12,
    this.maxDecimalPlaces = 3,
    this.enabled = true,
  });

  static String formatInputDisplay(
    String raw, {
    bool supportsDecimal = false,
  }) {
    if (raw.isEmpty) {
      return supportsDecimal ? '0' : formatRupiah(0);
    }
    if (!supportsDecimal) {
      final parsed = int.tryParse(raw) ?? 0;
      return formatRupiah(parsed);
    }
    final parts = raw.split(',');
    final intVal = int.tryParse(parts[0]) ?? 0;
    final formattedInt = formatRupiah(intVal, withPrefix: false);
    if (parts.length == 1) {
      return formattedInt;
    }
    return '$formattedInt,${parts[1]}';
  }

  String _applyInput(String key) {
    if (supportsDecimal) {
      if (key == ',') {
        if (value.contains(',')) return value;
        if (value.isEmpty) {
          return maxLength >= 2 ? '0,' : value;
        }
        if (value.length + 1 > maxLength) return value;
        return '$value,';
      }
      if (value.contains(',')) {
        final decimals = value.split(',')[1];
        if (decimals.length >= maxDecimalPlaces) return value;
      }
      if (value == '0') {
        return key == '0' ? '0' : key;
      }
      if (value.length + key.length > maxLength) return value;
      return '$value$key';
    }

    if (allowLeadingZeros) {
      if (value.length + key.length > maxLength) return value;
      return '$value$key';
    }

    if (value.isEmpty || value == '0') {
      if (key == '0' || key == '00') {
        return '0';
      }
      return key;
    }

    if (value.length + key.length > maxLength) return value;
    return '$value$key';
  }

  void _handleKeyTap(String key) {
    if (!enabled) return;
    onChanged(_applyInput(key));
  }

  void _handleBackspace() {
    if (!enabled || value.isEmpty) return;
    onChanged(value.substring(0, value.length - 1));
  }

  void _handleClear() {
    if (!enabled) return;
    onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    final hasSeparateClearSlot = supportsDecimal || showDoubleZero;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showQuickCash) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickCashChip(
                key: const Key('numpad_quick_exact'),
                label: 'Uang Pas',
                colors: colors,
                enabled: enabled,
                onPressed: () {
                  if (onExactAmountTap != null) {
                    onExactAmountTap!();
                  }
                  if (exactAmount != null) {
                    onQuickCashSelected?.call(exactAmount!);
                    onChanged(exactAmount.toString());
                  }
                },
              ),
              for (final amount in quickCashAmounts)
                _QuickCashChip(
                  key: Key('numpad_quick_$amount'),
                  label: formatRupiah(amount),
                  colors: colors,
                  enabled: enabled,
                  onPressed: () {
                    onQuickCashSelected?.call(amount);
                    onChanged(amount.toString());
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        _buildDigitRow(context, colors, const ['7', '8', '9']),
        const SizedBox(height: 8),
        _buildDigitRow(context, colors, const ['4', '5', '6']),
        const SizedBox(height: 8),
        _buildDigitRow(context, colors, const ['1', '2', '3']),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: supportsDecimal
                  ? _NumpadKeyButton(
                      key: const Key('numpad_key_,'),
                      label: ',',
                      colors: colors,
                      enabled: enabled,
                      onPressed: () => _handleKeyTap(','),
                    )
                  : showDoubleZero
                      ? _NumpadKeyButton(
                          key: const Key('numpad_key_00'),
                          label: '00',
                          colors: colors,
                          enabled: enabled,
                          onPressed: () => _handleKeyTap('00'),
                        )
                      : _NumpadActionButton(
                          key: const Key('numpad_clear'),
                          label: 'Hapus',
                          colors: colors,
                          enabled: enabled,
                          onPressed: _handleClear,
                        ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _NumpadKeyButton(
                key: const Key('numpad_key_0'),
                label: '0',
                colors: colors,
                enabled: enabled,
                onPressed: () => _handleKeyTap('0'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _NumpadBackspaceButton(
                key: const Key('numpad_backspace'),
                colors: colors,
                enabled: enabled,
                onPressed: _handleBackspace,
              ),
            ),
          ],
        ),
        if (hasSeparateClearSlot || onSubmit != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              if (hasSeparateClearSlot)
                Expanded(
                  child: _NumpadActionButton(
                    key: const Key('numpad_clear'),
                    label: 'Hapus',
                    colors: colors,
                    enabled: enabled,
                    onPressed: _handleClear,
                  ),
                ),
              if (hasSeparateClearSlot && onSubmit != null)
                const SizedBox(width: 8),
              if (onSubmit != null)
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    key: const Key('numpad_submit'),
                    onPressed: enabled ? onSubmit : null,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BobKasirRadii.buttonRadius,
                      ),
                    ),
                    child: Text(submitLabel),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDigitRow(
    BuildContext context,
    BobKasirColors colors,
    List<String> digits,
  ) {
    return Row(
      children: [
        for (var i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _NumpadKeyButton(
              key: Key('numpad_key_${digits[i]}'),
              label: digits[i],
              colors: colors,
              enabled: enabled,
              onPressed: () => _handleKeyTap(digits[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickCashChip extends StatelessWidget {
  final String label;
  final BobKasirColors colors;
  final bool enabled;
  final VoidCallback onPressed;

  const _QuickCashChip({
    super.key,
    required this.label,
    required this.colors,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        backgroundColor: colors.surfaceAlt,
        foregroundColor: colors.text,
        side: BorderSide(color: colors.border, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BobKasirRadii.buttonRadius,
        ),
        textStyle: BobKasirTextStyles.tabular(
          const TextStyle(
            fontFamily: BobKasirTheme.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: Text(label),
    );
  }
}

class _NumpadKeyButton extends StatelessWidget {
  final String label;
  final BobKasirColors colors;
  final bool enabled;
  final VoidCallback onPressed;

  const _NumpadKeyButton({
    super.key,
    required this.label,
    required this.colors,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        backgroundColor: colors.surface,
        foregroundColor: colors.text,
        side: BorderSide(color: colors.border, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BobKasirRadii.buttonRadius,
        ),
        textStyle: BobKasirTextStyles.tabular(
          const TextStyle(
            fontFamily: BobKasirTheme.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: Text(label),
    );
  }
}

class _NumpadActionButton extends StatelessWidget {
  final String label;
  final BobKasirColors colors;
  final bool enabled;
  final VoidCallback onPressed;

  const _NumpadActionButton({
    super.key,
    required this.label,
    required this.colors,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        backgroundColor: colors.surfaceAlt,
        foregroundColor: colors.text,
        side: BorderSide(color: colors.border, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BobKasirRadii.buttonRadius,
        ),
        textStyle: const TextStyle(
          fontFamily: BobKasirTheme.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(label),
    );
  }
}

class _NumpadBackspaceButton extends StatelessWidget {
  final BobKasirColors colors;
  final bool enabled;
  final VoidCallback onPressed;

  const _NumpadBackspaceButton({
    super.key,
    required this.colors,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Hapus satu digit',
      child: Tooltip(
        message: 'Hapus satu digit',
        child: OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 52),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            backgroundColor: colors.surfaceAlt,
            foregroundColor: colors.text,
            side: BorderSide(color: colors.border, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BobKasirRadii.buttonRadius,
            ),
          ),
          child: const Icon(Icons.backspace_outlined, size: 20),
        ),
      ),
    );
  }
}
