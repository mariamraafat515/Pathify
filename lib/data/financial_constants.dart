abstract final class FinancialConstants {
  static const int alexandriaLivingEgpPerYear = 48000;
  static const int cairoLivingEgpPerYear = 55000;
  static const int defaultLivingEgpPerYear = 45000;
  static const int transportEgpPerYear = 12000;

  static int livingCostForCity(String city) {
    final c = city.toLowerCase();
    if (c.contains('cairo')) return cairoLivingEgpPerYear;
    if (c.contains('alex')) return alexandriaLivingEgpPerYear;
    return defaultLivingEgpPerYear;
  }
}
