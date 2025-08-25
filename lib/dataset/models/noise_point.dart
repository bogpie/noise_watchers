class NoisePoint {
  final double latitude;
  final double longitude;
  final double noiseLevel;
  final DateTime timestamp;
  final int trackId;
  final double gpsAccuracy;

  NoisePoint({
    required this.latitude,
    required this.longitude,
    required this.noiseLevel,
    required this.timestamp,
    required this.trackId,
    required this.gpsAccuracy,
  });

  factory NoisePoint.fromGeoJson(Map<String, dynamic> feature) {
    final coords = feature['geometry']['coordinates'] as List;
    final props = feature['properties'] as Map<String, dynamic>;

    return NoisePoint(
      latitude: coords[1].toDouble(),
      longitude: coords[0].toDouble(),
      noiseLevel: props['noise_level'].toDouble(),
      timestamp: DateTime.parse(props['time_ISO8601']),
      trackId: props['pk_track'],
      gpsAccuracy: props['accuracy']?.toDouble() ?? 0.0,
    );
  }

  @override
  String toString() {
    return 'NoisePoint(lat: ${latitude.toStringAsFixed(4)}, lng: ${longitude.toStringAsFixed(4)}, dB: ${noiseLevel.toStringAsFixed(1)}, track: $trackId)';
  }
}
