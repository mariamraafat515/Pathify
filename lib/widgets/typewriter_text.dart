import 'dart:async';

import 'package:flutter/material.dart';

/// Reveals [text] progressively (ChatGPT-style). Call [onComplete] when done.
/// [cancelToken] increments to abort an in-flight animation.
class TypewriterController {
  int cancelToken = 0;
  Timer? _timer;

  void dispose() {
    cancel();
    _timer?.cancel();
  }

  void cancel() {
    cancelToken++;
    _timer?.cancel();
    _timer = null;
  }

  void animate({
    required String text,
    required void Function(String visible) onUpdate,
    required VoidCallback onComplete,
    Duration tick = const Duration(milliseconds: 16),
    int charsPerTick = 2,
  }) {
    cancel();
    final token = cancelToken;
    if (text.isEmpty) {
      onUpdate('');
      onComplete();
      return;
    }

    var index = 0;
    _timer = Timer.periodic(tick, (timer) {
      if (token != cancelToken) {
        timer.cancel();
        return;
      }
      index = (index + charsPerTick).clamp(0, text.length);
      onUpdate(text.substring(0, index));
      if (index >= text.length) {
        timer.cancel();
        _timer = null;
        if (token == cancelToken) onComplete();
      }
    });
  }
}

/// Displays [text] with optional partial [visibleText] during typewriter reveal.
class TypewriterText extends StatelessWidget {
  const TypewriterText({
    super.key,
    required this.text,
    required this.visibleText,
    required this.style,
  });

  final String text;
  final String visibleText;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final showCursor = visibleText.length < text.length;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: visibleText, style: style),
          if (showCursor)
            TextSpan(
              text: '▍',
              style: style.copyWith(
                color: style.color?.withValues(alpha: 0.45),
                fontSize: (style.fontSize ?? 14) * 0.92,
              ),
            ),
        ],
      ),
    );
  }
}
