import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../widgets/noise_marker_widget.dart';

Color? calculateColor(double noiseValue) {
  if (noiseValue < 10) {
    return Colors.green;
  } else if (noiseValue > 120) {
    return Colors.red;
  }

  final lerp = (noiseValue - 10) % 120 / 120;
  return Color.lerp(Colors.green, Colors.red, lerp);
}

Color? getClusterColor(List<Marker> markers) {
  // Get the average of the mean noise level for all the markers in the cluster
  double clusterMean = 0;
  for (final marker in markers) {
    // Access the custom marker data
    if (marker is NoiseMarker) {
      final recordingSessionModel = marker.recordingSessionModel;
      clusterMean += recordingSessionModel.overallMean;
    }
  }

  // Calculate the aggregated color based on the aggregated noise level
  // Replace this logic with your own color calculation algorithm
  final double meanNoiseLevel = clusterMean / markers.length;
  final aggregatedColor = calculateColor(meanNoiseLevel);

  return aggregatedColor;
}

extension ColorExtension on Color {
  static const Color hoverColor = Color.fromRGBO(255, 255, 255, 0.5);
}
