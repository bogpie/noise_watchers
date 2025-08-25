import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:noise_map/repository/firebase_repository.dart';

import '../../helpers/location_helper.dart';
import '../../repository/dummy/dummy_firebase_repository.dart';

import '../../dataset/converter/converter.dart';

class DummyColumn extends StatefulWidget {
  const DummyColumn({
    super.key,
    required this.isEnabled,
  });

  final bool isEnabled;

  @override
  State<DummyColumn> createState() => _DummyColumnState();
}

class _DummyColumnState extends State<DummyColumn> {
  @override
  Widget build(BuildContext context) {
    if (!widget.isEnabled) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        ElevatedButton(
          onPressed: () async {
            int noSessions = 50;
            await generateAndAddDummyRecordingSessions(noSessions);
          },
          child: const Text('Generate dummy recordings'),
        ),
        ElevatedButton(
          onPressed: () async {
            await deleteDummyRecordingSessions();
          },
          child: const Text('Delete dummy recordings'),
        ),
        ElevatedButton(
          onPressed: () async {
            await addMissingGeoFirePoints();
          },
          child: const Text('Add missing geopoints'),
        ),
        ElevatedButton(
          onPressed: () async {
            await runConverterScript(context);
          },
          child: const Text('Convert NoiseCapture Dataset'),
        ),
      ],
    );
  }

  Future<void> runConverterScript(BuildContext context) async {
    // Run the Dart converter logic directly and show output in a dialog
    try {
      final sessions = await DatasetConverter.loadAndConvertWithSampler();
      if (sessions.isEmpty) {
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Conversion Output'),
              content: const Text('No sessions were converted.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        return;
      }

      // Calculate stats
      final noiseLevels = sessions.map((s) => s.overallMean).toList();
      noiseLevels.sort();
      final gpsAccuracies = sessions.where((s) => s.gpsAccuracy != null).map((s) => s.gpsAccuracy!).toList();
      final noiseRange = '${noiseLevels.first.toStringAsFixed(1)} - ${noiseLevels.last.toStringAsFixed(1)} dB';
      final avgNoise = (noiseLevels.reduce((a, b) => a + b) / noiseLevels.length).toStringAsFixed(1);
      final avgGps = gpsAccuracies.isNotEmpty
          ? (gpsAccuracies.reduce((a, b) => a + b) / gpsAccuracies.length).toStringAsFixed(1)
          : 'N/A';
      final noiseCaptureCount = sessions
          .where((s) => s.userEmail == 'contact@noise-planet.org' || s.userID.startsWith('noisecapture'))
          .length;

      // Show summary dialog
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Converted ${sessions.length} sessions. Noise: $noiseRange, Avg: $avgNoise dB, GPS: $avgGps m, NC: $noiseCaptureCount/${sessions.length}'),
            duration: const Duration(seconds: 5),
          ),
        );
      }

      // Save the first session if available
      if (sessions.isNotEmpty) {
        // save all sessions
        for (var session in sessions) {
          await saveRecording(session);
          print('Saved session: ${session.toString()}');
        }
      }

      // Show success dialog
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Conversion Output'),
            content: Text(
              'Converted ${sessions.length} sessions.\n'
              'Noise Range: $noiseRange dB\n'
              'Average Noise: $avgNoise dB\n'
              'Average GPS Accuracy: $avgGps m\n'
              'NoiseCapture Count: $noiseCaptureCount/${sessions.length}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error during dataset conversion: $e'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> addMissingGeoFirePoints() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('recordings').get();

    // print docs length
    print('Adding geopoints to ${querySnapshot.docs.length} sessions');

    int i = 0;
    for (var doc in querySnapshot.docs) {
      var latitude = doc['latitude'];
      var longitude = doc['longitude'];
      var geoFirePoint = getGeoFirePointFromCoords(latitude, longitude);
      var geoFirePointData = geoFirePoint.data;
      await doc.reference.update({'geo': geoFirePointData});
      print('Added geopoint to session no. ${i++}');
    }
  }
}
