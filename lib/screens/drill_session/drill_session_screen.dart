import 'package:material_ui/material_ui.dart';

import '../../models/drill_store.dart';
import '../../models/shot_type.dart';
import '../../theme/app_colors.dart';
import 'drill_session_view_model.dart';

const _padding = 18.0;
const _gap = 16.0;

class DrillSessionScreen extends StatefulWidget {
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
  State<DrillSessionScreen> createState() => _DrillSessionScreenState();
}

class _DrillSessionScreenState extends State<DrillSessionScreen> {
  late final DrillSessionViewModel _vm = DrillSessionViewModel(
    shotType: widget.shotType,
    spot: widget.spot,
    store: widget.store,
  );

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _leave() => Navigator.of(context).popUntil((r) => r.isFirst);

  Future<void> _quit() async {
    if (_vm.canQuitImmediately) return _leave();
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard this session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Discard Session',
              style: TextStyle(color: AppColors.error.of(ctx)),
            ),
          ),
        ],
      ),
    );
    if (discard == true && mounted) _leave();
  }

  Future<void> _finish() async {
    final navigator = Navigator.of(context);
    await _vm.finish();
    navigator.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final label = AppColors.labelPrimary.of(context);
    // canPop is always false so back never pops just one level to spot
    // selection; both exits unwind to the Drills root via _quit (FR-008).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _quit();
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundSecondary.of(context),
        appBar: AppBar(
          title: const Text('Drill Session'),
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.backgroundSecondary.of(context),
          foregroundColor: label,
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => LayoutBuilder(
              builder: (context, c) {
                final tile = (c.maxWidth - _padding * 2 - _gap) / 2;
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    _padding,
                    16,
                    _padding,
                    40,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight - 56),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _vm.timeText,
                          style: TextStyle(
                            fontSize: 60,
                            fontWeight: FontWeight.w500,
                            color: label,
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              _vm.counter,
                              style: TextStyle(
                                fontFamily: 'BaiJamjuree',
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w700,
                                fontSize: 32,
                                color: label,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Opacity(
                              opacity: _vm.isPaused ? 0.4 : 1,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _Tile(
                                    size: tile,
                                    isHit: false,
                                    onTap: _vm.isPaused ? null : _vm.recordMiss,
                                  ),
                                  const SizedBox(width: _gap),
                                  _Tile(
                                    size: tile,
                                    isHit: true,
                                    onTap: _vm.isPaused ? null : _vm.recordHit,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _ControlButton(
                              icon: Icons.replay,
                              tooltip: 'Undo',
                              onTap: _vm.canUndo ? _vm.undo : null,
                            ),
                            const SizedBox(width: 23),
                            _ControlButton(
                              icon: _vm.isPaused
                                  ? Icons.play_arrow
                                  : Icons.pause,
                              tooltip: _vm.isPaused ? 'Resume' : 'Pause',
                              onTap: _vm.togglePause,
                            ),
                            const SizedBox(width: 23),
                            _ControlButton(
                              icon: Icons.close,
                              tooltip: 'Quit',
                              onTap: _quit,
                            ),
                          ],
                        ),
                        _FinishButton(onTap: _finish),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

LinearGradient _redBlue(BuildContext context) => LinearGradient(
  colors: [
    AppColors.redGradient.of(context),
    AppColors.blueGradient.of(context),
  ],
);

class _Tile extends StatelessWidget {
  const _Tile({required this.size, required this.isHit, required this.onTap});

  final double size;
  final bool isHit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = (isHit ? AppColors.blueGradient : AppColors.redGradient).of(
      context,
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: isHit ? 'Hit' : 'Miss',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Icon(
            isHit ? Icons.check : Icons.close,
            size: 50,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          enabled: onTap != null,
          label: tooltip,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 53,
              height: 53,
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                gradient: _redBlue(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.gray5.of(context),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: AppColors.labelPrimary.of(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FinishButton extends StatelessWidget {
  const _FinishButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 215,
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: _redBlue(context),
          borderRadius: BorderRadius.circular(32),
        ),
        child: const Text(
          'Finish Drill',
          style: TextStyle(
            fontFamily: 'BaiJamjuree',
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
