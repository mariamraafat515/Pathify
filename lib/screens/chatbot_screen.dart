import 'dart:async' show unawaited;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/app_secrets.dart';
import '../data/chat_persistence_repository.dart';
import '../data/chatbot_repository.dart';
import '../data/models/chat_message.dart';
import '../data/models/chat_reference.dart';
import '../l10n/app_localizations.dart';
import '../widgets/chat_reference_chips.dart';
import '../widgets/chat_reference_picker_sheet.dart';
import '../widgets/typewriter_text.dart';

class _UiMessage {
  _UiMessage({
    required this.message,
    String? visibleText,
  }) : visibleText = visibleText ?? message.text;

  final ChatMessage message;
  String visibleText;

  bool get isAnimating => !message.isUser && visibleText.length < message.text.length;
}

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final List<_UiMessage> _messages = [];
  final TypewriterController _typewriter = TypewriterController();
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  bool _isLoading = false;
  bool _isLoadingHistory = false;
  String? _uid;
  ChatReference? _attachedReference;

  bool get _usesLocalAssistant =>
      !AppSecrets.useFirebaseVertexAi &&
      (!AppSecrets.useLiveGemini || AppSecrets.geminiApiKey.trim().isEmpty);

  bool get _isSignedIn => _uid != null;

  @override
  void initState() {
    super.initState();
    _uid = ChatPersistenceRepository.currentUid;
    _loadHistory();
  }

  @override
  void dispose() {
    _typewriter.dispose();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final uid = ChatPersistenceRepository.currentUid;
    if (uid == null) {
      _seedGreetingIfEmpty();
      return;
    }

    setState(() => _isLoadingHistory = true);
    try {
      final stored = await ChatPersistenceRepository.loadRecent(uid);
      if (!mounted) return;
      if (stored.isNotEmpty) {
        setState(() {
          _messages
            ..clear()
            ..addAll(stored.map((m) => _UiMessage(message: m)));
          _isLoadingHistory = false;
        });
        _scrollToBottom(jump: true);
      } else {
        setState(() => _isLoadingHistory = false);
        _seedGreetingIfEmpty();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingHistory = false);
      _seedGreetingIfEmpty();
    }
  }

  void _seedGreetingIfEmpty() {
    if (_messages.isNotEmpty || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _messages.add(
        _UiMessage(
          message: ChatMessage.greeting(
            id: 'local_greeting',
            text: l10n.chatbotGreeting,
            timestamp: DateTime.now(),
          ),
        ),
      );
    });
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final target = _scroll.position.maxScrollExtent;
      if (jump) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _cancelTypewriter() => _typewriter.cancel();

  void _startTypewriter(String messageId, String fullText) {
    final index = _messages.indexWhere((m) => m.message.id == messageId);
    if (index < 0) return;

    _typewriter.animate(
      text: fullText,
      onUpdate: (visible) {
        if (!mounted) return;
        setState(() => _messages[index].visibleText = visible);
        _scrollToBottom();
      },
      onComplete: () {
        if (!mounted) return;
        setState(() => _messages[index].visibleText = fullText);
        _scrollToBottom();
      },
    );
  }

  Future<void> _persistMessage(ChatMessage message) async {
    final uid = ChatPersistenceRepository.currentUid;
    if (uid == null || message.isGreeting) return;
    try {
      await ChatPersistenceRepository.saveMessage(uid, message);
    } catch (_) {}
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _isLoading) return;

    _cancelTypewriter();
    _ctrl.clear();

    final now = DateTime.now();
    final uid = ChatPersistenceRepository.currentUid;
    final userMsg = ChatMessage.user(
      id: uid != null
          ? ChatPersistenceRepository.newMessageId(uid)
          : 'local_${now.microsecondsSinceEpoch}',
      text: text,
      timestamp: now,
    );

    setState(() {
      _messages.add(_UiMessage(message: userMsg));
      _isLoading = true;
    });
    _scrollToBottom();
    unawaited(_persistMessage(userMsg));

    final historyBeforeReply = _messages
        .map((m) => m.message)
        .toList()
      ..removeLast();

    final attached = _attachedReference;
    final reply = await ChatbotRepository.instance.sendMessage(
      text,
      historyBeforeReply,
      attached: attached,
    );

    if (!mounted) return;

    if (attached != null) {
      setState(() => _attachedReference = null);
    }

    final assistantMsg = ChatMessage.assistant(
      id: uid != null
          ? ChatPersistenceRepository.newMessageId(uid)
          : 'local_${DateTime.now().microsecondsSinceEpoch}',
      text: reply.text,
      timestamp: DateTime.now(),
      references: reply.references,
    );

    setState(() {
      _messages.add(
        _UiMessage(message: assistantMsg, visibleText: ''),
      );
      _isLoading = false;
    });
    _scrollToBottom();
    unawaited(_persistMessage(assistantMsg));
    _startTypewriter(assistantMsg.id, reply.text);
  }

  Future<void> _pickReference() async {
    if (_isLoading) return;
    final picked = await ChatReferencePickerSheet.show(context);
    if (picked != null && mounted) {
      setState(() => _attachedReference = picked);
    }
  }

  Future<void> _clearChat() async {
    _cancelTypewriter();
    final uid = ChatPersistenceRepository.currentUid;
    if (uid != null) {
      try {
        await ChatPersistenceRepository.clearAll(uid);
      } catch (_) {}
    }
    if (!mounted) return;
    final greeting = AppLocalizations.of(context)!.chatbotGreeting;
    setState(() {
      _messages
        ..clear()
        ..add(
          _UiMessage(
            message: ChatMessage.greeting(
              id: 'local_greeting',
              text: greeting,
              timestamp: DateTime.now(),
            ),
          ),
        );
      _isLoading = false;
    });
  }

  String? _dateLabel(DateTime dt, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    if (day == today) return l10n.chatbotToday;
    if (day == today.subtract(const Duration(days: 1))) {
      return l10n.chatbotYesterday;
    }
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  bool _showDateSeparator(int index) {
    if (index == 0) return true;
    final prev = _messages[index - 1].message.timestamp;
    final curr = _messages[index].message.timestamp;
    return DateTime(prev.year, prev.month, prev.day) !=
        DateTime(curr.year, curr.month, curr.day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text('🤖', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.chatbotTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _isLoading
                        ? l10n.chatbotStatusThinking
                        : (_usesLocalAssistant
                            ? l10n.chatbotStatusOffline
                            : l10n.chatbotStatusOnline),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_rounded),
            tooltip: l10n.chatbotReferenceButtonTooltip,
            onPressed: _isLoading ? null : _pickReference,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            tooltip: l10n.chatbotClearTooltip,
            onPressed: _clearChat,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_usesLocalAssistant)
            _BannerStrip(
              icon: Icons.info_outline_rounded,
              color: const Color(0xFFFFF3CD),
              foreground: const Color(0xFF856404),
              message: l10n.chatbotOfflineBanner,
            ),
          if (!_isSignedIn)
            _BannerStrip(
              icon: Icons.cloud_off_outlined,
              color: AppColors.primary.withValues(alpha: 0.08),
              foreground: AppColors.primary,
              message: l10n.chatbotSignInBanner,
            ),
          Expanded(
            child: _isLoadingHistory
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.chatbotLoadingHistory,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : _messages.isEmpty
                    ? _EmptyChatState(
                        greeting: l10n.chatbotGreeting,
                        hint: l10n.chatbotInputHint,
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                        itemCount:
                            _messages.length + (_isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (_isLoading && index == _messages.length) {
                            return const _TypingIndicator();
                          }
                          final ui = _messages[index];
                          return Column(
                            children: [
                              if (_showDateSeparator(index))
                                _DateSeparator(
                                  label: _dateLabel(
                                        ui.message.timestamp,
                                        l10n,
                                      ) ??
                                      '',
                                ),
                              _MessageBubble(uiMessage: ui),
                            ],
                          );
                        },
                      ),
          ),
          if (_attachedReference != null)
            AttachedReferenceChip(
              reference: _attachedReference!,
              onClear: () => setState(() => _attachedReference = null),
            ),
          _InputRow(
            controller: _ctrl,
            isLoading: _isLoading,
            onSend: _send,
            onPickReference: _pickReference,
            hintText: l10n.chatbotInputHint,
            referenceTooltip: l10n.chatbotReferenceButtonTooltip,
          ),
        ],
      ),
    );
  }
}

