import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/common/widgets/store_page_shell.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/delivery_zones.dart';
import '../../../core/models/storefront_models.dart';
import '../../../core/utils/delivery_schedule.dart';
import '../../../core/utils/responsive_layout.dart';

class CorporateController extends StoreShellController {
  final formKey = GlobalKey<FormState>();
  final company = TextEditingController();
  final contactName = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final quantity = TextEditingController();
  final budget = TextEditingController();
  final details = TextEditingController();

  final city = 'Islamabad'.obs;
  final eventDate = Rxn<DateTime>();
  final isSubmitting = false.obs;
  final submitted = false.obs;
  final dateError = ''.obs;

  String? required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  String? validatePhone(String? v) =>
      (v ?? '').replaceAll(RegExp(r'[^0-9+]'), '').length < 10
          ? 'Enter a valid phone / WhatsApp number'
          : null;

  Future<void> pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: eventDate.value ?? now.add(const Duration(days: 3)),
      firstDate: now.add(const Duration(days: 2)),
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) {
      eventDate.value = picked;
      dateError.value = '';
    }
  }

  Future<void> submit() async {
    final ok = formKey.currentState?.validate() ?? false;
    if (eventDate.value == null) dateError.value = 'Please choose the event date';
    if (!ok || eventDate.value == null) return;
    isSubmitting.value = true;
    try {
      final inquiry = CorporateInquiryModel(
        company: company.text.trim(),
        contactName: contactName.text.trim(),
        phone: phone.text.trim(),
        email: email.text.trim(),
        city: city.value,
        quantity: quantity.text.trim(),
        eventDate: DeliverySchedule.isoDate(eventDate.value!),
        budget: budget.text.trim(),
        details: details.text.trim(),
        createdAt: DateTime.now(),
      );
      await api.submitCorporateInquiry(inquiry);
      submitted.value = true;
      scrollToTop();
    } catch (_) {
      Get.snackbar(
        'Could not send',
        'Please try again, or message us on WhatsApp.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> whatsapp() async {
    final uri = Uri.parse(AppConstants.whatsappUrl(
      'Hi Butter Base! I would like a corporate / bulk order quote.',
    ));
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void onClose() {
    for (final c in [company, contactName, phone, email, quantity, budget, details]) {
      c.dispose();
    }
    super.onClose();
  }
}

/// `/corporate` — bulk & corporate order inquiry form.
class CorporateView extends GetView<CorporateController> {
  const CorporateView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    return StorePageShell(
      controller: controller,
      child: Obx(() {
        if (controller.submitted.value) return _thanks();
        final form = _form(context);
        final intro = _intro();
        return isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: intro),
                  const SizedBox(width: 32),
                  Expanded(flex: 6, child: form),
                ],
              )
            : Column(children: [intro, const SizedBox(height: 24), form]);
      }),
    );
  }

  Widget _intro() {
    const points = [
      'Branded cupcakes, brownies & cookie boxes',
      'Office celebrations, launches & client gifting',
      'Wedding, mehndi & event dessert tables',
      'Custom packaging with your logo',
      'Delivery across Rawalpindi & Islamabad',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Corporate & Bulk Orders',
          style: GoogleFonts.playfairDisplay(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.espresso,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Tell us about your event and we will send a tailored quote within one working day.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 18),
        for (final p in points)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 18, color: AppColors.success),
                const SizedBox(width: 8),
                Expanded(child: Text(p)),
              ],
            ),
          ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: controller.whatsapp,
          icon: const Icon(Icons.chat_rounded, size: 18),
          label: const Text('Prefer WhatsApp? Chat with us'),
        ),
      ],
    );
  }

  Widget _form(BuildContext context) {
    final c = controller;
    Widget row(Widget a, Widget b) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: a),
            const SizedBox(width: 12),
            Expanded(child: b),
          ],
        );
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: c.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(
              TextFormField(
                controller: c.company,
                decoration: const InputDecoration(labelText: 'Company / Organisation *'),
                validator: (v) => c.required(v, 'Company'),
              ),
              TextFormField(
                controller: c.contactName,
                decoration: const InputDecoration(labelText: 'Contact Person *'),
                validator: (v) => c.required(v, 'Contact person'),
              ),
            ),
            const SizedBox(height: 14),
            row(
              TextFormField(
                controller: c.phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone / WhatsApp *'),
                validator: c.validatePhone,
              ),
              TextFormField(
                controller: c.email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email (optional)'),
                validator: (v) => (v ?? '').trim().isEmpty || GetUtils.isEmail(v!.trim())
                    ? null
                    : 'Enter a valid email',
              ),
            ),
            const SizedBox(height: 14),
            row(
              DropdownButtonFormField<String>(
                initialValue: c.city.value,
                decoration: const InputDecoration(labelText: 'City *'),
                items: [
                  for (final city in DeliveryZones.cities)
                    DropdownMenuItem(value: city, child: Text(city)),
                ],
                onChanged: (v) => c.city.value = v ?? c.city.value,
              ),
              TextFormField(
                controller: c.quantity,
                decoration: const InputDecoration(
                  labelText: 'Quantity / Guests *',
                  hintText: 'e.g. 150 cupcakes, 80 guests',
                ),
                validator: (v) => c.required(v, 'Quantity'),
              ),
            ),
            const SizedBox(height: 14),
            row(
              InkWell(
                onTap: () => c.pickDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Event / Delivery Date *',
                    errorText: c.dateError.value.isEmpty ? null : c.dateError.value,
                    suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                  child: Text(
                    c.eventDate.value == null
                        ? 'Choose date'
                        : DeliverySchedule.isoDate(c.eventDate.value!),
                  ),
                ),
              ),
              TextFormField(
                controller: c.budget,
                decoration: const InputDecoration(
                  labelText: 'Budget (optional)',
                  hintText: 'e.g. Rs. 50,000',
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: c.details,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(
                labelText: 'What do you need? *',
                hintText: 'Items, flavours, branding/logo, packaging, dietary needs…',
              ),
              validator: (v) => c.required(v, 'Details'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: c.isSubmitting.value ? null : c.submit,
                child: Text(c.isSubmitting.value ? 'Sending…' : 'Request Quote'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thanks() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.mark_email_read_rounded,
                  size: 56, color: AppColors.success),
              const SizedBox(height: 14),
              Text(
                'Thank you! We received your request.',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Our team will call or WhatsApp you within one working day.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: controller.goToHome,
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      );
}
