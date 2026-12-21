import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/bakery_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/utils/responsive_layout.dart';

/// Editorial bakery hero banner with warm dark-left gradient scrim for readable copy.
class HeroBannerWidget extends StatelessWidget {
  const HeroBannerWidget({
    super.key,
    required this.hero,
    required this.onShopTap,
    required this.onCustomCakeTap,
  });

  final HeroSettingModel hero;
  final VoidCallback onShopTap;
  final VoidCallback onCustomCakeTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isMobile = ResponsiveLayout.isMobile(context);
    final minBannerHeight = isDesktop ? 560.0 : (isMobile ? 470.0 : 510.0);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minBannerHeight),
      child: Stack(
        children: [
          Positioned.fill(
            child: BakeryImage(
              source: hero.posterUrl,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
          ),
          // Warm espresso scrim stronger on left/bottom for crisp white text contrast
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.espresso.withValues(alpha: isMobile ? 0.78 : 0.82),
                    AppColors.espresso.withValues(alpha: isMobile ? 0.56 : 0.42),
                    AppColors.espresso.withValues(alpha: 0.14),
                  ],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveLayout.horizontalPadding(width),
                  vertical: isDesktop ? 76 : 56,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.butterYellow.withValues(
                              alpha: 0.18,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColors.butterYellow.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 13,
                                color: AppColors.butterYellow,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  hero.eyebrow,
                                  style: const TextStyle(
                                    color: AppColors.butterYellow,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          hero.title,
                          style: GoogleFonts.playfairDisplay(
                            color: Colors.white,
                            fontSize: isDesktop ? 56 : (isMobile ? 36 : 44),
                            fontWeight: FontWeight.w700,
                            height: 1.08,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          hero.subtitle,
                          style: TextStyle(
                            color: AppColors.textOnDark.withValues(alpha: 0.92),
                            fontSize: isMobile ? 14.5 : 16,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            ElevatedButton.icon(
                              onPressed: onShopTap,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.butterYellow,
                                foregroundColor: AppColors.espresso,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 26,
                                  vertical: 16,
                                ),
                              ),
                              icon: const Icon(
                                Icons.arrow_downward_rounded,
                                size: 17,
                              ),
                              label: Text(
                                hero.ctaLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: onCustomCakeTap,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  width: 1.3,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                              ),
                              icon: const Icon(Icons.cake_outlined, size: 17),
                              label: const Text('Customize a Cake'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 18,
                          runSpacing: 8,
                          children: const [
                            _TrustPill(
                              icon: Icons.verified_outlined,
                              label: 'Real Butter Quality',
                            ),
                            _TrustPill(
                              icon: Icons.local_shipping_outlined,
                              label: 'Fresh Delivery & COD',
                            ),
                            _TrustPill(
                              icon: Icons.favorite_border_rounded,
                              label: 'Baked to Order',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  const _TrustPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.butterYellow),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textOnDark,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
