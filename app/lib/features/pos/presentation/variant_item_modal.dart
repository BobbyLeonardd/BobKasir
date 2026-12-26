import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/utils/money.dart';
import '../../shared/widgets/numpad_kasir.dart';
import '../../shared/widgets/pin_pad_modal.dart';
import '../state/pos_controller.dart';

class VariantItemResult {
  final double qty;
  final int? customUnitPrice;
  final List<PosCartLineOption> selectedOptions;
  final String? discountType;
  final int discountValue;
  final String? notes;
  final String? approvalToken;
  final bool approvedOffline;

  const VariantItemResult({
    required this.qty,
    this.customUnitPrice,
    this.selectedOptions = const [],
    this.discountType,
    this.discountValue = 0,
    this.notes,
    this.approvalToken,
    this.approvedOffline = false,
  });
}

class VariantItemModal extends StatefulWidget {
  final Product product;
  final List<VariantGroupWithDetails> variantGroups;
  final double cashierMaxDiscountPct;
  final bool isKasir;
  final Future<SupervisorPinCheckResult> Function({
    required String pin,
    required String action,
  }) verifySupervisorPin;

  const VariantItemModal({
    super.key,
    required this.product,
    required this.variantGroups,
    required this.cashierMaxDiscountPct,
    required this.isKasir,
    required this.verifySupervisorPin,
  });

  static Future<VariantItemResult?> show(
    BuildContext context, {
    required Product product,
    required List<VariantGroupWithDetails> variantGroups,
    required double cashierMaxDiscountPct,
    required bool isKasir,
    required Future<SupervisorPinCheckResult> Function({
      required String pin,
      required String action,
    }) verifySupervisorPin,
  }) {
    return showDialog<VariantItemResult>(
      context: context,
      builder: (_) => VariantItemModal(
        product: product,
        variantGroups: variantGroups,
        cashierMaxDiscountPct: cashierMaxDiscountPct,
        isKasir: isKasir,
        verifySupervisorPin: verifySupervisorPin,
      ),
    );
  }

  @override
  State<VariantItemModal> createState() => _VariantItemModalState();
}

class _VariantItemModalState extends State<VariantItemModal> {
  final Map<String, Set<String>> _selectedByGroup = {};
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();

