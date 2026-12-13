import 'package:material_ui/material_ui.dart';

import '../../models/drill.dart';
import '../../models/drill_store.dart';
import '../../models/shot_type.dart';
import '../../theme/app_colors.dart';
import 'history_view_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});

  final DrillStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final HistoryViewModel _vm = HistoryViewModel(widget.store);

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _delete(Drill drill) {
    final messenger = ScaffoldMessenger.of(context);
    _vm.delete(drill);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${drill.shootingSpot} Spot deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: _vm.restoreRecentlyDeleted,
          ),
        ),
      );
  }

  void _showDetails(Drill drill) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundSheet.of(context),
      builder: (_) => _DetailSheet(vm: _vm, drill: drill),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundSecondary.of(context),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) {
            if (_vm.isEmpty) {
              return const Column(
                children: [
                  Padding(padding: EdgeInsets.all(16), child: _Title()),
                  Expanded(child: _EmptyState()),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _vm.drills.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i == 0) return const _Title();
                final drill = _vm.drills[i - 1];
                return Dismissible(
                  key: ValueKey(drill.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => _delete(drill),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: AppColors.error.of(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.delete, color: AppColors.backgroundPrimary.of(context)),
                  ),
                  child: _HistoryRow(
                    vm: _vm,
                    drill: drill,
                    onTap: () => _showDetails(drill),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        'History',
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          color: AppColors.labelPrimary.of(context),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.vm,
    required this.drill,
    required this.onTap,
  });

  final HistoryViewModel vm;
  final Drill drill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.labelPrimary.of(context);
    final secondary = AppColors.labelSecondary.of(context);
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppColors.redGradient.of(context),
            AppColors.blueGradient.of(context),
          ],
        ),
      ),
      child: Material(
        color: AppColors.backgroundSecondary.of(context),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vm.spotTitle(drill),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vm.dateLine(drill),
                        style: TextStyle(fontSize: 15, color: secondary),
                      ),
                    ],
                  ),
                ),
                Text(
                  vm.accuracy(drill),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: secondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.vm, required this.drill});

  final HistoryViewModel vm;
  final Drill drill;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.labelPrimary.of(context);
    final secondary = AppColors.labelSecondary.of(context);
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 17, color: secondary)),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: primary,
            ),
          ),
        ],
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              vm.accuracy(drill),
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w800,
                color: primary,
              ),
            ),
            Text(
              '${vm.makesOfAttempts(drill)} · ${vm.spotTitle(drill)}',
              style: TextStyle(fontSize: 17, color: secondary),
            ),
            const SizedBox(height: 16),
            Image.asset(
              ShotType.spotImageAsset(
                drill.shootingSpot,
                Theme.of(context).brightness,
              ),
              height: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            row('Date', vm.fullDate(drill)),
            row('Duration', vm.duration(drill)),
            row('Attempts', '${drill.numberOfShots}'),
            row('Makes', '${drill.numberOfHits}'),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sports_basketball,
              size: 64,
              color: AppColors.labelSecondary.of(context),
            ),
            const SizedBox(height: 24),
            Text(
              'No Training Sessions Yet!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.labelPrimary.of(context),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Head over to the Drills tab to start your first session and begin tracking your progress.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.labelSecondary.of(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
