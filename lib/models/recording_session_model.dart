import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:intl/intl.dart';

import '../helpers/location_helper.dart';

class RecordingSessionModel {
  // The overall mean and max noise levels for the recording session (aggregating the instantaneous noise readings)
  final double overallMean;
  final double overallMax;

  DateTime dateTime;

  final String userID;
  final String userEmail;

  final double latitude;
  final double longitude;

  final String? tag;
  final GeoFirePoint? geoFirePoint;

  // Extended metadata for dataset integration
  final double? gpsAccuracy; // GPS accuracy in meters
  final int? originalTrackId; // Original track ID from dataset
  final String? originalTrackUuid; // Original track UUID from dataset
  final List<String>? originalTags; // Original tags from dataset
  final double? pleasantness; // User pleasantness rating 0-100
  final Map<String, dynamic>? metadata; // Additional metadata

  RecordingSessionModel({
    required this.overallMean,
    required this.overallMax,
    required this.userID,
    required this.userEmail,
    required this.latitude,
    required this.longitude,
    DateTime? dateTime,
    required this.tag,
    required this.geoFirePoint,
    this.gpsAccuracy,
    this.originalTrackId,
    this.originalTrackUuid,
    this.originalTags,
    this.pleasantness,
    this.metadata,
  }) : dateTime = dateTime ?? DateTime.now();

  Map<String, dynamic> toMap() {
    var geoFirePoint = getGeoFirePointFromCoords(latitude, longitude);
    var geoFirePointData = geoFirePoint.data;

    Map<String, dynamic> baseData = {
      'overallMean': overallMean,
      'overallMax': overallMax,
      'dateTime': dateTime,
      'userID': userID,
      'userEmail': userEmail,
      'latitude': latitude,
      'longitude': longitude,
      'tag': tag,
      'geo': geoFirePointData,
    };

    // Add extended metadata if available
    if (gpsAccuracy != null) baseData['gpsAccuracy'] = gpsAccuracy;
    if (originalTrackId != null) baseData['originalTrackId'] = originalTrackId;
    if (originalTrackUuid != null) {
      baseData['originalTrackUuid'] = originalTrackUuid;
    }
    if (originalTags != null) baseData['originalTags'] = originalTags;
    if (pleasantness != null) baseData['pleasantness'] = pleasantness;
    if (metadata != null) baseData['metadata'] = metadata;

    return baseData;
  }

  static RecordingSessionModel fromMap(Map<String, dynamic> data) {
    var latitude = data['latitude'] ?? 0.0;
    var longitude = data['longitude'] ?? 0.0;
    var geoPoint = geoPointFrom(data);

    return RecordingSessionModel(
      overallMean: data['overallMean'] ?? 0.0,
      overallMax: data['overallMax'] ?? 0.0,
      dateTime: data['dateTime'].toDate(),
      userID: data['userID'] ?? 'dummy_user_id',
      userEmail: data['userEmail'] ?? 'dummy_user_email',
      latitude: latitude,
      longitude: longitude,
      tag: data['tag'] ?? '',
      geoFirePoint: GeoFirePoint(geoPoint),
      // Extended metadata
      gpsAccuracy: data['gpsAccuracy']?.toDouble(),
      originalTrackId: data['originalTrackId'],
      originalTrackUuid: data['originalTrackUuid'],
      originalTags: data['originalTags']?.cast<String>(),
      pleasantness: data['pleasantness']?.toDouble(),
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() {
    return 'Recording with an average of ${overallMean.toStringAsFixed(2)} dB '
        'at ${DateFormat('hh:mm a').format(dateTime)}\n';
  }

  String toStringMedium() {
    return 'Recording with an average of ${overallMean.toStringAsFixed(2)} dB, '
        '\na maximum of ${overallMax.toStringAsFixed(2)} dB,'
        '\non ${DateFormat("EEE, MMM d, yyyy").format(dateTime)}'
        '\nat ${DateFormat('hh:mm a').format(dateTime)}'
        '\nat latitude ${latitude.toStringAsFixed(2)} '
        '\nand longitude ${longitude.toStringAsFixed(2)}'
        '\nof geo $geoFirePoint'
        '\nwith tag $tag';
  }

  String toStringLong() {
    String result = 'RecordSessionModel {\n'
        '  overallMean: $overallMean,\n'
        '  overallMax: $overallMax,\n'
        '  dateTime: $dateTime,\n'
        '  userID: $userID,\n'
        '  userEmail: $userEmail\n'
        '  latitude: $latitude\n'
        '  longitude: $longitude\n'
        '  tag: $tag\n'
        '  geo: $geoFirePoint\n';

    // Add extended info if available
    if (gpsAccuracy != null) result += '  gpsAccuracy: ${gpsAccuracy}m\n';
    if (originalTags != null) result += '  originalTags: $originalTags\n';
    if (pleasantness != null) result += '  pleasantness: $pleasantness/100\n';

    result += '}';
    return result;
  }

  static GeoPoint geoPointFrom(Map<String, dynamic> data) {
    var dataOfGeo = data['geo'] ?? {};
    if (dataOfGeo is GeoPoint) {
      return (data['geo'] as Map<String, dynamic>)['geopoint'] as GeoPoint;
    } else {
      return GeoPoint(data['latitude'], data['longitude']);
    }
  }

  // Helper methods for dataset integration
  bool get isFromNoiseCapture => userEmail == 'contact@noise-planet.org' || userID.startsWith('noisecapture');

  bool get hasPleasantnessRating => pleasantness != null;

  bool get hasHighGPSAccuracy => gpsAccuracy != null && gpsAccuracy! < 20.0; // < 20m = good
  String get displaySource => isFromNoiseCapture ? 'NoiseCapture Dataset' : 'Live Recording';
}
