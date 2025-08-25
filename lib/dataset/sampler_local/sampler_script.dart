import 'sampler.dart';

/// Dataset sampler script for NoiseCapture data
/// Run with: dart lib/dataset/sampler_script.dart (from any directory)
void main() async {
  print('NoiseCapture Dataset Sampling Tool');
  print('==================================');

  try {
    final result = await DatasetSampler.loadAndSampleDataset();
    DatasetSampler.verifyResultDataset(result);
  } catch (e) {
    print('Error during dataset processing: $e');
  }
}
