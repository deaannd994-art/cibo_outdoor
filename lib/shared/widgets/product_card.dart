import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../models/product.dart';

/// Menampilkan gambar produk baik dari aset maupun base64 unggahan admin.
class ProductImageView extends StatelessWidget {
  const ProductImageView({
    super.key,
    required this.imageAsset,
    this.customBase64,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.md,
  });

  final String imageAsset;
  final String? customBase64;
  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    Uint8List? bytes;
    if (customBase64 != null && customBase64!.isNotEmpty) {
      try {
        bytes = base64Decode(customBase64!);
      } catch (_) {
        bytes = null;
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        color: AppColors.surfaceContainerLow,
        child: bytes != null
            ? Image.memory(
                bytes,
                fit: fit,
                errorBuilder: (_, __, ___) => _fallback(),
              )
            : Image.asset(
                imageAsset,
                fit: fit,
                errorBuilder: (_, __, ___) => _fallback(),
              ),
      ),
    );
  }

  Widget _fallback() {
    return const Center(
      child: Icon(
        Icons.hiking_outlined,
        color: AppColors.onSurfaceVariant,
        size: 32,
      ),
    );
  }
}

/// Kartu produk katalog Cibo Outdoor (Mobile & Desktop).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onQuickRent,
    this.showQuickRentButton = false,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onQuickRent;
  final bool showQuickRentButton;

  @override
  Widget build(BuildContext context) {
    final isLow = product.availableStock > 0 && product.availableStock <= 2;
    final isEmpty = product.availableStock <= 0;

    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.15,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: ProductImageView(
                    imageAsset: product.imageAsset,
                    customBase64: product.customImageBase64,
                    borderRadius: AppRadius.sm,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSm(),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEmpty
                            ? 'Stok habis'
                            : isLow
                                ? 'Sisa ${product.availableStock} unit'
                                : 'Tersedia ${product.availableStock} unit',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm(
                          color: isEmpty
                              ? AppColors.error
                              : isLow
                                  ? AppColors.warning
                                  : AppColors.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: AppFormatters.rupiah(
                                      product.pricePerDay,
                                    ),
                                    style: AppTextStyles.priceSm(),
                                  ),
                                  TextSpan(
                                    text: showQuickRentButton ? '/hr' : '/hari',
                                    style: AppTextStyles.bodySm(),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (showQuickRentButton && onQuickRent != null)
                            InkWell(
                              onTap: isEmpty ? null : onQuickRent,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isEmpty
                                      ? AppColors.surfaceContainer
                                      : AppColors.action,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                child: Text(
                                  'Sewa',
                                  style: AppTextStyles.labelSm(
                                    color: isEmpty
                                        ? AppColors.onSurfaceVariant
                                        : AppColors.onAction,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
