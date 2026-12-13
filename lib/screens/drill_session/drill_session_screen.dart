import 'package:material_ui/material_ui.dart';

import '../../models/drill_store.dart';
import '../../models/shot_type.dart';
import '../../theme/app_colors.dart';

/// Placeholder until T-004.
class DrillSessionScreen extends StatelessWidget {
  const DrillSessionScreen({
    super.key,
    required this.shotType,
    required this.spot,
    required this.store,
  });

  final ShotType shotType;
  final String spot;
  final DrillStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundPrimary.of(context),
        foregroundColor: AppColors.labelPrimary.of(context),
      ),
      body: Center(
        child: Text(
          '${shotType.label} · $spot',
          style: TextStyle(
            fontSize: 28,
            color: AppColors.labelPrimary.of(context),
          ),
        ),
      ),
    );
  }
}