  late String _qtyRaw;
  late String _openPriceRaw;
  bool _editingOpenPriceNumpad = false;
  String? _discountType;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _qtyRaw = '1';
    _openPriceRaw =
        widget.product.sellPrice > 0 ? widget.product.sellPrice.toString() : '';
    _editingOpenPriceNumpad =
        widget.product.isOpenPrice && !widget.product.allowDecimalQty;
    for (final g in widget.variantGroups) {
      _selectedByGroup[g.id] = <String>{};
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  double get _parsedQty {
    if (!widget.product.allowDecimalQty) {
      return (int.tryParse(_qtyRaw) ?? 1).toDouble();
    }
    try {
      if (_qtyRaw.trim().isEmpty || _qtyRaw == '0,') return 0;
      return roundDecimalQty(_qtyRaw);
    } on FormatException {
      return 0;
    }
  }

  int get _effectiveUnitPrice {
    if (!widget.product.isOpenPrice) return widget.product.sellPrice;
    return int.tryParse(_openPriceRaw) ?? 0;
  }

  int get _parsedDiscountValue {
    if (_discountType == null) return 0;
    final clean = _discountController.text.replaceAll('.', '').trim();
    return int.tryParse(clean) ?? 0;
  }

  List<PosCartLineOption> get _selectedOptions {
    final out = <PosCartLineOption>[];
    for (final group in widget.variantGroups) {
      final selectedIds = _selectedByGroup[group.id] ?? const <String>{};
      for (final opt in group.options) {
        if (selectedIds.contains(opt.id) && opt.isAvailable) {
          out.add(
            PosCartLineOption(
              optionId: opt.id,
              groupName: group.name,
              optionName: opt.name,
              extraPrice: opt.extraPrice,
              extraCostPrice: opt.extraCostPrice ?? 0,
            ),
          );
        }
      }
    }
    return out;
  }

  int get _previewLineTotal {
    final qty = _parsedQty;
    if (qty <= 0) return 0;
    final extra = _selectedOptions.fold<int>(0, (s, o) => s + o.extraPrice);
    final gross = roundJs(qty * (_effectiveUnitPrice + extra));
    final disc =
        computeDiscount(gross, _discountType, _parsedDiscountValue);
    return math.max(0, gross - disc);
  }

  void _toggleOption(VariantGroupWithDetails group, VariantOption option) {
    if (!option.isAvailable) return;
    setState(() {
      _validationError = null;
      final selected = _selectedByGroup.putIfAbsent(group.id, () => <String>{});
      if (group.selectionType == 'single') {
        if (selected.contains(option.id)) {
          if (!group.isRequired) {
            selected.remove(option.id);
          }
        } else {
          selected
            ..clear()
            ..add(option.id);
        }
      } else {
        if (selected.contains(option.id)) {
          selected.remove(option.id);
        } else {
          selected.add(option.id);
        }
      }
    });
  }

  Future<void> _submit() async {
    for (final group in widget.variantGroups) {
      final selected = _selectedByGroup[group.id] ?? const <String>{};
      final validSelected = group.options
          .where((o) => o.isAvailable && selected.contains(o.id))
          .toList();
      if (group.isRequired && validSelected.isEmpty) {
        setState(() {
          _validationError = 'Pilih varian wajib: ${group.name}.';
        });
        return;
      }
      if (group.selectionType == 'single' && validSelected.length > 1) {
        setState(() {
          _validationError = 'Grup ${group.name} hanya boleh memilih 1 opsi.';
        });
        return;
      }
    }

    final qty = _parsedQty;
    if (qty <= 0) {
      setState(() {
        _validationError = 'Jumlah item harus lebih dari 0.';
      });
      return;
    }

    if (widget.product.isOpenPrice && _effectiveUnitPrice <= 0) {
      setState(() {
        _validationError = 'Masukkan harga satuan lebih dari Rp0.';
      });
      return;
    }

    final discVal = _parsedDiscountValue;
    final discType = (_discountType != null && discVal > 0) ? _discountType : null;
    String? approvalToken;
    var approvedOffline = false;

    if (widget.isKasir && discType != null) {
      final extra = _selectedOptions.fold<int>(0, (s, o) => s + o.extraPrice);
      final gross = roundJs(qty * (_effectiveUnitPrice + extra));
      final discAmt = computeDiscount(gross, discType, discVal);
      final pct = gross > 0 ? (discAmt / gross) * 100.0 : 0.0;
      if (pct > widget.cashierMaxDiscountPct + 0.001) {
        SupervisorPinCheckResult? checkResult;
        final verifiedPin = await PinPadModal.show(
          context,
          title: 'Otorisasi Diskon Item',
          subtitle:
              'Diskon melebihi batas kasir (${widget.cashierMaxDiscountPct.toStringAsFixed(0)}%). Masukkan PIN Manager atau Owner.',
          onVerify: (pin) async {
            final res = await widget.verifySupervisorPin(
              pin: pin,
              action: 'discount_override',
            );
            if (!res.ok) {
              return res.errorMessage ?? 'PIN supervisor tidak valid.';
            }
            checkResult = res;
            return null;
          },
        );
        if (!mounted || verifiedPin == null || checkResult == null) return;
        approvalToken = checkResult!.approvalToken;
        approvedOffline = checkResult!.verifiedOffline;
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop(
      VariantItemResult(
        qty: qty,
        customUnitPrice: widget.product.isOpenPrice ? _effectiveUnitPrice : null,
        selectedOptions: _selectedOptions,
        discountType: discType,
        discountValue: discType != null ? discVal : 0,
        notes: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        approvalToken: approvalToken,
        approvedOffline: approvedOffline,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final showOpenPriceNumpad =
        widget.product.isOpenPrice && _editingOpenPriceNumpad;
    final showDecimalNumpad =
        widget.product.allowDecimalQty && !_editingOpenPriceNumpad;

    return Dialog(
      key: const Key('variant_item_modal'),
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BobKasirRadii.cardRadius,
        side: BorderSide(color: colors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.product.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          widget.product.isOpenPrice
                              ? 'Harga Bebas / ${widget.product.unit}'
                              : '${formatRupiah(widget.product.sellPrice)} / ${widget.product.unit}',
                          style: BobKasirTextStyles.tabular(
                            theme.textTheme.bodySmall?.copyWith(
                              color: colors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () => Navigator.of(context).pop(null),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(color: colors.divider, height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.product.isOpenPrice &&
                        widget.product.allowDecimalQty) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  setState(() => _editingOpenPriceNumpad = true),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                backgroundColor: _editingOpenPriceNumpad
                                    ? colors.surfaceAlt
                                    : colors.surface,
                                side: BorderSide(
                                  color: _editingOpenPriceNumpad
                                      ? colors.accent
                                      : colors.border,
                                  width: _editingOpenPriceNumpad ? 1.5 : 1,
                                ),
                              ),
                              child: const Text('Input Harga'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  setState(() => _editingOpenPriceNumpad = false),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                backgroundColor: !_editingOpenPriceNumpad
                                    ? colors.surfaceAlt
                                    : colors.surface,
                                side: BorderSide(
                                  color: !_editingOpenPriceNumpad
                                      ? colors.accent
                                      : colors.border,
                                  width: !_editingOpenPriceNumpad ? 1.5 : 1,
                                ),
                              ),
                              child: Text('Input Qty (${widget.product.unit})'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (widget.product.isOpenPrice) ...[
                      Text(
                        'Harga Satuan (Open Price)',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BobKasirRadii.inputRadius,
                          border: Border.all(color: colors.border),
                        ),
                        child: Text(
                          formatRupiah(_effectiveUnitPrice),
                          style: BobKasirTextStyles.tabular(
                            theme.textTheme.titleMedium?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      if (showOpenPriceNumpad) ...[
                        const SizedBox(height: 10),
                        NumpadKasir(
                          value: _openPriceRaw,
                          supportsDecimal: false,
                          showQuickCash: false,
                          onChanged: (next) => setState(() {
                            _openPriceRaw = next;
                            _validationError = null;
                          }),
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],
                    for (final group in widget.variantGroups) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              group.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colors.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceAlt,
                              borderRadius: BobKasirRadii.badgeRadius,
                              border: Border.all(
                                color: group.isRequired
                                    ? colors.accent
                                    : colors.border,
                              ),
                            ),
                            child: Text(
                              '${group.isRequired ? 'Wajib' : 'Opsional'} · ${group.selectionType == 'single' ? 'Pilih 1' : 'Boleh lebih'}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: group.isRequired
                                    ? colors.accent
                                    : colors.muted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final opt in group.options)
                            _VariantOptionChip(
                              option: opt,
                              selected: (_selectedByGroup[group.id] ?? const {})
                                  .contains(opt.id),
                              colors: colors,
                              onTap: opt.isAvailable
                                  ? () => _toggleOption(group, opt)
                                  : null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      'Jumlah (${widget.product.unit})',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (widget.product.allowDecimalQty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BobKasirRadii.inputRadius,
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Kuantitas',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${NumpadKasir.formatInputDisplay(_qtyRaw, supportsDecimal: true)} ${widget.product.unit}',
                              style: BobKasirTextStyles.tabular(
                                theme.textTheme.titleMedium?.copyWith(
                                  color: colors.text,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showDecimalNumpad) ...[
                        const SizedBox(height: 10),
                        NumpadKasir(
                          value: _qtyRaw,
                          supportsDecimal: true,
                          showQuickCash: false,
                          onChanged: (next) => setState(() {
                            _qtyRaw = next;
                            _validationError = null;
                          }),
                        ),
                      ],
                    ] else ...[
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Kurangi jumlah',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: colors.surfaceAlt,
                              shape: RoundedRectangleBorder(
                                borderRadius: BobKasirRadii.buttonRadius,
                                side: BorderSide(color: colors.border),
                              ),
                            ),
                            onPressed: _parsedQty > 1
                                ? () => setState(() {
                                      _qtyRaw = (_parsedQty.round() - 1)
                                          .toString();
                                    })
                                : null,
                            icon: const Icon(Icons.remove),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: colors.surfaceAlt,
                                borderRadius: BobKasirRadii.inputRadius,
                                border: Border.all(color: colors.border),
                              ),
                              child: Text(
                                '${_parsedQty.round()} ${widget.product.unit}',
                                style: BobKasirTextStyles.tabular(
                                  theme.textTheme.titleMedium?.copyWith(
                                    color: colors.text,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            tooltip: 'Tambah jumlah',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: colors.surfaceAlt,
                              shape: RoundedRectangleBorder(
                                borderRadius: BobKasirRadii.buttonRadius,
                                side: BorderSide(color: colors.border),
                              ),
                            ),
                            onPressed: () => setState(() {
                              _qtyRaw = (_parsedQty.round() + 1).toString();
                            }),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      'Diskon Item (Opsional)',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _DiscountTypeChip(
                          label: 'Tanpa Diskon',
                          selected: _discountType == null,
                          colors: colors,
                          onTap: () => setState(() {
                            _discountType = null;
                            _discountController.clear();
                          }),
                        ),
                        _DiscountTypeChip(
                          label: 'Nominal (Rp)',
                          selected: _discountType == 'nominal',
                          colors: colors,
                          onTap: () =>
                              setState(() => _discountType = 'nominal'),
                        ),
                        _DiscountTypeChip(
                          label: 'Persen (%)',
                          selected: _discountType == 'percent',
                          colors: colors,
                          onTap: () =>
                              setState(() => _discountType = 'percent'),
                        ),
                      ],
                    ),
                    if (_discountType != null) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _discountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: _discountType == 'percent'
                              ? 'Persentase Diskon (%)'
                              : 'Nominal Diskon (Rp)',
                          hintText:
                              _discountType == 'percent' ? '10' : '5000',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      controller: _noteController,
                      maxLength: 200,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Item (Opsional)',
                        hintText: 'Contoh: Es dipisah, tanpa gula',
                      ),
                    ),
                    if (_validationError != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BobKasirRadii.buttonRadius,
                          border: Border.all(color: colors.danger),
                        ),
                        child: Text(
                          _validationError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.danger,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Divider(color: colors.divider, height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(null),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('variant_modal_submit_btn'),
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(
                        'Tambah ke Keranjang · ${formatRupiah(_previewLineTotal)}',
                        style: BobKasirTextStyles.tabular(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VariantOptionChip extends StatelessWidget {
  final VariantOption option;
  final bool selected;
  final BobKasirColors colors;
  final VoidCallback? onTap;

  const _VariantOptionChip({
    required this.option,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final extraText = option.extraPrice > 0
        ? ' (+${formatRupiah(option.extraPrice)})'
        : '';
    final label = option.isAvailable
        ? '${option.name}$extraText'
        : '${option.name} (Habis)';

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        backgroundColor: selected ? colors.surfaceAlt : colors.surface,
        foregroundColor: option.isAvailable ? colors.text : colors.muted,
        side: BorderSide(
          color: selected ? colors.accent : colors.border,
          width: selected ? 1.8 : 1.0,
        ),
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

class _DiscountTypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final BobKasirColors colors;
  final VoidCallback onTap;

  const _DiscountTypeChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        backgroundColor: selected ? colors.text : colors.surface,
        foregroundColor: selected ? colors.surface : colors.text,
        side: BorderSide(color: selected ? colors.text : colors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BobKasirRadii.buttonRadius,
        ),
      ),
      child: Text(label),
    );
  }
}
