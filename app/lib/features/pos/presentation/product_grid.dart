import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/platform/printer_service.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/utils/money.dart';
import '../../shared/widgets/state_views.dart';

String productInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'BK';
  if (parts.length == 1) {
    final word = parts.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
}

class PosProductGrid extends StatelessWidget {
  final List<Product> products;
  final bool isLoading;
  final String? errorMessage;
  final bool hasActiveFilter;
  final bool enabled;
  final int crossAxisCount;
  final double lowStockThreshold;
  final ValueChanged<Product> onProductTap;
  final VoidCallback onClearFilter;
  final VoidCallback onRetrySync;

  const PosProductGrid({
    super.key,
    required this.products,
    required this.isLoading,
    this.errorMessage,
    required this.hasActiveFilter,
    required this.enabled,
    required this.crossAxisCount,
    this.lowStockThreshold = 5.0,
    required this.onProductTap,
    required this.onClearFilter,
    required this.onRetrySync,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && products.isEmpty) {
      return const LoadingStateView(message: 'Memuat katalog produk...');
    }

    if (errorMessage != null && products.isEmpty) {
      return ErrorStateView(
        message: errorMessage!,
        onRetry: onRetrySync,
      );
    }

    if (products.isEmpty) {
      if (hasActiveFilter) {
        return EmptyStateView(
          icon: Icons.search_off_outlined,
          title: 'Produk tidak ditemukan',
          message:
              'Tidak ada produk yang cocok dengan pencarian atau kategori terpilih.',
          actionLabel: 'Tampilkan Semua Produk',
          onAction: onClearFilter,
        );
      }
      return EmptyStateView(
        icon: Icons.inventory_2_outlined,
        title: 'Belum ada produk di katalog',
        message:
            'Tambahkan produk di menu Produk & Stok atau sinkronkan data toko terlebih dahulu.',
        actionLabel: 'Sinkronkan Data',
        onAction: onRetrySync,
      );
    }

    return GridView.builder(
      key: const Key('pos_product_grid'),
      padding: const EdgeInsets.only(bottom: 16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 146,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _ProductGridCard(
          product: product,
          enabled: enabled,
          lowStockThreshold: lowStockThreshold,
          onTap: () => onProductTap(product),
        );
      },
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  final Product product;
  final bool enabled;
  final double lowStockThreshold;
  final VoidCallback onTap;

  const _ProductGridCard({
    required this.product,
    required this.enabled,
    required this.lowStockThreshold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final hasLocalPath = product.localImagePath != null &&
        product.localImagePath!.trim().isNotEmpty;
    final hasRemoteUrl =
        product.imageUrl != null && product.imageUrl!.trim().isNotEmpty;
    final hasImage = hasLocalPath || hasRemoteUrl;

    final isOutOfStock = product.status == 'out_of_stock' ||
        (product.trackStock && product.stockQty <= 0);
    final isLowStock = product.trackStock &&
        product.stockQty > 0 &&
        product.stockQty <= lowStockThreshold;

    final stockText = product.trackStock
        ? (product.stockQty <= 0
            ? 'Habis (0 ${product.unit})'
            : '${EscPosReceiptFormatter.formatQty(product.stockQty)} ${product.unit}')
        : (product.status == 'out_of_stock' ? 'Habis' : null);

    final badgeBorderColor = isOutOfStock
        ? colors.danger
        : isLowStock
            ? colors.warning
            : colors.border;
    final badgeTextColor = isOutOfStock
        ? colors.danger
        : isLowStock
            ? colors.warning
            : colors.text;

    return Material(
      color: colors.surface,
      borderRadius: BobKasirRadii.cardRadius,
      child: InkWell(
        key: Key('pos_product_card_${product.id}'),
        onTap: enabled ? onTap : null,
        borderRadius: BobKasirRadii.cardRadius,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BobKasirRadii.cardRadius,
            border: Border.all(
              color: isOutOfStock ? colors.danger : colors.border,
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (hasImage)
                    _ProductThumb(
                      localPath: product.localImagePath,
                      imageUrl: product.imageUrl,
                      initials: productInitials(product.name),
                      colors: colors,
                    )
                  else
                    _InitialBadge(
                      initials: productInitials(product.name),
                      colors: colors,
                    ),
                  if (stockText != null) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BobKasirRadii.badgeRadius,
                          border: Border.all(
                            color: badgeBorderColor,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          stockText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BobKasirTextStyles.tabular(
                            theme.textTheme.labelSmall?.copyWith(
                              color: badgeTextColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.sku != null && product.sku!.trim().isNotEmpty
                        ? '${product.unit} · ${product.sku}'
                        : product.unit,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.muted,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.isOpenPrice
                        ? 'Harga Bebas'
                        : formatRupiah(product.sellPrice),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BobKasirTextStyles.tabular(
                      theme.textTheme.titleSmall?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w800,
                      ),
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

class _InitialBadge extends StatelessWidget {
  final String initials;
  final BobKasirColors colors;

  const _InitialBadge({
    required this.initials,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BobKasirRadii.buttonRadius,
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Text(
        initials,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _ProductThumb extends StatelessWidget {
  final String? localPath;
  final String? imageUrl;
  final String initials;
  final BobKasirColors colors;

  const _ProductThumb({
    required this.localPath,
    required this.imageUrl,
    required this.initials,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final cleanLocal = localPath?.trim();
    if (cleanLocal != null && cleanLocal.isNotEmpty) {
      final file = File(cleanLocal);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BobKasirRadii.buttonRadius,
          child: Image.file(
            file,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                _InitialBadge(initials: initials, colors: colors),
          ),
        );
      }
    }

    final cleanUrl = imageUrl?.trim();
    if (cleanUrl != null && cleanUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BobKasirRadii.buttonRadius,
        child: Image.network(
          cleanUrl,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              _InitialBadge(initials: initials, colors: colors),
        ),
      );
    }

    return _InitialBadge(initials: initials, colors: colors);
  }
}
