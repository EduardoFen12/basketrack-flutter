import 'shot_type.dart';

class Drill {
  const Drill({
    required this.id,
    required this.shotType,
    required this.numberOfShots,
    required this.numberOfHits,
    required this.time,
    required this.shootingSpot,
    required this.date,
  });

  final String id;
  final ShotType shotType;
  final int numberOfShots;
  final int numberOfHits;

  /// Duration in seconds, excluding paused time.
  final int time;
  final String shootingSpot;
  final DateTime date;

  Map<String, Object?> toMap() => {
        'id': id,
        'shotType': shotType.storageValue,
        'numberOfShots': numberOfShots,
        'numberOfHits': numberOfHits,
        'time': time,
        'shootingSpot': shootingSpot,
        'date': date.toUtc().toIso8601String(),
      };

  factory Drill.fromMap(Map<String, Object?> m) => Drill(
        id: m['id']! as String,
        shotType: ShotType.fromStorage(m['shotType']! as String),
        numberOfShots: m['numberOfShots']! as int,
        numberOfHits: m['numberOfHits']! as int,
        time: m['time']! as int,
        shootingSpot: m['shootingSpot']! as String,
        date: DateTime.parse(m['date']! as String),
      );
}
