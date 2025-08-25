class NoiseTrack {
  final int trackId;
  final String trackUuid;
  final double averageNoiseLevel;
  final DateTime startTime;
  final List<String> tags;
  final double? pleasantness;

  NoiseTrack({
    required this.trackId,
    required this.trackUuid,
    required this.averageNoiseLevel,
    required this.startTime,
    required this.tags,
    this.pleasantness,
  });

  factory NoiseTrack.fromGeoJson(Map<String, dynamic> feature) {
    final props = feature['properties'] as Map<String, dynamic>;

    // Parse tags - they might be comma-separated string or array
    List<String> parsedTags = [];
    if (props['tags'] != null) {
      if (props['tags'] is String) {
        parsedTags =
            props['tags'].toString().split(',').map((s) => s.trim()).toList();
      } else if (props['tags'] is List) {
        parsedTags = List<String>.from(props['tags']);
      }
    }

    return NoiseTrack(
      trackId: props['pk_track'],
      trackUuid: props['track_uuid'] ?? '',
      averageNoiseLevel: props['noise_level'].toDouble(),
      startTime: DateTime.parse(props['time_ISO8601']),
      tags: parsedTags,
      pleasantness: props['pleasantness']?.toDouble(),
    );
  }

  @override
  String toString() {
    return 'NoiseTrack(id: $trackId, dB: ${averageNoiseLevel.toStringAsFixed(1)}, tags: $tags)';
  }
}
