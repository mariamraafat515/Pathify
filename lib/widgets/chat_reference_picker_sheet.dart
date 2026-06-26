import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/chat_reference_catalog.dart';
import '../data/models/chat_reference.dart';
import '../l10n/app_localizations.dart';
import '../utils/chat_reference_navigation.dart';

/// Bottom sheet to pick a Pathify college, university, internship, or article.
class ChatReferencePickerSheet extends StatefulWidget {
  const ChatReferencePickerSheet({super.key});

  static Future<ChatReference?> show(BuildContext context) {
    return showModalBottomSheet<ChatReference>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ChatReferencePickerSheet(),
    );
  }

  @override
  State<ChatReferencePickerSheet> createState() =>
      _ChatReferencePickerSheetState();
}

class _ChatReferencePickerSheetState extends State<ChatReferencePickerSheet> {
  final TextEditingController _search = TextEditingController();
  List<ChatReference> _results = ChatReferenceCatalog.all.take(40).toList();

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchChanged);
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _results = ChatReferenceCatalog.search(_search.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) {
          return DecoratedBox(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.chatbotReferencePickerTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _search,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: l10n.chatbotReferenceSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: const Color(0xFFF0F2FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _results.isEmpty
                      ? Center(
                          child: Text(
                            l10n.chatbotReferenceEmpty,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                          itemCount: _results.length,
                          itemBuilder: (context, index) {
                            final ref = _results[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppColors.primary.withValues(alpha: 0.1),
                                child: Icon(
                                  iconForReferenceType(ref.type),
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                ref.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.5,
                                ),
                              ),
                              subtitle: ref.subtitle != null
                                  ? Text(
                                      ref.subtitle!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  : null,
                              onTap: () => Navigator.pop(context, ref),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
