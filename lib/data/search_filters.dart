class SearchFilters {
  const SearchFilters({
    this.city,
    this.tuitionMin,
    this.tuitionMax,
    this.language,
  });

  final String? city;
  final int? tuitionMin;
  final int? tuitionMax;
  final String? language;

  static const none = SearchFilters();

  bool get hasActiveFilters =>
      (city != null && city!.isNotEmpty) ||
      tuitionMin != null ||
      tuitionMax != null ||
      (language != null && language!.isNotEmpty);

  SearchFilters copyWith({
    String? city,
    int? tuitionMin,
    int? tuitionMax,
    String? language,
    bool clearCity = false,
    bool clearTuitionMin = false,
    bool clearTuitionMax = false,
    bool clearLanguage = false,
  }) {
    return SearchFilters(
      city: clearCity ? null : (city ?? this.city),
      tuitionMin: clearTuitionMin ? null : (tuitionMin ?? this.tuitionMin),
      tuitionMax: clearTuitionMax ? null : (tuitionMax ?? this.tuitionMax),
      language: clearLanguage ? null : (language ?? this.language),
    );
  }
}
