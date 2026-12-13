import 'dart:ui' show Brightness;

enum ShotType {
  threePoint('3 Point', '3 Point', 'three_point', [
    'T1',
    'T2',
    'T3',
    'T4',
    'T5',
  ]),
  midRange('Mid Range', 'Mid Range', 'mid_range', [
    'M1',
    'M2',
    'M3',
    'M4',
    'M5',
  ]),
  paint('Paint', 'Paint', 'paint', ['P1', 'P2', 'P3', 'P4']);

  const ShotType(this.storageValue, this.label, this._imageName, this.spots);

  /// Persisted string. Frozen (INV-2): never change.
  final String storageValue;
  final String label;
  final String _imageName;
  final List<String> spots;

  String get imageAsset => 'assets/images/shot_types/$_imageName.jpg';

  static ShotType fromStorage(String value) =>
      values.firstWhere((t) => t.storageValue == value);

  /// Image for a spot code such as `T3`.
  static String spotImageAsset(String spot, Brightness brightness) =>
      'assets/images/spots/${spot.toLowerCase()}_${brightness == Brightness.dark ? 'dark' : 'light'}.png';
}
