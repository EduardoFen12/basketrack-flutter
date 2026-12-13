import 'package:material_ui/material_ui.dart';

import '../../models/drill_store.dart';
import '../../models/shot_type.dart';
import '../../theme/app_colors.dart';
import '../drill_session/drill_session_screen.dart';

class SpotSelectionScreen extends StatelessWidget {
  const SpotSelectionScreen({
    super.key,
    required this.shotType,
    required this.store,
  });

  final ShotType shotType;
  final DrillStore store;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(
        title: Text(shotType.label),
        backgroundColor: AppColors.backgroundPrimary.of(context),
        foregroundColor: AppColors.labelPrimary.of(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final spot in shotType.spots)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: AppColors.backgroundSecondary.of(context),
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DrillSessionScreen(
                        shotType: shotType,
                        spot: spot,
                        store: store,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Image.asset(
                          ShotType.spotImageAsset(spot, brightness),
                          width: 96,
                          height: 96,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 16),
                        Text(
                          spot,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.labelPrimary.of(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
