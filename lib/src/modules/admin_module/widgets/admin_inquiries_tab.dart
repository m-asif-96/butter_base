import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../controller/admin_controller.dart';

/// Corporate / bulk order inquiries submitted from `/corporate`.
class AdminInquiriesTab extends StatelessWidget {
  const AdminInquiriesTab({super.key, required this.controller});

  final AdminController controller;

  static const _statuses = {
    'new': 'New',
    'contacted': 'Contacted',
    'closed': 'Closed',
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.inquiries;
      if (list.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(40),
          child: Center(
            child: Text(
              'No corporate inquiries yet.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        );
      }
      return Column(
        children: [
          for (final inq in list)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: inq.status == 'new'
                      ? AppColors.butterGold
                      : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        inq.company,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.espresso,
                        ),
                      ),
                      Text(
                        'Received ${AppFormatters.shortDate(inq.createdAt)}',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 28,
                    runSpacing: 8,
                    children: [
                      _kv('Contact', inq.contactName),
                      _kv('Phone', inq.phone),
                      if (inq.email.isNotEmpty) _kv('Email', inq.email),
                      _kv('City', inq.city),
                      _kv('Quantity', inq.quantity),
                      _kv('Event date', inq.eventDate),
                      if (inq.budget.isNotEmpty) _kv('Budget', inq.budget),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(inq.details),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 180,
                        child: DropdownButtonFormField<String>(
                          initialValue: _statuses.containsKey(inq.status)
                              ? inq.status
                              : 'new',
                          isDense: true,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                            isDense: true,
                          ),
                          items: [
                            for (final e in _statuses.entries)
                              DropdownMenuItem(
                                value: e.key,
                                child: Text(e.value),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) controller.setInquiryStatus(inq, v);
                          },
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => controller.whatsappInquiry(inq),
                        icon: const Icon(Icons.chat_rounded, size: 16),
                        label: const Text('WhatsApp'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }

  Widget _kv(String k, String v) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            k.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          Text(v, style: const TextStyle(color: AppColors.espresso)),
        ],
      );
}
