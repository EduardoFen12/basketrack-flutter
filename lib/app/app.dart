import 'package:material_ui/material_ui.dart';

import '../models/drill_store.dart';
import '../theme/app_colors.dart';
import 'tab_shell.dart';

class BaskeTrackApp extends StatelessWidget {
  const BaskeTrackApp({super.key, required this.store});

  final DrillStore store;

  static ThemeData _theme(Brightness b) {
    Color c(AppColors color) => color.resolve(b);
    return ThemeData(
      brightness: b,
      fontFamily: 'BaiJamjuree',
      scaffoldBackgroundColor: c(AppColors.backgroundPrimary),
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: c(AppColors.blueGradient),
            brightness: b,
          ).copyWith(
            surface: c(AppColors.backgroundPrimary),
            onSurface: c(AppColors.labelPrimary),
            primary: c(AppColors.blueGradient),
            error: c(AppColors.error),
          ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c(AppColors.backgroundSecondary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BaskeTrack',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: TabShell(store: store),
    );
  }
}
