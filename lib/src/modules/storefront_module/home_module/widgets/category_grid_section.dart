import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/bakery_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/utils/responsive_layout.dart';

/// "Shop by Category" grid featuring all 6 Butter Base bakery categories.
class CategoryGridSection extends StatelessWidget {
  const CategoryGridSection({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1024 ? 3 : 2;
    final padding = ResponsiveLayout.horizontalPadding(width);

    return Container(
      width: double.infinity,
      color: AppColors.surfaceWarm.withValues(alpha: 0.65),
      padding: EdgeInsets.symmetric(vertical: width >= 768 ? 64 : 44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Column(
              children: [
                const Text(
                  'OUR BAKERY MENU',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                    color: AppColors.strawberry,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Shop by Category',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: width >= 768 ? 36 : 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'From everyday boxes to show-stopping celebration centerpieces.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 18.0;
                    final tileW =
                        (constraints.maxWidth - spacing * (cols - 1)) / cols;
                    final tileH = tileW * (cols == 3 ? 1.08 : 1.18);
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: categories
                          .map(
                            (cat) => SizedBox(
                              width: tileW,
                              height: tileH,
                              child: _CategoryTile(
                                category: cat,
                                onTap: () => onCategoryTap(cat),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatefulWidget {
  const _CategoryTile({required this.category, required this.onTap});
  final CategoryModel category;
  final VoidCallback onTap;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedScale(
                scale: _hovered ? 1.06 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: BakeryImage(source: widget.category.imageUrl),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.espresso.withValues(alpha: 0.12),
                      AppColors.espresso.withValues(alpha: 0.80),
                    ],
                    stops: const [0.35, 0.62, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.category.name,
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (widget.category.description.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              widget.category.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textOnDark.withValues(
                                  alpha: 0.88,
                                ),
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _hovered
                            ? AppColors.butterYellow
                            : Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: _hovered ? AppColors.espresso : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
