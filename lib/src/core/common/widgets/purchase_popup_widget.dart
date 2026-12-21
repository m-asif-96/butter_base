import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/storefront_models.dart';
import 'bakery_image.dart';

/// Subtle bottom-left recent-purchase / featured-pick toast (matches shopify-custom).
class PurchasePopupWidget extends StatelessWidget {
  const PurchasePopupWidget({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDismiss,
  });

  final RecentPurchaseModel item;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 10,
      shadowColor: AppColors.espresso.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 288,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: BakeryImage(
                  source: item.imageUrl,
                  width: 58,
                  height: 58,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.isFeatured ? 'FEATURED PICK' : 'RECENT ORDER',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: AppColors.strawberry,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (!item.isFeatured)
                      RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: item.firstName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (item.city.isNotEmpty)
                              TextSpan(text: ' from ${item.city}'),
                          ],
                        ),
                      ),
                    Text(
                      item.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.espresso,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'View treat ↗',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.butterGold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              tooltip: 'Dismiss',
              icon: const Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
