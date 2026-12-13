import 'package:material_ui/material_ui.dart';

import '../models/drill_store.dart';
import '../screens/drills/drills_screen.dart';
import '../theme/app_colors.dart';

class TabShell extends StatefulWidget {
  const TabShell({super.key, required this.store});

  final DrillStore store;

  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  int _index = 0;
  final _drillsNavigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler(
      enabled: _index == 0,
      onPopWithResult: (_) => _drillsNavigator.currentState?.pop(),
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            Navigator(
              key: _drillsNavigator,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => DrillsScreen(store: widget.store),
              ),
            ),
            const _Placeholder('History'),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.sports_basketball),
              label: 'Drills',
            ),
            NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          ],
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: TextStyle(
          fontSize: 28,
          color: AppColors.labelPrimary.of(context),
        ),
      ),
    );
  }
}
