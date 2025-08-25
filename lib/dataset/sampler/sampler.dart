import 'dart:io';
import 'dart:convert';
import 'package:firebase_storage/firebase_storage.dart';

/// Service class for sampling NoiseCapture dataset points
///
/// Provides functionality to load GeoJSON files and sample points
/// from tracks in a non-consecutive manner to reduce data volume
/// while maintaining temporal distribution.
class DatasetSampler {
  /// List files in Firebase Storage under assets/dataset/Romania
  ///
  /// Use this to debug file visibility before attempting to read them.
  static Future<void> listFirebaseFiles() async {
    final storage = FirebaseStorage.instance;
    final dirRef = storage.ref().child('assets/dataset/Romania');
    try {
      final result = await dirRef.listAll();
      print('Files in assets/dataset/Romania/:');
      for (final item in result.items) {
        print('  [32m' + item.name + '\u001b[0m');
      }
      if (result.items.isEmpty) {
        print('No files found in assets/dataset/Romania/');
      }
    } catch (e) {
      print('Error listing files in Firebase Storage: $e');
    }
  }

  /// Loads and samples points from NoiseCapture dataset files
  ///
  /// @param pointsPath Path to the points GeoJSON file
  /// @param tracksPath Path to the tracks GeoJSON file
  /// @param samplingRatio Fraction of points to keep (e.g., 0.25 for quarter)
  /// @return Map containing sampled points and statistics
  static Map<String, dynamic> sampleDataset({
    required List<dynamic> pointsFeatures,
    required List<dynamic> tracksFeatures,
    double samplingRatio = 0.25,
  }) {
    // Step 2: Group points by track ID
    final Map<String, List<dynamic>> trackPoints = _groupPointsByTrack(pointsFeatures);

    // Step 3: Sample points from each track
    final sampledData = _samplePointsFromTracks(trackPoints, samplingRatio);

    // Step 4: Return results
    return {
      'sampledPoints': sampledData['points'],
      'originalPointCount': pointsFeatures.length,
      'sampledPointCount': sampledData['totalSampled'],
      'originalTrackCount': tracksFeatures.length,
      'processedTrackCount': trackPoints.length,
      'samplingRatio': samplingRatio,
      'reductionPercentage': (sampledData['totalSampled'] / pointsFeatures.length * 100),
      'trackStatistics': sampledData['trackStats'],
    };
  }

  // Helper to load and parse GeoJSON features from a file
  static Future<List<dynamic>> _loadGeoJsonFeatures(String path, String label) async {
    if (!await File(path).exists()) {
      throw FileSystemException('$label file not found', path);
    }
    final file = File(path);
    final content = await file.readAsString();
    final jsonData = json.decode(content);
    if (jsonData['type'] != 'FeatureCollection') {
      throw FormatException('$label file is not valid GeoJSON FeatureCollection');
    }
    return jsonData['features'] as List;
  }

  // Helper to group points by track ID
  static Map<String, List<dynamic>> _groupPointsByTrack(List<dynamic> pointsFeatures) {
    final Map<String, List<dynamic>> trackPoints = {};
    for (final point in pointsFeatures) {
      final trackId = point['properties']['pk_track'].toString();
      trackPoints[trackId] ??= [];
      trackPoints[trackId]!.add(point);
    }
    return trackPoints;
  }

  /// Samples points from grouped tracks using non-consecutive selection
  ///
  /// @param trackPoints Map of track ID to list of points
  /// @param samplingRatio Fraction of points to keep per track
  /// @return Map containing sampled points and statistics
  static Map<String, dynamic> _samplePointsFromTracks(Map<String, List<dynamic>> trackPoints, double samplingRatio) {
    final List<dynamic> sampledPoints = [];
    final List<Map<String, int>> trackStats = [];
    int totalSampled = 0;

    for (final trackId in trackPoints.keys) {
      final points = trackPoints[trackId]!;

      // Calculate target count based on sampling ratio
      final targetCount = (points.length * samplingRatio).ceil();

      if (targetCount <= 0) continue;

      // Select points evenly distributed (non-consecutive)
      final List<dynamic> selectedPoints = [];
      if (points.length <= 2) {
        // If only 1-2 points, take them all
        selectedPoints.addAll(points);
      } else {
        // Calculate step size to distribute points evenly
        final double step = points.length / targetCount;
        for (int i = 0; i < targetCount; i++) {
          final index = (i * step).round();
          if (index < points.length) {
            selectedPoints.add(points[index]);
          }
        }
      }

      sampledPoints.addAll(selectedPoints);
      totalSampled += selectedPoints.length;

      trackStats.add({
        'trackId': int.parse(trackId),
        'originalCount': points.length,
        'sampledCount': selectedPoints.length,
      });
    }

    return {
      'points': sampledPoints,
      'totalSampled': totalSampled,
      'trackStats': trackStats,
    };
  }

  /// Generates a synthetic user ID for NoiseCapture tracks
  ///
  /// @param trackId The original track ID
  /// @return Synthetic user ID string
  static String generateSyntheticUserId(String trackId) {
    return 'noisecapture_track_$trackId';
  }

  /// Checks if a user ID belongs to NoiseCapture dataset
  ///
  /// @param userId The user ID to check
  /// @return True if this is a NoiseCapture synthetic user
  static bool isNoiseCaptureUser(String userId) {
    return userId.startsWith('noisecapture');
  }

