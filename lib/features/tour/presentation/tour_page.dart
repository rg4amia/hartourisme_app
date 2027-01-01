import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/media/motion_source.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/load_state.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/panorama_camera.dart';
import '../domain/tour.dart';
import 'panorama_view.dart';
import 'room_plan.dart';
import 'tour_controller.dart';

/// Visite en plein écran. « Voir les photos » ramène à la fiche.
class TourPage extends StatefulWidget {
  const TourPage({super.key});

  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  final _controller = Get.find<TourController>();
  Stream<Direction>? _turns;
  final _frames = <int>[];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Le gyroscope est lu pour un téléphone tenu en portrait.
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SchedulerBinding.instance.addTimingsCallback(_measure);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_measure);
    // Sur Android 15, edgeToEdge seul laisse les barres masquées.
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  /// Sous 25 images par seconde en moyenne, on propose les photos.
  void _measure(List<FrameTiming> timings) {
    if (kDebugMode || _controller.image.value == null) return;
    for (final timing in timings) {
      _frames.add(
        (timing.buildDuration + timing.rasterDuration).inMicroseconds,
      );
    }
    if (_frames.length < 120) return;
    _frames.sort();
    final average = _frames.reduce((a, b) => a + b) / _frames.length / 1000;
    final slowest = _frames[(_frames.length * 0.95).floor()] / 1000;
    if (kProfileMode) {
      debugPrint(
        '[visite] trame moyenne ${average.toStringAsFixed(1)} ms, '
        '95 % sous ${slowest.toStringAsFixed(1)} ms',
      );
    }
    _frames.clear();
    if (average > 40) _controller.reportSlowDevice();
  }

  void _toggleMotion() => setState(
    () => _turns = _turns == null ? Get.find<MotionSource>().turns() : null,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Obx(
          () => switch (_controller.rooms.value) {
            Loading() => const Center(child: CircularProgressIndicator()),
            LoadFailed(:final failure) => SafeArea(
              child: Column(
                children: [
                  _topBar(l10n, null),
                  Expanded(
                    child: LoadFailedMessage(
                      failure,
                      onRetry: _controller.load,
                    ),
                  ),
                ],
              ),
            ),
            Loaded(:final value) => _tour(l10n, value),
          },
        ),
      ),
    );
  }

  Widget _tour(AppLocalizations l10n, List<TourRoom> rooms) {
    final room = _controller.room.value ?? rooms.first;
    final image = _controller.image.value;
    final failure = _controller.failure.value;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (image != null)
          PanoramaView(
            key: ValueKey(room.id),
            image: image,
            turns: _turns,
            unavailable: Center(
              child: Text(
                l10n.tourUnavailable,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            markers: [
              for (final link in room.links)
                if (_controller.byId(link.roomId) case final target?)
                  PanoramaMarker(
                    link.direction,
                    target.name,
                    () => _controller.enter(target),
                  ),
            ],
          )
        else if (failure != null)
          LoadFailedMessage(failure, onRetry: _controller.retry)
        else
          const Center(child: CircularProgressIndicator()),
        SafeArea(
          child: Column(
            children: [
              _topBar(l10n, room.name),
              if (_controller.slow.value)
                _Panel(
                  child: Padding(
                    padding: const EdgeInsets.all(Space.sm),
                    child: Text(l10n.tourSlow),
                  ),
                ),
              const Spacer(),
              _bottomBar(l10n, rooms, room),
            ],
          ),
        ),
      ],
    );
  }

  Widget _topBar(AppLocalizations l10n, String? name) => Padding(
    padding: const EdgeInsets.all(Space.sm),
    child: Row(
      children: [
        IconButton.filled(
          tooltip: l10n.closeTour,
          style: _round,
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
        Expanded(
          child: name == null
              ? const SizedBox.shrink()
              : Center(
                  child: _Panel(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.sm,
                      ),
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
        ),
        IconButton.filled(
          tooltip: _turns == null ? l10n.motionOn : l10n.motionOff,
          style: _round,
          onPressed: _toggleMotion,
          icon: Icon(
            _turns == null ? Icons.screen_rotation : Icons.touch_app_outlined,
          ),
        ),
      ],
    ),
  );

  static final _round = IconButton.styleFrom(
    backgroundColor: const Color(0xE60F172A),
    foregroundColor: Colors.white,
    minimumSize: const Size(48, 48),
  );

  Widget _bottomBar(
    AppLocalizations l10n,
    List<TourRoom> rooms,
    TourRoom room,
  ) => Padding(
    padding: const EdgeInsets.all(Space.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Semantics(
          button: true,
          label: l10n.openPlan,
          child: _Panel(
            child: InkWell(
              key: const Key('plan'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openPlan(rooms, room),
              child: SizedBox(
                width: 96,
                height: 72,
                child: RoomPlan(rooms, currentId: room.id),
              ),
            ),
          ),
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Align(
            alignment: Alignment.bottomRight,
            child: _Panel(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: Space.sm),
                    Text(
                      l10n.capturedOn(
                        MaterialLocalizations.of(
                          context,
                        ).formatCompactDate(room.capturedOn),
                      ),
                      textAlign: TextAlign.right,
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.seePhotos),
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

  Future<void> _openPlan(List<TourRoom> rooms, TourRoom current) async {
    final chosen = await showModalBottomSheet<TourRoom>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: RoomPlan(rooms, currentId: current.id, dotRadius: 10),
            ),
          ),
          for (final room in rooms)
            ListTile(
              title: Text(room.name),
              selected: room.id == current.id,
              trailing: room.id == current.id
                  ? const Icon(Icons.my_location)
                  : null,
              onTap: () => Navigator.pop(context, room),
            ),
        ],
      ),
    );
    if (chosen != null && chosen.id != current.id) {
      await _controller.enter(chosen);
    }
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xE60F172A),
    borderRadius: BorderRadius.circular(14),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: child,
    ),
  );
}
