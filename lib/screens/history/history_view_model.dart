import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/drill.dart';
import '../../models/drill_statistics.dart';
import '../../models/drill_store.dart';
import '../../utils/format_time.dart';

class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel(this._store) {
    _store.addListener(_load);
    _load();
  }

  final DrillStore _store;
  List<Drill> _drills = [];

  /// One-slot undo: a new delete replaces it.
  Drill? _recentlyDeleted;

  List<Drill> get drills => _drills;
  bool get isEmpty => _drills.isEmpty;

  Future<void> _load() async {
    _drills = await _store.all();
    notifyListeners();
  }

  Future<void> delete(Drill drill) {
    _recentlyDeleted = drill;
    return _store.delete(drill.id);
  }

  /// Re-inserts the deleted drill with its original id and date.
  Future<void> restoreRecentlyDeleted() async {
    final d = _recentlyDeleted;
    if (d == null) return;
    _recentlyDeleted = null;
    await _store.insert(d);
  }

  String spotTitle(Drill d) => '${d.shootingSpot} Spot';

  String accuracy(Drill d) => DrillStatistics.accuracyPercent(d);

  String makesOfAttempts(Drill d) => '${d.numberOfHits}/${d.numberOfShots}';

  String duration(Drill d) => formatTime(d.time);

  String fullDate(Drill d) => DateFormat.yMMMd().add_jm().format(d.date);

  /// `Today, 08:30` / `Yesterday, 08:30` / full date.
  String dateLine(Drill d) {
    final date = d.date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final time = DateFormat.jm().format(date);
    if (day == today) return 'Today, $time';
    if (day == DateTime(today.year, today.month, today.day - 1)) {
      return 'Yesterday, $time';
    }
    return fullDate(d);
  }

  @override
  void dispose() {
    _store.removeListener(_load);
    super.dispose();
  }
}
