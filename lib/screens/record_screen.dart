import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:location/location.dart';
import 'package:noise_map/models/recording_session_model.dart';
import 'package:noise_map/models/tag_model.dart';
import 'package:noise_meter/noise_meter.dart';
import 'package:provider/provider.dart';

import '../helpers/color_helper.dart';
import '../helpers/location_helper.dart';
import '../helpers/noise_helper.dart';
import '../providers/record_tag_provider.dart';
import '../repository/firebase_repository.dart';
import '../widgets/filter/filter_widgets.dart';
import '../widgets/forbidden_widget.dart';

class RecordScreen extends StatefulWidget {
  static String routeName = '/record';

  const RecordScreen({Key? key}) : super(key: key);

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  bool _isRecording = false;
  StreamSubscription<NoiseReading>? _noiseSubscription;
  late NoiseMeter _noiseMeter;
  List<double> noiseReadings = [];
  double instantaneousMean = 0;
  Location location = Location();
  LocationData _locationData = LocationData.fromMap({});
  Color? noiseColorValue;
  FirebaseAuth auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _noiseMeter = NoiseMeter(onError);
  }

  @override
  void dispose() {
    _noiseSubscription?.cancel();
    super.dispose();
  }

  void onData(NoiseReading noiseReading) {
    // Get the mean decibel reading from the noise meter at this instant  in time
    instantaneousMean = noiseReading.meanDecibel;

    noiseReadings.add(instantaneousMean);
    setState(
      () {
        noiseColorValue = calculateColor(instantaneousMean);
      },
    );

    // print(noiseReading.toString() + _isRecording.toString());
    // print('');
  }

  void onError(Object error) {
    print(error.toString());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.toString()),
      ),
    );
    _isRecording = false;
  }

  void start() async {
    try {
      _locationData = await getLocation();
      setState(
        () {
          _isRecording = true;
        },
      );
      _noiseSubscription = _noiseMeter.noiseStream.listen(onData);
    } catch (err) {
      print(err);
    }
  }

  void stop() async {
    try {
      if (_noiseSubscription != null) {
        _noiseSubscription!.cancel();
        _noiseSubscription = null;
      }
      setState(
        () {
          _isRecording = false;
          noiseColorValue = null;
        },
      );
    } catch (err) {
      print('stopRecorder error: $err');
    }
  }

  void submitRecording() async {
    String tagToSubmit = Provider.of<RecordTagProvider>(context, listen: false).tag.toStringReadable();

    if (tagToSubmit == 'any') {
      tagToSubmit = '';
    }

    if (noiseReadings.isNotEmpty) {
      RecordingSessionModel recordingSessionModel = RecordingSessionModel(
        overallMean: calculateMeanBetweenSessions(noiseReadings),
        overallMax: calculateMaxBetweenSessions(noiseReadings),
        userID: auth.currentUser!.uid,
        userEmail: auth.currentUser!.email!,
        latitude: _locationData.latitude!,
        longitude: _locationData.longitude!,
        tag: tagToSubmit,
        geoFirePoint: getGeoFirePointFromCoords(
          _locationData.latitude!,
          _locationData.longitude!,
        ),
      );

      await trySave(recordingSessionModel);

      setState(
        () {
          noiseReadings.clear();
        },
      );
    }
  }

  Future<void> trySave(RecordingSessionModel recordingSessionModel) async {
    try {
      final geoFirePoint = recordingSessionModel.geoFirePoint;
      if (geoFirePoint == null) {
        print('GeoFirePoint is null');
        return;
      }

      // Step 1: Get nearby recordings within a 300m radius
      final nearbyRecordings = await getNearbyRecordings(
        geoFirePoint,
        0.3,
      );

      print('Found ${nearbyRecordings.length} nearby recordings');

      // Convert them back to RecordingSessionModel
      final List<RecordingSessionModel> nearbyRecordingModels = nearbyRecordings
          .map(
            (recording) => RecordingSessionModel.fromMap(
              recording.data() as Map<String, dynamic>,
            ),
          )
          .toList();

      // Step 2: Extract `overallMean` values from the nearby recordings (they average the levels over their time)
      final nearbySessionsOverallMeans = nearbyRecordingModels.map((recording) => recording.overallMean).toList();

      // Step 3: Calculate the mean and standard deviation of these values
      final zScore = calculateZScore(recordingSessionModel.overallMean, nearbySessionsOverallMeans);
      const threshold = 2.0;

      if (zScore > threshold) {
        print('Z-score is $zScore, above threshold of $threshold - not saving recording');
        return;
      }

      // Step 4: Save the recording to Firebase
      print('Z-score is $zScore, below threshold of $threshold. Saving recording...');

      await saveRecording(recordingSessionModel);

      print('Added to Firebase:\n$recordingSessionModel');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Recording submitted successfully!',
            ),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      print('Error adding recording to Firebase: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAnonymous = user?.isAnonymous ?? true;

    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Record',
          ),
        ),
        body: const ForbiddenWidget(
          message: "Use the mobile app to record noise.",
        ),
      );
    } else {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Record',
          ),
        ),
        body: isAnonymous
            ? const ForbiddenWidget()
            : Container(
                width: double.infinity,
                height: double.infinity,
                color: _isRecording ? noiseColorValue : Colors.white,
                // Use noise map color for background
                child: Column(
                  children: <Widget>[
                    if (MediaQuery.of(context).orientation == Orientation.portrait)
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgPicture.asset(
                            'assets/images/record_image.svg',
                          ),
                        ),
                      ),
                    const SizedBox(
                      height: 32,
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(
                              _isRecording
                                  ? 'Recording: ${instantaneousMean.toStringAsFixed(2)}dB'
                                  : noiseReadings.isNotEmpty
                                      ? 'Recorded an average of: ${calculateMeanBetweenSessions(
                                          noiseReadings,
                                        ).toStringAsFixed(
                                          2,
                                        )}dB'
                                      : 'Recording not started',
                              style: MediaQuery.of(context).orientation == Orientation.portrait
                                  ? Theme.of(context).textTheme.headlineMedium
                                  : Theme.of(context).textTheme.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            if (!_isRecording && noiseReadings.isNotEmpty)
                              Column(
                                children: [
                                  // Select tags for recording from a list of chips using map
                                  TagFilterWidget(
                                    isEnabled: !isAnonymous,
                                    isAnonymous: isAnonymous,
                                    isRecord: true,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: submitRecording,
                                    child: const Text('Submit'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
        floatingActionButton: Visibility(
          visible: !isAnonymous,
          child: FloatingActionButton(
            onPressed: _isRecording ? stop : start,
            tooltip: _isRecording ? 'Stop' : 'Start',
            child: Icon(_isRecording ? Icons.stop : Icons.mic),
          ),
        ),
      );
    }
  }
}
