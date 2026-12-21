import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';

/// Floating WhatsApp chat button wired directly to Butter Base's real number (0325-3962741).
class WhatsAppFabWidget extends StatelessWidget {
  const WhatsAppFabWidget({super.key});

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse(AppConstants.whatsappUrl());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Chat with Butter Base on WhatsApp',
      child: Material(
        color: AppColors.whatsapp,
        shape: const CircleBorder(),
        elevation: 6,
        shadowColor: AppColors.espresso.withValues(alpha: 0.3),
        child: InkWell(
          onTap: _openWhatsApp,
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 54,
            height: 54,
            child: Icon(
              Icons.chat_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
