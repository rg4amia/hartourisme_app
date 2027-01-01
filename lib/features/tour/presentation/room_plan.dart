import 'package:flutter/material.dart';

import '../domain/tour.dart';

/// Mini-plan : un point par pièce et un trait par passage.
class RoomPlan extends StatelessWidget {
  const RoomPlan(this.rooms, {super.key, this.currentId, this.dotRadius = 5});

  final List<TourRoom> rooms;
  final String? currentId;
  final double dotRadius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _PlanPainter(rooms, currentId, dotRadius, colors),
    );
  }
}

class _PlanPainter extends CustomPainter {
  const _PlanPainter(this.rooms, this.currentId, this.radius, this.colors);

  final List<TourRoom> rooms;
  final String? currentId;
  final double radius;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    Offset place(TourRoom room) =>
        Offset(room.planX * size.width, room.planY * size.height);
    final byId = {for (final room in rooms) room.id: room};
    final line = Paint()
      ..color = colors.outline
      ..strokeWidth = 2;
    for (final room in rooms) {
      for (final link in room.links) {
        if (byId[link.roomId] case final target?) {
          canvas.drawLine(place(room), place(target), line);
        }
      }
    }
    for (final room in rooms) {
      final current = room.id == currentId;
      canvas.drawCircle(
        place(room),
        current ? radius * 1.5 : radius,
        Paint()..color = current ? colors.primary : colors.onSurfaceVariant,
      );
    }
  }

  @override
  bool shouldRepaint(_PlanPainter old) =>
      old.rooms != rooms || old.currentId != currentId || old.colors != colors;
}
