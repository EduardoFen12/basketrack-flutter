import 'package:material_ui/material_ui.dart';

/// Ported from the iOS colour sets. The only file with Color literals.
class AppColors {
  const AppColors._(this._light, this._dark);

  final Color _light;
  final Color _dark;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? _dark : _light;

  Color of(BuildContext context) => resolve(Theme.of(context).brightness);

  static const backgroundPrimary = AppColors._(
    Color(0xFFFFFFFF),
    Color(0xFF000000),
  );
  static const backgroundSecondary = AppColors._(
    Color(0xFFF1F1F7),
    Color(0xFF1C1C1E),
  );
  static const backgroundSheet = AppColors._(
    Color(0xFFFFFFFF),
    Color(0xFF1C1C1C),
  );
  static const backgroundTertiary = AppColors._(
    Color(0xFFFFFFFF),
    Color(0xFF2C2C2D),
  );
  static const blueGradient = AppColors._(Color(0xFF1E6EF4), Color(0xFF1E6EF4));
  static const gray1 = AppColors._(Color(0xFF8E8E93), Color(0xFF8E8E93));
  static const gray2 = AppColors._(Color(0xFFAEAEB2), Color(0xFF636366));
  static const gray3 = AppColors._(Color(0xFFC7C7CC), Color(0xFF48484A));
  static const gray4 = AppColors._(Color(0xFFD1D1D6), Color(0xFF3A3A3C));
  static const gray5 = AppColors._(Color(0xFFE5E5EA), Color(0xFF2C2C2E));
  static const gray6 = AppColors._(Color(0xFFF2F2F7), Color(0xFF1C1C1E));
  static const labelPrimary = AppColors._(Color(0xFF000000), Color(0xFFFFFFFF));
  static const labelSecondary = AppColors._(
    Color(0x993C3C43),
    Color(0x99EBEBF5),
  );
  static const labelTertiary = AppColors._(
    Color(0x4C3C3C43),
    Color(0x4CEBEBF5),
  );
  static const redGradient = AppColors._(Color(0xFFFF3B30), Color(0xFFFF3B30));
  static const separatorsPrimary = AppColors._(
    Color(0xFFC6C6C8),
    Color(0xFF38383A),
  );
  static const error = AppColors._(Color(0xFFFF3B30), Color(0xFFFF453A));
  static const success = AppColors._(Color(0xFF34C759), Color(0xFF30D158));
}
