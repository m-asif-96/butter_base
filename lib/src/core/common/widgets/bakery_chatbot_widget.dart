import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';

/// Friendly automated bakery helper chatbot ("Ask Butter Bot"),
/// adapted from shopify-custom's "Ask Velli" widget.
class BakeryChatbotWidget extends StatefulWidget {
  const BakeryChatbotWidget({super.key});

  @override
  State<BakeryChatbotWidget> createState() => _BakeryChatbotWidgetState();
}

class _BotMessage {
  const _BotMessage({required this.text, required this.isUser});
  final String text;
  final bool isUser;
}

class _BakeryChatbotWidgetState extends State<BakeryChatbotWidget> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _open = false;

  final List<_BotMessage> _messages = [
    const _BotMessage(
      text:
          'Assalam-o-Alaikum! I\'m Butter Bot. Ask me about custom cakes, flavors, delivery, or payments!',
      isUser: false,
    ),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _replyFor(String query) {
    final q = query.toLowerCase();
    if (q.contains('custom') || q.contains('design') || q.contains('theme')) {
      return 'For custom cakes, tap "Custom Cake" in the menu or WhatsApp us your inspiration picture on ${AppConstants.phoneDisplay}. Please place custom cake orders at least 48 hours ahead!';
    }
    if (q.contains('delivery') || q.contains('charge') || q.contains('ship')) {
      return 'We deliver fresh treats carefully packed right to your door. Delivery charges depend on your area — confirm your exact quote on WhatsApp or at checkout.';
    }
    if (q.contains('early') || q.contains('time') || q.contains('notice')) {
      return 'Cupcakes, brownies & cookies can often be arranged with 24 hours notice. Celebration & custom cakes need at least 48 hours advance booking.';
    }
    if (q.contains('payment') || q.contains('cod') || q.contains('card')) {
      return 'We accept Cash on Delivery (COD), or JazzCash transfer to ${AppConstants.jazzcashNumber} — just WhatsApp us the receipt. Custom cakes need advance payment by JazzCash.';
    }
    return 'Great question! For the fastest help from our baker, tap the WhatsApp button below (${AppConstants.phoneDisplay}).';
  }

  void _send([String? preset]) {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_BotMessage(text: text, isUser: true));
      _messages.add(_BotMessage(text: _replyFor(text), isUser: false));
      _inputController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse(AppConstants.whatsappUrl());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_open)
          Container(
            width: 320,
            height: 410,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderStrong),
              boxShadow: [
                BoxShadow(
                  color: AppColors.espresso.withValues(alpha: 0.16),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.espresso,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(19),
                    ),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.butterYellow,
                        child: Icon(
                          Icons.bakery_dining_rounded,
                          size: 18,
                          color: AppColors.espresso,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hi, I\'m Butter Bot!',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Quick bakery answers',
                              style: TextStyle(
                                color: AppColors.biscuit,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _open = false),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final m = _messages[index];
                      return Align(
                        alignment: m.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          constraints: const BoxConstraints(maxWidth: 235),
                          decoration: BoxDecoration(
                            color: m.isUser
                                ? AppColors.butterYellow
                                : AppColors.surfaceWarm,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            m.text,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.38,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: AppConstants.botQuickQuestions.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final q = AppConstants.botQuickQuestions[index];
                      return ActionChip(
                        label: Text(
                          q,
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: AppColors.butterTint,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        onPressed: () => _send(q),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          onSubmitted: (_) => _send(),
                          style: const TextStyle(fontSize: 12.5),
                          decoration: const InputDecoration(
                            hintText: 'Ask me a question...',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        onPressed: _send,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.cocoa,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(36, 36),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 17),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: _openWhatsApp,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: const BoxDecoration(
                      color: AppColors.successSoft,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(19),
                      ),
                    ),
                    child: const Text(
                      'Talk to our baker on WhatsApp ↗',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Material(
          color: AppColors.cocoa,
          borderRadius: BorderRadius.circular(28),
          elevation: 6,
          shadowColor: AppColors.espresso.withValues(alpha: 0.3),
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bakery_dining_rounded,
                    color: AppColors.butterYellow,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _open ? 'Close' : 'Ask Butter Bot',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
