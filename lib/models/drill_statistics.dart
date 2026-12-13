import 'drill.dart';

class DrillStatistics {
  const DrillStatistics._();

  /// Hits / shots in 0.0-1.0; 0.0 when no shots (INV-3).
  static double accuracy(Drill d) =>
      d.numberOfShots == 0 ? 0.0 : d.numberOfHits / d.numberOfShots;

  /// e.g. `67%`.
  static String accuracyPercent(Drill d) => '${(accuracy(d) * 100).round()}%';
}
