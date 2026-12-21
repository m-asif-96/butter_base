import 'package:flutter/material.dart';

/// Butter Base — Cake and Bakery color palette.
/// Derived directly from the official Butter Base logo:
/// Butter Yellow (#FDB813), Strawberry Frosting (#E86F68),
/// Cherry Red (#C62828), Soft Cream (#FFFBF2), Rich Cocoa (#4A2C1D).
class AppColors {
  AppColors._();

  // Brand Primary — Sunny Butter Yellow
  static const Color butterYellow = Color(0xFFFDB813);
  static const Color butterGold = Color(0xFFE5A00D);
  static const Color butterSoft = Color(0xFFFFE599);
  static const Color butterTint = Color(0xFFFFF6D6);

  // Brand Secondary — Strawberry & Cherry (from cupcake frosting & hearts)
  static const Color strawberry = Color(0xFFE86F68);
  static const Color strawberrySoft = Color(0xFFFBE1DF);
  static const Color cherryRed = Color(0xFFC62828);

  // Brand Dark — Rich Cocoa & Espresso (text, announcement bar, footer)
  static const Color cocoa = Color(0xFF4A2C1D);
  static const Color espresso = Color(0xFF2B180F);
  static const Color crustBrown = Color(0xFFD99B66);
  static const Color biscuit = Color(0xFFEECBA5);

  // Surfaces & Backgrounds
  static const Color background = Color(0xFFFFFCF5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFFF4DF);
  static const Color surfaceCream = Color(0xFFFAF1E4);

  // Borders & Dividers
  static const Color border = Color(0xFFEDE0CE);
  static const Color borderStrong = Color(0xFFDCC6AB);

  // Text
  static const Color textPrimary = Color(0xFF2B180F);
  static const Color textSecondary = Color(0xFF6A4E3E);
  static const Color textMuted = Color(0xFF947B6C);
  static const Color textOnDark = Color(0xFFFFF8EC);

  // Semantic Status
  static const Color success = Color(0xFF2E7D5B);
  static const Color successSoft = Color(0xFFE6F4ED);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFC62828);
  static const Color errorSoft = Color(0xFFFCE8E8);

  // Social / Support
  static const Color whatsapp = Color(0xFF25D366);
}
