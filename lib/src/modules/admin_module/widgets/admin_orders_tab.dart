import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/order_model.dart';
import '../../../core/utils/formatters.dart';
import '../controller/admin_controller.dart';
import 'admin_status_badge.dart';

/// Admin Orders list + inline Order Detail view matching shopify-custom orders & order-detail.
class AdminOrdersTab extends StatelessWidget {
  const AdminOrdersTab({super.key, required this.controller});

  final AdminController controller;

  static const _statuses = [
    'all',
    'pending',
    'confirmed',
    'baking',
    'delivered',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final detail = controller.selectedOrder.value;
      if (detail != null) {
        return _buildOrderDetail(detail);
      }

      final list = controller.filteredOrders;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _statuses.map((s) {
              final active = controller.orderStatusFilter.value == s;
              return ChoiceChip(
                selected: active,
                selectedColor: AppColors.butterYellow,
                showCheckmark: false,
                label: Text(
                  s.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.espresso,
                  ),
                ),
                onSelected: (_) => controller.orderStatusFilter.value = s,
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: list.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No orders match this filter.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Order #')),
                        DataColumn(label: Text('Customer')),
                        DataColumn(label: Text('City')),
                        DataColumn(label: Text('Total')),
                        DataColumn(label: Text('Payment')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: list.map((o) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                o.orderNumber,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.espresso,
                                ),
                              ),
                            ),
                            DataCell(Text(o.customerName)),
                            DataCell(Text(o.city)),
                            DataCell(Text(AppFormatters.price(o.total))),
                            DataCell(AdminStatusBadge(status: o.paymentStatus)),
                            DataCell(AdminStatusBadge(status: o.status)),
                            DataCell(
                              TextButton(
                                onPressed: () => controller.openOrderDetail(o),
                                child: const Text('View'),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      );
    });
  }

  Widget _buildOrderDetail(OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: controller.closeOrderDetail,
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: const Text('Back to Orders'),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 14,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.espresso,
                        ),
                      ),
                      Text(
                        'Placed ${AppFormatters.shortDate(order.createdAt)}',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AdminStatusBadge(status: order.status),
                      AdminStatusBadge(status: order.paymentStatus),
                      ElevatedButton.icon(
                        onPressed: () => controller.whatsappCustomer(order),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.whatsapp,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.chat_rounded, size: 16),
                        label: const Text('WhatsApp Customer'),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 28),
              Wrap(
                spacing: 32,
                runSpacing: 14,
                children: [
                  _infoBlock('Customer', order.customerName),
                  _infoBlock('Phone / WhatsApp', order.phone),
                  _infoBlock('Address', '${order.address}, ${order.city}'),
                  _infoBlock('Payment Method', order.paymentMethodLabel),
                  if (order.deliveryDate.isNotEmpty)
                    _infoBlock(
                      'Delivery',
                      '${order.deliveryDate}  •  ${order.deliverySlot}',
                    ),
                ],
              ),
              if (order.giftNote.isNotEmpty) ...[
                const SizedBox(height: 12),
                _infoBlock('Gift Note', order.giftNote),
              ],
              if (order.deliveryNote.isNotEmpty) ...[
                const SizedBox(height: 12),
                _infoBlock('Delivery Note', order.deliveryNote),
              ],
              const Divider(height: 28),
              const Text(
                'UPDATE STATUS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<String>(
                      initialValue: order.status,
                      decoration: const InputDecoration(
                        labelText: 'Order Status',
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('Pending'),
                        ),
                        DropdownMenuItem(
                          value: 'confirmed',
                          child: Text('Confirmed'),
                        ),
                        DropdownMenuItem(
                          value: 'baking',
                          child: Text('Baking'),
                        ),
                        DropdownMenuItem(
                          value: 'delivered',
                          child: Text('Delivered'),
                        ),
                        DropdownMenuItem(
                          value: 'cancelled',
                          child: Text('Cancelled'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          controller.updateOrderStatus(order, status: v);
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<String>(
                      initialValue: order.paymentStatus,
                      decoration: const InputDecoration(
                        labelText: 'Payment Status',
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'unpaid',
                          child: Text('Unpaid'),
                        ),
                        DropdownMenuItem(value: 'paid', child: Text('Paid')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          controller.updateOrderStatus(order, paymentStatus: v);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              const Text(
                'ITEMS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nameSnapshot,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.espresso,
                              ),
                            ),
                            Text(
                              'Qty ${item.quantity} × ${AppFormatters.price(item.priceSnapshot)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (item.optionsLabel.isNotEmpty)
                              Text(
                                item.optionsLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.strawberry,
                                ),
                              ),
                            if ((item.cakeMessage ?? '').isNotEmpty)
                              Text(
                                'On cake: "${item.cakeMessage}"',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.espresso,
                                ),
                              ),
                            if (item.customNote != null &&
                                item.customNote!.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(top: 5),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.butterTint,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.customNote!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.espresso,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        AppFormatters.price(item.subtotal),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Order Total',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    AppFormatters.price(order.total),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.espresso,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoBlock(String label, String value) {
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.espresso,
            ),
          ),
        ],
      ),
    );
  }
}
