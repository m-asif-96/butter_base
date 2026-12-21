import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Smart image widget supporting both local `assets/` and Firebase Storage `https://` URLs.
/// Switching MockBakeryRepository -> FirebaseBakeryRepository requires zero UI changes.
class BakeryImage extends StatelessWidget {
  const BakeryImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });

  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) {
      return _placeholder();
    }
    if (_isNetwork) {
      return Image.network(
        source,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _placeholder();
        },
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return Image.asset(
      source,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.surfaceWarm,
      alignment: Alignment.center,
      child: const Icon(
        Icons.cake_outlined,
        color: AppColors.crustBrown,
        size: 32,
      ),
    );
  }
}