  /// Load and sample the dataset with automatic path resolution
  ///
  /// @return Map containing sampled points and statistics
  static Future<Map<String, dynamic>> loadAndSampleDataset({bool local = false}) async {
    List<dynamic> pointsFeatures = [];
    List<dynamic> tracksFeatures = [];

    if (local) {
      // Get the absolute path to the project root
      final scriptPath = Platform.script.toFilePath();
      final projectRoot = _findProjectRoot(Directory(scriptPath).parent);

      if (projectRoot == null) {
        throw Exception('Could not find project root directory');
      }

      final datasetDir =
          '${projectRoot.path}${Platform.pathSeparator}assets${Platform.pathSeparator}dataset${Platform.pathSeparator}Romania';
      final pointsPath = '$datasetDir${Platform.pathSeparator}points.geojson';
      final tracksPath = '$datasetDir${Platform.pathSeparator}tracks.geojson';

      print('Project root: ${projectRoot.path}');
      print('Dataset directory: $datasetDir');
      print('Loading dataset files...');

      print('Points path: $pointsPath');
      print('Tracks path: $tracksPath');

      pointsFeatures = await _loadGeoJsonFeatures(pointsPath, 'Points');
      tracksFeatures = await _loadGeoJsonFeatures(tracksPath, 'Tracks');
    } else {
      // Try to list files in Firebase Storage first
      await listFirebaseFiles();

      // Fetch dataset from Firebase Storage
      // Requires: firebase_storage package
      final storage = FirebaseStorage.instance;
      final pointsRef = storage.ref().child('assets/dataset/Romania/points.geojson');
      final tracksRef = storage.ref().child('assets/dataset/Romania/tracks.geojson');

      // Use a larger buffer size (60MB) for large files
      const int maxSize = 60 * 1024 * 1024; // 60MB
      final pointsString = await pointsRef.getData(maxSize).then((data) => String.fromCharCodes(data!));
      final tracksString = await tracksRef.getData(maxSize).then((data) => String.fromCharCodes(data!));

      final pointsJson = json.decode(pointsString);
      final tracksJson = json.decode(tracksString);
      if (pointsJson['type'] != 'FeatureCollection') {
        throw const FormatException('Points file from Firebase is not valid GeoJSON FeatureCollection');
      }
      if (tracksJson['type'] != 'FeatureCollection') {
        throw const FormatException('Tracks file from Firebase is not valid GeoJSON FeatureCollection');
      }
      pointsFeatures = pointsJson['features'] as List;
      tracksFeatures = tracksJson['features'] as List;
    }

    // Now return only after features are loaded
    return sampleDataset(
      pointsFeatures: pointsFeatures,
      tracksFeatures: tracksFeatures,
      samplingRatio: 0.25, // Quarter sampling
    );
  }

  /// Verify and display dataset sampling results
  ///
  /// @param result The result map from DatasetSampler.sampleDataset
  static void verifyResultDataset(Map<String, dynamic> result) {
    print('Dataset files found and loaded');
    print('Original points: ${result['originalPointCount']}');
    print('Sampled points: ${result['sampledPointCount']}');
    print('Reduction: ${result['reductionPercentage'].toStringAsFixed(1)}%');
    print('Tracks processed: ${result['processedTrackCount']}');

    final sampledPoints = result['sampledPoints'] as List;

    // Show first sampled points
    print('\nFirst sampled points:');
    for (int i = 0; i < 10 && i < sampledPoints.length; i++) {
      final point = sampledPoints[i];
      final props = point['properties'];
      final coords = point['geometry']['coordinates'];
      print('  ${i + 1}. Track ${props['pk_track']}: ${props['noise_level']}dB at ${coords[1]}, ${coords[0]}');
    }

    print('  ...');

    // Show last sampled points
    final totalSampled = sampledPoints.length;
    for (int i = totalSampled - 5; i < totalSampled && i >= 0; i++) {
      final point = sampledPoints[i];
      final props = point['properties'];
      final coords = point['geometry']['coordinates'];
      print('  ${i + 1}. Track ${props['pk_track']}: ${props['noise_level']}dB at ${coords[1]}, ${coords[0]}');
    }

    // Verify synthetic user ID generation
    final trackStats = result['trackStatistics'] as List;
    if (trackStats.isNotEmpty) {
      final firstTrackId = trackStats.first['trackId'].toString();
      final syntheticUserId = generateSyntheticUserId(firstTrackId);

      if (isNoiseCaptureUser(syntheticUserId)) {
        print('\nUser ID generation verified');
        print('Sample synthetic user ID: $syntheticUserId');
      } else {
        print('\nError: User ID generation failed');
      }
    }

    print('\nDataset sampling completed successfully');
  }

  /// Find the project root directory by looking for pubspec.yaml
  ///
  /// @param currentDir The directory to start searching from
  /// @return The project root directory or null if not found
  static Directory? _findProjectRoot(Directory currentDir) {
    Directory dir = currentDir;

    // Look for pubspec.yaml file which indicates the project root
    while (true) {
      final pubspecFile = File('${dir.path}${Platform.pathSeparator}pubspec.yaml');
      if (pubspecFile.existsSync()) {
        return dir;
      }

      // Move up one directory
      final parent = dir.parent;
      if (parent.path == dir.path) {
        // Reached filesystem root without finding pubspec.yaml
        break;
      }
      dir = parent;
    }

    return null;
  }
}
