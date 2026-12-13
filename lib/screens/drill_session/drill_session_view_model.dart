import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../models/drill.dart';
import '../../models/drill_store.dart';
import '../../models/shot_type.dart';

class DrillSessionViewModel extends ChangeNotifier {
  DrillSessionViewModel({
    required this.shotType,
    required this.spot,
    required this._store,
  }) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  final ShotType shotType;
  final String spot;
  final DrillStore _store;
  late final Timer _timer;

  /// Ordered attempt log, true = hit.
  final List<bool> _attempts = [];
  int _elapsed = 0;
  bool _isPaused = false;

  bool get isPaused => _isPaused;
  int get shots => _attempts.length;
  int get hits => _attempts.where((a) => a).length;
  bool get canUndo => _attempts.isNotEmpty;
  bool get canQuitImmediately => _attempts.isEmpty;
  String get counter => '$hits/$shots';

  String get timeText {
    final m = (_elapsed ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsed % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _tick() {
    if (_isPaused) return;
    _elapsed++;
    notifyListeners();
  }

  void recordHit() => _record(true);
  void recordMiss() => _record(false);

  void _record(bool hit) {
    if (_isPaused) return;
    _attempts.add(hit);
    notifyListeners();
  }

  void undo() {
    if (_attempts.isEmpty) return;
    _attempts.removeLast();
    notifyListeners();
  }

  void togglePause() {
    _isPaused = !_isPaused;
    notifyListeners();
  }

  Future<void> finish() {
    _timer.cancel();
    return _store.insert(
      Drill(
        id: const Uuid().v4(),
        shotType: shotType,
        numberOfShots: shots,
        numberOfHits: hits,
        time: _elapsed,
        shootingSpot: spot,
        date: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
