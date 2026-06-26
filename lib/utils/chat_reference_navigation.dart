import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models/chat_reference.dart';

void openChatReference(BuildContext context, ChatReference ref) {
  switch (ref.type) {
    case ChatReferenceType.college:
      context.push('/college/${ref.id}');
    case ChatReferenceType.arabInstitution:
      context.push('/arab-institution/${ref.id}');
    case ChatReferenceType.internship:
      context.push('/internship/${ref.id}');
    case ChatReferenceType.careerInsight:
      context.push('/career-insight/${ref.id}');
  }
}

IconData iconForReferenceType(ChatReferenceType type) {
  switch (type) {
    case ChatReferenceType.college:
      return Icons.school_rounded;
    case ChatReferenceType.arabInstitution:
      return Icons.account_balance_rounded;
    case ChatReferenceType.internship:
      return Icons.work_outline_rounded;
    case ChatReferenceType.careerInsight:
      return Icons.insights_rounded;
  }
}
