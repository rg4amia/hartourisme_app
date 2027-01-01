import 'dart:async';
import 'dart:math' show Point;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/panorama_camera.dart';

class PanoramaMarker {
  const PanoramaMarker(this.direction, this.label, this.onTap);
  final Direction direction;
  final String label;
  final VoidCallback onTap;
}

/// Photo 360° que l'on tourne au doigt, avec des repères cliquables.
class PanoramaView extends StatefulWidget {
  const PanoramaView({
    super.key,
    required this.image,
    this.markers = const [],
    this.turns,
    this.onPick,
    required this.unavailable,
  });

  final ui.Image image;
  final List<PanoramaMarker> markers;

  /// Mouvements du téléphone, quand le gyroscope est activé.
  final Stream<Direction>? turns;

  /// Direction touchée, pour placer un passage.
  final ValueChanged<Direction>? onPick;

  /// Affiché si le téléphone ne sait pas dessiner la visite.
  final Widget unavailable;

  @override
  State<PanoramaView> createState() => _PanoramaViewState();
}

class _PanoramaViewState extends State<PanoramaView> {
  static ui.FragmentProgram? _program;

  final _camera = ValueNotifier(const PanoramaCamera());
  ui.FragmentShader? _shader;
  bool _failed = false;
  double _fovAtStart = 0;
  StreamSubscription<Direction>? _turns;

  @override
  void initState() {
    super.initState();
    _listen();
    _loadShader();
  }

  @override
  void didUpdateWidget(PanoramaView old) {
    super.didUpdateWidget(old);
    if (old.turns != widget.turns) _listen();
  }

  Future<void> _loadShader() async {
    try {
      final program = _program ??= await ui.FragmentProgram.fromAsset(
        'shaders/panorama.frag',
      );
      if (mounted) setState(() => _shader = program.fragmentShader());
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _listen() {
    _turns?.cancel();
    _turns = widget.turns?.listen(
      (turn) => _camera.value = _camera.value.turned(turn.yaw, turn.pitch),
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _turns?.cancel();
    _camera.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.unavailable;
    final shader = _shader;
    if (shader == null) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onScaleStart: (_) => _fovAtStart = _camera.value.fov,
              onScaleUpdate: (details) {
                final camera = _camera.value.zoomed(
                  _fovAtStart / details.scale,
                );
                final degrees = camera.fov / size.height;
                _camera.value = camera.turned(
                  -details.focalPointDelta.dx * degrees,
                  details.focalPointDelta.dy * degrees,
                );
              },
              onTapUp: widget.onPick == null
                  ? null
                  : (details) => widget.onPick!(
                      _camera.value.directionAt(
                        Point(
                          details.localPosition.dx,
                          details.localPosition.dy,
                        ),
                        size.width,
                        size.height,
                      ),
                    ),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: PanoramaPainter(shader, widget.image, _camera),
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _camera,
              builder: (_, camera, _) => Stack(
                children: [
                  for (final marker in widget.markers)
                    if (camera.project(
                          marker.direction,
                          size.width,
                          size.height,
                        )
                        case final place?)
                      Positioned(
                        left: place.x,
                        top: place.y,
                        child: FractionalTranslation(
                          translation: const Offset(-0.5, -0.5),
                          child: _MarkerButton(marker),
                        ),
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class PanoramaPainter extends CustomPainter {
  PanoramaPainter(this._shader, this._image, this._camera)
    : super(repaint: _camera);

  final ui.FragmentShader _shader;
  final ui.Image _image;
  final ValueNotifier<PanoramaCamera> _camera;

  @override
  void paint(Canvas canvas, Size size) {
    final camera = _camera.value;
    _shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, camera.yaw * 3.14159265359 / 180)
      ..setFloat(3, camera.pitch * 3.14159265359 / 180)
      ..setFloat(4, camera.tangent)
      ..setImageSampler(0, _image, filterQuality: FilterQuality.low);
    canvas.drawRect(Offset.zero & size, Paint()..shader = _shader);
  }

  @override
  bool shouldRepaint(PanoramaPainter old) => old._image != _image;
}

class _MarkerButton extends StatelessWidget {
  const _MarkerButton(this.marker);

  final PanoramaMarker marker;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: const Color(0xE60F172A),
      foregroundColor: Colors.white,
    ),
    onPressed: marker.onTap,
    icon: const Icon(Icons.arrow_upward, size: 18),
    label: Text(marker.label),
  );
}
