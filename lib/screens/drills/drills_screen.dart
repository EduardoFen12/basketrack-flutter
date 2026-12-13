import 'package:material_ui/material_ui.dart';

import '../../models/drill_store.dart';
import '../../models/shot_type.dart';
import '../../theme/app_colors.dart';
import '../spot_selection/spot_selection_screen.dart';

class DrillsScreen extends StatelessWidget {
  const DrillsScreen({super.key, required this.store});

  final DrillStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Drills',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AppColors.labelPrimary.of(context),
              ),
            ),
            const SizedBox(height: 16),
            for (final type in ShotType.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _ShotTypeCard(
                  shotType: type,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SpotSelectionScreen(shotType: type, store: store),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShotTypeCard extends StatelessWidget {
  const _ShotTypeCard({required this.shotType, required this.onTap});

  final ShotType shotType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 202,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            colors: [
              AppColors.redGradient.of(context),
              AppColors.blueGradient.of(context),
            ],
          ),
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.backgroundPrimary.of(context),
            borderRadius: BorderRadius.circular(22),
            image: DecorationImage(
              image: AssetImage(shotType.imageAsset),
              fit: BoxFit.cover,
              opacity: 0.25,
            ),
          ),
          child: Text(
            shotType.label,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: AppColors.labelPrimary.of(context),
            ),
          ),
        ),
      ),
    );
  }
}
