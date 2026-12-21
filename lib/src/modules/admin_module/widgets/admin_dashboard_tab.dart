import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../controller/admin_controller.dart';
import 'admin_status_badge.dart';

/// Admin Dashboard matching shopify-custom admin/dashboard.blade.php.
class AdminDashboardTab extends StatelessWidget {
  const AdminDashboardTab({super.key, required this.controller});

  final AdminController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.categories.isEmpty || controller.products.isEmpty) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.butterTint,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.butterYellow),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 14,
                runSpacing: 10,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_upload_outlined, color: AppColors.cocoa),
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'Firestore is empty! Seed all 6 Butter Base categories, 8 starter products, announcement & hero banner in 1 click.',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.espresso,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: controller.seedStarterCatalog,
                    icon: const Icon(Icons.auto_awesome, size: 17),
                    label: const Text('Seed Starter Catalog'),
                  ),
                ],
              ),
            ),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 920 ? 4 : (w >= 540 ? 2 : 1);
              const spacing = 14.0;
              final cardW = (w - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: cardW,
                    child: _kpiCard(
                      label: 'Total Products',
                      value: '${controller.totalProducts}',
                      icon: Icons.inventory_2_outlined,
                      accent: AppColors.cocoa,
                    ),
                  ),
                  SizedBox(
                    width: cardW,
                    child: _kpiCard(
                      label: 'Low Stock (< 5)',
                      value: '${controller.lowStockCount}',
                      icon: Icons.warning_amber_rounded,
                      accent: AppColors.warning,
                    ),
                  ),
                  SizedBox(
                    width: cardW,
                    child: _kpiCard(
                      label: 'Total Orders',
                      value: '${controller.totalOrders}',
                      subtitle: '${controller.pendingOrders} pending',
                      icon: Icons.shopping_bag_outlined,
                      accent: AppColors.strawberry,
                    ),
                  ),
                  SizedBox(
                    width: cardW,
                    child: _kpiCard(
                      label: 'Revenue (Paid)',
                      value: AppFormatters.price(controller.paidRevenue),
                      icon: Icons.payments_outlined,
                      accent: AppColors.success,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 26),

          // Recent Orders panel
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Orders',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.espresso,
                        ),
                      ),
                      TextButton(
                        onPressed: () => controller.selectTab(AdminTab.orders),
                        child: const Text('View all'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (controller.orders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(36),
                    child: Center(
                      child: Text(
                        'No orders yet.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  )
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Order')),
                        DataColumn(label: Text('Customer')),
                        DataColumn(label: Text('Total')),
                        DataColumn(label: Text('Payment')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Date')),
                      ],
                      rows: controller.orders.take(6).map((o) {
                        return DataRow(
                          cells: [
                            DataCell(
                              InkWell(
                                onTap: () => controller.openOrderDetail(o),
                                child: Text(
                                  o.orderNumber,
                                  style: const TextStyle(
                                    color: AppColors.cocoa,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(Text(o.customerName)),
                            DataCell(Text(AppFormatters.price(o.total))),
                            DataCell(AdminStatusBadge(status: o.paymentStatus)),
                            DataCell(AdminStatusBadge(status: o.status)),
                            DataCell(Text(AppFormatters.shortDate(o.createdAt))),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _kpiCard({
    required String label,
    required String value,
    String? subtitle,
    required IconData icon,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.espresso,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
