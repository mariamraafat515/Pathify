class ProfanityFilter {
  static const _badWords = <String>{
    // English
    'fuck', 'shit', 'ass', 'bitch', 'bastard', 'crap', 'piss',
    'cock', 'dick', 'pussy', 'whore', 'slut', 'cunt', 'nigger', 'faggot',
    // Arabic
    'كس', 'زب', 'شرموطة', 'عاهرة', 'خول', 'عير', 'طيز', 'منيوك',
  };

  // Splits on whitespace and punctuation so "classic" does not match "ass".
  static bool containsProfanity(String text) {
    final words = text
        .toLowerCase()
        .split(RegExp(r'[\s\.,!?;:()\[\]]+'))
        .where((w) => w.isNotEmpty)
        .toSet();
    for (final word in _badWords) {
      if (words.contains(word)) return true;
    }
    return false;
  }
}
