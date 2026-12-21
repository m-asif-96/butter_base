import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/bakery_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive_layout.dart';

/// Highlighted Custom Cake promo banner unique to Butter Base.
class CustomCakePromoSection extends StatelessWidget {
  const CustomCakePromoSection({
    super.key,
    required this.onDesignTap,
    required this.onWhatsAppTap,
  });

  final VoidCallback onDesignTap;
  final VoidCallback onWhatsAppTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final padding = ResponsiveLayout.horizontalPadding(width);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.maxContentWidth,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: padding,
            vertical: isDesktop ? 56 : 36,
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.butterTint,
                  AppColors.surfaceWarm,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.butterYellow.withValues(alpha: 0.65),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: isDesktop
                ? Row(
                    children: [
                      Expanded(flex: 6, child: _copyBlock(true)),
                      const Expanded(
                        flex: 4,
                        child: SizedBox(
                          height: 410,
                          child: BakeryImage(
                            source: 'assets/images/cat_custom_cakes.jpg',
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      const SizedBox(
                        width: double.infinity,
                        height: 260,
                        child: BakeryImage(
                          source: 'assets/images/cat_custom_cakes.jpg',
                        ),
                      ),
                      _copyBlock(false),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _copyBlock(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.all(isDesktop ? 44 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.butterYellow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '✦  BESPOKE CREATIONS',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
                color: AppColors.espresso,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Dream it. We bake it.',
            style: GoogleFonts.playfairDisplay(
              fontSize: isDesktop ? 38 : 28,
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Planning a birthday, nikkah, bridal shower, or anniversary? Customize your cake size, sponge flavor, filling, frosting style, and message — or send us an inspiration photo on WhatsApp.',
            style: TextStyle(
              fontSize: 14.5,
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _PerkChip(label: '48h Advance Notice'),
              _PerkChip(label: 'Any Theme & Color'),
              _PerkChip(label: 'Custom Cake Message'),
              _PerkChip(label: 'Reference Photo Upload'),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: onDesignTap,
                icon: const Icon(Icons.auto_awesome, size: 17),
                label: const Text('Design Your Cake'),
              ),
              OutlinedButton.icon(
                onPressed: onWhatsAppTap,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.success),
                  foregroundColor: AppColors.success,
                ),
                icon: const Icon(Icons.chat_rounded, size: 17),
                label: const Text('Send Photo on WhatsApp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PerkChip extends StatelessWidget {
  const _PerkChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 14,
            color: AppColors.cherryRed,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.espresso,
            ),
          ),
        ],
      ),
    );
  }
}
