import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/utils/responsive_layout.dart';

/// Home "Shop by Occasion" tiles linking to `/occasions/:slug`.
class OccasionSection extends StatelessWidget {
  const OccasionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = ResponsiveLayout.horizontalPadding(width);
    final cols = width >= 1024 ? 6 : (width >= 640 ? 3 : 2);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: padding, vertical: 48),
          child: Column(
            children: [
              Text(
                'Shop by Occasion',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: width >= 768 ? 36 : 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Birthdays, Eid, weddings or the office — we have the perfect treat.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, c) {
                  const spacing = 14.0;
                  final w = (c.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final o in AppConstants.occasions)
                        SizedBox(
                          width: w,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => Get.toNamed(
                              '${AppRoutes.occasions}/${o.slug}',
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 22),
                              decoration: BoxDecoration(
                                color: AppColors.butterTint,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppColors.butterYellow),
                              ),
                              child: Column(
                                children: [
                                  Text(o.emoji, style: const TextStyle(fontSize: 34)),
                                  const SizedBox(height: 8),
                                  Text(
                                    o.label,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.espresso,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
