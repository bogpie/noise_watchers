import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';

import '../helpers/color_helper.dart';

class NoiseMarkerClusterLayerWidget extends StatelessWidget {
  const NoiseMarkerClusterLayerWidget({
    super.key,
    required List<Marker> markers,
  }) : _markers = markers;

  final List<Marker> _markers;

  @override
  Widget build(BuildContext context) {
    return MarkerClusterLayerWidget(
      options: MarkerClusterLayerOptions(
        maxClusterRadius: 120,
        size: const Size(60, 60),
        fitBoundsOptions: const FitBoundsOptions(
          padding: EdgeInsets.all(50),
        ),
        markers: _markers,
        polygonOptions: PolygonOptions(
          borderColor: Theme.of(context).colorScheme.primary,
          color: Colors.black12,
          borderStrokeWidth: 3,
        ),
        builder: (context, markers) {
          return Container(
            decoration: BoxDecoration(
              color: getClusterColor(markers),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                markers.length.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
