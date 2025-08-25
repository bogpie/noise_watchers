import 'package:noise_map/models/recording_session_model.dart';

import 'converter.dart';

/// Dataset converter script for NoiseCapture data to SimpleRecordingSession
/// Run with: dart lib/dataset/converter_script.dart (from any directory)
void main() async {
  print('NoiseCapture Dataset Converter Tool');
  print('===================================');

  try {
    print('Loading and sampling dataset...');
    final List<RecordingSessionModel> sessions = await DatasetConverter.loadAndConvertWithSampler();

    print('\nVerifying converted sessions...');
    DatasetConverter.verifyConvertedSessions(sessions);
  } catch (e) {
    print('Error during dataset conversion: $e');
  }
}
