import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models/feedback_entry.dart';

/// Smooth infinite horizontal scroll — duplicated strip loops seamlessly.
class HomeFeedbackCarousel extends StatefulWidget {
  const HomeFeedbackCarousel({super.key, required this.entries});

  final List<FeedbackEntry> entries;

  @override
  State<HomeFeedbackCarousel> createState() => _HomeFeedbackCarouselState();
}

class _HomeFeedbackCarouselState extends State<HomeFeedbackCarousel> {
  static const double _gap = 12;
  /// Pixels advanced per tick (~0.6 @ 16ms ≈ 37 px/s).
  static const double _deltaPx = 0.58;
  static const Duration _tick = Duration(milliseconds: 16);

  final ScrollController _scrollController = ScrollController();
  Timer? _timer;
  double _cycleWidth = 0;

  String get _entriesKey =>
      widget.entries.map((e) => e.id).join('|');

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_tick, _onTick);
  }

  @override
  void didUpdateWidget(HomeFeedbackCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldKey = oldWidget.entries.map((e) => e.id).join('|');
    if (oldKey != _entriesKey && _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _onTick(Timer timer) {
    if (!mounted || !_scrollController.hasClients || _cycleWidth <= 0) return;
    var next = _scrollController.offset + _deltaPx;
    while (next >= _cycleWidth) {
      next -= _cycleWidth;
    }
    _scrollController.jumpTo(next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final len = widget.entries.length;
    if (len == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final cardW = (maxW * 0.86).clamp(260.0, 380.0);
        final newCycle = len * (cardW + _gap);
        if ((newCycle - _cycleWidth).abs() > 0.5) {
          _cycleWidth = newCycle;
        }

        return SizedBox(
          height: 228,
          child: ClipRect(
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: len * 2,
              itemBuilder: (context, index) {
                final entry = widget.entries[index % len];
                return SizedBox(
                  width: cardW + _gap,
                  child: Padding(
                    padding: const EdgeInsets.only(right: _gap),
                    child: SizedBox(
                      width: cardW,
                      child: _FeedbackSlide(entry: entry),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _FeedbackSlide extends StatelessWidget {
  const _FeedbackSlide({required this.entry});

  final FeedbackEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            entry.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D1B3E),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < entry.stars;
              return Icon(
                filled ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 22,
                color: filled ? const Color(0xFFFFB800) : const Color(0xFFD0D0D0),
              );
            }),
          ),
          const Spacer(),
          Text(
            entry.review,
            textAlign: TextAlign.center,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF555555),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