// ── Banners & empty state ─────────────────────────────────────────────────────

class _BannerStrip extends StatelessWidget {
  const _BannerStrip({
    required this.icon,
    required this.color,
    required this.foreground,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final Color foreground;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: foreground, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState({required this.greeting, required this.hint});

  final String greeting;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text('🤖', style: TextStyle(fontSize: 36)),
            ),
            const SizedBox(height: 18),
            Text(
              greeting,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Color(0xFF1A1A2E),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.grey.shade300)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(child: Divider(color: Colors.grey.shade300)),
        ],
      ),
    );
  }
}

// ── Message Bubble ────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.uiMessage});

  final _UiMessage uiMessage;

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final message = uiMessage.message;
    final isUser = message.isUser;
    final textStyle = TextStyle(
      fontSize: 14.5,
      height: 1.45,
      color: isUser ? Colors.white : const Color(0xFF1A1A2E),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const _BotAvatar(),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.74,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: isUser ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isUser ? 20 : 6),
                      bottomRight: Radius.circular(isUser ? 6 : 20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      isUser
                          ? Text(message.text, style: textStyle)
                          : TypewriterText(
                              text: message.text,
                              visibleText: uiMessage.visibleText,
                              style: textStyle,
                            ),
                      if (!isUser &&
                          message.references.isNotEmpty &&
                          !uiMessage.isAnimating)
                        ChatReferenceChips(
                          references: message.references,
                          compact: true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            const _UserAvatar(),
          ],
        ],
      ),
    );
  }
}

