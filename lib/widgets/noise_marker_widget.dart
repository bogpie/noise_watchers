import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:latlong2/latlong.dart';
import 'package:noise_map/widgets/hover_icon_button.dart';

import '../helpers/color_helper.dart';
import '../helpers/noise_helper.dart';
import '../models/recording_session_model.dart';

class NoiseMarker extends Marker {
  final RecordingSessionModel recordingSessionModel;

  NoiseMarker({
    required LatLng point,
    required Widget Function(BuildContext) builder,
    required this.recordingSessionModel,
    required MapController mapController,
  }) : super(
          point: point,
          builder: builder,
          anchorPos: AnchorPos.align(AnchorAlign.center),
        );

  @override
  bool operator ==(other) {
    return other is NoiseMarker &&
        other.point == point &&
        other.recordingSessionModel == recordingSessionModel;
  }

  @override
  int get hashCode => Object.hash(point, recordingSessionModel);
}

class NoiseMarkerWidget extends StatelessWidget {
  final RecordingSessionModel recordingSessionModel;
  final AnimatedMapController mapController;

  const NoiseMarkerWidget({
    Key? key,
    required this.recordingSessionModel,
    required this.mapController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return HoverIconButton(
      icon: const Icon(
        Icons.location_on,
        size: 35,
      ),
      hoverColor: Colors.transparent,
      color: calculateColor(recordingSessionModel.overallMean),
      onPressed: () {
        // navigate to its location
        mapController.animateTo(
          dest: LatLng(
            recordingSessionModel.latitude,
            recordingSessionModel.longitude,
          ),
          rotation: 0.0,
        );
        showRecordingSessionDetails(recordingSessionModel, context);
      },
    );
  }
}
