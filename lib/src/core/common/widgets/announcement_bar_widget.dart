import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../constants/app_colors.dart';
import '../../models/storefront_models.dart';

/// Top scrolling announcement marquee bar with play/pause control (matches shopify-custom).
class AnnouncementBarWidget extends StatefulWidget {
  const AnnouncementBarWidget({super.key, required this.announcement});

  final AnnouncementModel announcement;

  @override
  State<AnnouncementBarWidget> createState() => _AnnouncementBarWidgetState();
}

class _AnnouncementBarWidgetState extends State<AnnouncementBarWidget>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final Ticker _ticker;
  bool _paused = false;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    if (_paused || !_scrollController.hasClients) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt <= 0 || dt > 0.2) return;

    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) return;

    final nextOffset = _scrollController.offset + (38.0 * dt);
    if (nextOffset >= maxExtent / 2) {
      _scrollController.jumpTo(nextOffset - (maxExtent / 2));
    } else {
      _scrollController.jumpTo(nextOffset);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.announcement.enabled ||
        widget.announcement.message.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 38,
      color: AppColors.espresso,
      child: Row(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 8,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        size: 13,
                        color: AppColors.butterYellow,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.announcement.message,
                        style: const TextStyle(
                          color: AppColors.textOnDark,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            width: 40,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.espresso,
              border: Border(left: BorderSide(color: Color(0xFF4A3122))),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              tooltip: _paused ? 'Play announcement' : 'Pause announcement',
              icon: Icon(
                _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                color: AppColors.butterYellow,
                size: 18,
              ),
              onPressed: () => setState(() => _paused = !_paused),
            ),
          ),
        ],
      ),
    );
  }
}
