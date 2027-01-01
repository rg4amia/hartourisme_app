import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../l10n/app_localizations.dart';

class MapTiles {
  const MapTiles(this.url);
  final String url;
}

/// Carte OpenStreetMap. L'attribution est obligatoire.
class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    required this.center,
    this.zoom = 13,
    this.layers = const [],
    this.onTap,
    this.interactive = true,
  });

  static const abidjan = LatLng(5.345, -4.024);

  final LatLng center;
  final double zoom;
  final List<Widget> layers;
  final ValueChanged<LatLng>? onTap;
  final bool interactive;

  @override
  Widget build(BuildContext context) => FlutterMap(
    options: MapOptions(
      initialCenter: center,
      initialZoom: zoom,
      maxZoom: 19,
      onTap: onTap == null ? null : (_, point) => onTap!(point),
      interactionOptions: InteractionOptions(
        flags: interactive
            ? InteractiveFlag.all & ~InteractiveFlag.rotate
            : InteractiveFlag.none,
      ),
    ),
    children: [
      TileLayer(
        urlTemplate: Get.find<MapTiles>().url,
        userAgentPackageName: 'ci.hartourisme.com.hartourisme_app',
      ),
      ...layers,
      Align(
        alignment: Alignment.bottomRight,
        child: ColoredBox(
          color: const Color(0xCCFFFFFF),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text(
              AppLocalizations.of(context).mapAttribution,
              style: const TextStyle(fontSize: 11, color: Colors.black87),
            ),
          ),
        ),
      ),
    ],
  );
}
