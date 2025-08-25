import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

import '../../models/recording_session_model.dart';
import '../models.dart';
import '../sampler/sampler.dart';

class DatasetConverter {
  /// Load and convert dataset using the sampler to RecordingSessionModel
  static Future<List<RecordingSessionModel>> loadAndConvertWithSampler() async {
    try {
      // Use the sampler to get processed dataset
      final samplerResult = await DatasetSampler.loadAndSampleDataset();

      print('Converting sampled points to RecordingSessionModel...');

      // Convert raw GeoJSON points to NoisePoint objects
      final sampledPoints = samplerResult['sampledPoints'] as List;
      final List<RecordingSessionModel> sessions = [];

      for (var pointData in sampledPoints) {
        try {
          final NoisePoint point = NoisePoint.fromGeoJson(pointData);

          // Create synthetic user ID and email for NoiseCapture data
          String syntheticUserId = 'noisecapture_track_${point.trackId}';
          String syntheticEmail = 'contact@noise-planet.org';

          final session = RecordingSessionModel(
            // Core noise data
            overallMean: point.noiseLevel,
            overallMax: point.noiseLevel,
            // NoiseCapture does not provide max, use mean

            // Location & time
            latitude: point.latitude,
            longitude: point.longitude,
            dateTime: point.timestamp,

            // User identification (synthetic for dataset)
            userID: syntheticUserId,
            userEmail: syntheticEmail,

            // Tag mapping (default to other since we don't have track context)
            tag: 'other',

            // Extended metadata from NoiseCapture
            gpsAccuracy: point.gpsAccuracy,
            originalTrackId: point.trackId,

            // Additional metadata
            metadata: {
              'source_dataset': 'NoiseCapture',
              'country': 'Romania',
              'sampling_method': 'quarter_sampling',
            },
            geoFirePoint: GeoFirePoint(GeoPoint(point.latitude, point.longitude)),
          );

          sessions.add(session);
        } catch (e) {
          print('Error parsing point: $e');
        }
      }

      print('Conversion complete: ${sessions.length} RecordingSessionModel objects created');
      return sessions;
    } catch (e) {
      print('Error in dataset conversion with sampler: $e');
      return [];
    }
  }

  /// Verify and display converted RecordingSessionModel results
  ///
  /// @param sessions List of converted RecordingSessionModel objects
  static void verifyConvertedSessions(List<RecordingSessionModel> sessions) {
    if (sessions.isEmpty) {
      print('No sessions to verify');
      return;
    }

    print('RecordingSessionModel conversion verified');
    print('Total sessions created: ${sessions.length}');

    // Calculate statistics
    final noiseLevels = sessions.map((s) => s.overallMean).toList();
    noiseLevels.sort();

    final gpsAccuracies = sessions.where((s) => s.gpsAccuracy != null).map((s) => s.gpsAccuracy!).toList();

    print('Noise level range: ${noiseLevels.first.toStringAsFixed(1)} - ${noiseLevels.last.toStringAsFixed(1)} dB');
    print('Average noise level: ${(noiseLevels.reduce((a, b) => a + b) / noiseLevels.length).toStringAsFixed(1)} dB');

    if (gpsAccuracies.isNotEmpty) {
      print(
          'Average GPS accuracy: ${(gpsAccuracies.reduce((a, b) => a + b) / gpsAccuracies.length).toStringAsFixed(1)}m');
    }

    // Show converted sessions
    print('\nConverted sessions:');
    for (int i = 0; i < sessions.length; i++) {
      // If is 10, print (...)
      if (i == 10) {
        print('  ...');
      }

      // If between 11 and n-5, skip
      if (i > 10 && i < sessions.length - 5) {
        continue;
      }

      final session = sessions[i];
      print('  ${i + 1}. User: ${session.userID} | '
          '${session.overallMean.toStringAsFixed(1)}dB at '
          '${session.latitude.toStringAsFixed(6)}, ${session.longitude.toStringAsFixed(6)} | '
          '${session.dateTime} | '
          '${session.tag} | '
          '${session.gpsAccuracy}m | '
          '${session.originalTrackId}' //
          );
    }

    // Verify NoiseCapture identification
    final noiseCaptureCount =
        sessions.where((s) => s.userEmail == 'contact@noise-planet.org' || s.userID.startsWith('noisecapture')).length;
    print('\nNoiseCapture sessions identified: $noiseCaptureCount/${sessions.length}');

    if (sessions.isNotEmpty) {
      print('Sample session details:');
      print('  ${sessions.first.toString()}');
    }

    print('\nRecordingSessionModel conversion completed successfully');
  }
}