class _BotAvatar extends StatelessWidget {
  const _BotAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      alignment: Alignment.center,
      child: const Text('🤖', style: TextStyle(fontSize: 17)),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar();

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 17,
      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
      child: Icon(
        Icons.person_rounded,
        size: 20,
        color: AppColors.primary.withValues(alpha: 0.85),
      ),
    );
  }
}

// ── Typing Indicator ──────────────────────────────────────────────────────────

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _dot1;
  late Animation<double> _dot2;
  late Animation<double> _dot3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _dot1 = _delayedOpacity(0.0);
    _dot2 = _delayedOpacity(0.3);
    _dot3 = _delayedOpacity(0.6);
  }

  Animation<double> _delayedOpacity(double delay) {
    return TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.3, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: ConstantTween(0.3),
        weight: 40,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(delay, (delay + 0.4).clamp(0.0, 1.0)),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const _BotAvatar(),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(6),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedDot(_dot1),
                const SizedBox(width: 5),
                _AnimatedDot(_dot2),
                const SizedBox(width: 5),
                _AnimatedDot(_dot3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedDot extends StatelessWidget {
  const _AnimatedDot(this.animation);
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) => Opacity(
        opacity: animation.value,
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// ── Input Row ─────────────────────────────────────────────────────────────────

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.controller,
    required this.isLoading,
    required this.onSend,
    required this.onPickReference,
    required this.hintText,
    required this.referenceTooltip,
  });

  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSend;
  final VoidCallback onPickReference;
  final String hintText;
  final String referenceTooltip;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Material(
                color: const Color(0xFFF0F2FA),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: isLoading ? null : onPickReference,
                  customBorder: const CircleBorder(),
                  child: Tooltip(
                    message: referenceTooltip,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.link_rounded,
                        color: isLoading
                            ? Colors.grey.shade400
                            : AppColors.primary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: !isLoading,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF0F2FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: BorderSide(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: isLoading
                    ? Colors.grey.shade300
                    : AppColors.primary,
                shape: const CircleBorder(),
                elevation: isLoading ? 0 : 2,
                shadowColor: AppColors.primary.withValues(alpha: 0.35),
                child: InkWell(
                  onTap: isLoading ? null : onSend,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      isLoading
                          ? Icons.hourglass_top_rounded
                          : Icons.send_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
