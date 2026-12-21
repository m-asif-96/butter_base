import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../controller/admin_controller.dart';

/// Announcement Bar live settings tab (matches shopify-custom admin/announcements).
class AdminAnnouncementsTab extends StatelessWidget {
  const AdminAnnouncementsTab({super.key, required this.controller});

  final AdminController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        constraints: const BoxConstraints(maxWidth: 680),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Store Announcement Marquee',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Updates the scrolling top bar across Home, Category, Product & Custom Cake pages.',
              style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.cocoa,
              title: const Text(
                'Show Announcement Bar',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              value: controller.announcementEnabled.value,
              onChanged: (v) => controller.announcementEnabled.value = v,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.announcementMessageCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Announcement Message',
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Scroll Duration: ${controller.announcementDuration.value.round()}s',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.espresso,
              ),
            ),
            Slider(
              value: controller.announcementDuration.value,
              min: 10,
              max: 90,
              divisions: 16,
              activeColor: AppColors.butterGold,
              onChanged: (v) => controller.announcementDuration.value = v,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: controller.saveAnnouncement,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Save Announcement'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Homepage Hero Banner settings tab (matches shopify-custom admin/homepage-video).
class AdminHeroTab extends StatelessWidget {
  const AdminHeroTab({super.key, required this.controller});

  final AdminController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        constraints: const BoxConstraints(maxWidth: 680),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Homepage Hero Banner',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Customize your hero headline, subtitle, CTA label & Firebase Storage banner photo.',
              style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.cocoa,
              title: const Text(
                'Enable Hero Banner',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              value: controller.heroEnabled.value,
              onChanged: (v) => controller.heroEnabled.value = v,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.heroEyebrowCtrl,
              decoration: const InputDecoration(labelText: 'Eyebrow Badge'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.heroTitleCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Hero Headline'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.heroSubtitleCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Hero Subtitle'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.heroCtaCtrl,
              decoration: const InputDecoration(labelText: 'Primary CTA Label'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.heroPosterCtrl,
              decoration: const InputDecoration(
                labelText: 'Banner Image URL (Firebase Storage or asset)',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: controller.saveHero,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Save Banner Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
