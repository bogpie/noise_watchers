import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:location/location.dart';
import 'package:noise_map/models/recording_session_model.dart';
import 'package:noise_map/models/tag_model.dart';

Future<LocationData> getLocation() async {
  Location location = Location();
  bool serviceEnabled = false;
  PermissionStatus permissionGranted = PermissionStatus.denied;
  LocationData locationData = LocationData.fromMap({});

  serviceEnabled = await location.serviceEnabled();
  if (!serviceEnabled) {
    serviceEnabled = await location.requestService();
    if (!serviceEnabled) {
      return locationData;
    }
  }

  permissionGranted = await location.hasPermission();
  if (permissionGranted == PermissionStatus.denied) {
    permissionGranted = await location.requestPermission();
    if (permissionGranted != PermissionStatus.granted) {
      return locationData;
    }
  }

  locationData = await location.getLocation();

  return locationData;
}

List<RecordingSessionModel> generateDummyRecordingSessions(int noSessions) {
  const double minLatitude = 44.443560, //
      maxLatitude = 44.445449, //
      minLongitude = 26.049748, //
      maxLongitude = 26.060311;

  const double minOverallMean = 30.0, //
      maxOverallMean = 35.0, //
      minOverallMax = 35.0, //
      maxOverallMax = 40.0;

  return List.generate(
    noSessions,
    (index) {
      final overallMean = Random().nextDouble() * (maxOverallMean - minOverallMean) +
          minOverallMean; // Random value between minOverallMean and maxOverallMean
      final overallMax = overallMean +
          Random().nextDouble() * (maxOverallMax - minOverallMax); // Random value between overallMean and maxOverallMax

      DateTime randomizedDateTime = DateTime.now().subtract(
        Duration(
          // days: Random().nextInt(365),
          // hours: Random().nextInt(24),
          minutes: Random().nextInt(60),
        ),
      );

      var latitude = Random().nextDouble() * (maxLatitude - minLatitude) + minLatitude;
      var longitude = Random().nextDouble() * (maxLongitude - minLongitude) + minLongitude;

      return RecordingSessionModel(
        overallMean: overallMean,
        overallMax: overallMax,
        userID: "dummy_user_id",
        userEmail: "dummy_user_email",
        latitude: latitude,
        longitude: longitude,
        tag: TagEnum.values[Random().nextInt(TagEnum.values.length - 1)].toStringReadable(),
        dateTime: randomizedDateTime,
        geoFirePoint: getGeoFirePointFromCoords(latitude, longitude),
      );
    },
  );
}

GeoFirePoint getGeoFirePointFromCoords(double latitude, double longitude) {
  return GeoFirePoint(GeoPoint(latitude, longitude));
}
