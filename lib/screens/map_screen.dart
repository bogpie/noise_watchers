import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:noise_map/models/recording_session_model.dart';
import 'package:noise_map/screens/splash_screen.dart';
import 'package:provider/provider.dart';

import '../models/filter_model.dart';
import '../providers/filter_provider.dart';
import '../repository/firebase_repository.dart';
import '../widgets/hover_icon_button.dart';
import '../widgets/noise_marker_cluster_widget.dart';
import '../widgets/noise_marker_widget.dart';
import 'filter_screen.dart';

class MapScreen extends StatefulWidget {
  static String routeName = '/location';

  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late LocationData _locationData;
  late final AnimatedMapController _mapController =
      AnimatedMapController(vsync: this);
  late List<Marker> _clusteredMarkers;
  late Marker _currentLocationMarker;
  bool showPersonButton = true;
  FilterModel _filter = FilterModel();
  late Future _getLocationAndMarkersFuture;
  late MapOptions _mapOptions;

  @override
  void initState() {
    super.initState();

    _locationData = LocationData.fromMap({});
    _clusteredMarkers = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _getLocationAndMarkersFuture = getLocationAndMarkers();
  }

  Future<void> getLocationAndMarkers() async {
    // trace performance using Firebase Performance Monitoring
    final Trace trace =
        FirebasePerformance.instance.newTrace('getLocationAndMarkers');
    trace.start();

    // Retrieve the filter state using the Provider
    List<NoiseMarker> noiseMarkers = [];
    _clusteredMarkers = [];

    final location = Location();
    final hasPermission = await location.hasPermission();
    if (hasPermission == PermissionStatus.denied) {
      await location.requestPermission();
    }

    final locationData = await location.getLocation();
    _locationData = locationData;

    _mapOptions = MapOptions(
      maxZoom: 18.0,
      center: LatLng(
        _locationData.latitude ?? 0.0,
        _locationData.longitude ?? 0.0,
      ),
      zoom: 14.0,
      enableMultiFingerGestureRace: true,
    );

    // Get the markers from the database and filter them
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs = await getDataByFilter(_filter);

    for (final doc in docs) {
      final data = doc.data();
      final recordingSessionModel = RecordingSessionModel.fromMap(data);

      NoiseMarker noiseMarker = NoiseMarker(
        point: LatLng(
          recordingSessionModel.latitude,
          recordingSessionModel.longitude,
        ),
        builder: (_) => NoiseMarkerWidget(
          recordingSessionModel: recordingSessionModel,
          mapController: _mapController,
        ),
        recordingSessionModel: recordingSessionModel,
        mapController: _mapController,
      );
      noiseMarkers.add(noiseMarker);
    }

    noiseMarkers = noiseMarkers.toSet().toList();

    _currentLocationMarker = Marker(
      point: LatLng(locationData.latitude!, locationData.longitude!),
      builder: (BuildContext context) {
        return HoverIconButton(
          tooltip: "Current location marker",
          icon: const Icon(
            Icons.person,
            size: 30,
          ),
          hoverColor: Colors.transparent,
          onPressed: () {
            _moveToCurrentLocation();
          },
        );
      },
    );

    _clusteredMarkers = [];
    _clusteredMarkers.addAll(noiseMarkers);
    _clusteredMarkers = _clusteredMarkers.toSet().toList();

    trace.stop();
  }

  void _moveToCurrentLocation() {
    _mapController.animateTo(
      dest: LatLng(
        _locationData.latitude!,
        _locationData.longitude!,
      ),
      rotation: 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    _filter = Provider.of<FilterProvider>(context).filter;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Map',
          style: TextStyle(),
        ),
        actions: [
          PopupMenuButton(
            icon: const Icon(
              Icons.more_vert,
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'filter',
                child: ListTile(
                  leading: const Icon(
                    Icons.filter_alt,
                  ),
                  title: Text(
                    'Filter markers',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              PopupMenuItem(
                value: 'person',
                child: ListTile(
                  leading: Icon(
                    showPersonButton ? Icons.person_off : Icons.person,
                  ),
                  title: Text(
                    showPersonButton
                        ? 'Hide location marker'
                        : 'Show location marker',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              PopupMenuItem(
                value: 'refresh',
                child: ListTile(
                  leading: const Icon(
                    CupertinoIcons.refresh_circled_solid,
                  ),
                  title: Text(
                    'Refresh your location',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'filter':
                  Navigator.pushNamed(context, FilterScreen.routeName);
                  break;
                case 'person':
                  setState(
                    () {
                      showPersonButton = !showPersonButton;
                    },
                  );
                  break;
                case 'refresh':
                  setState(
                    () {
                      _getLocationAndMarkersFuture = getLocationAndMarkers();
                    },
                  );
                  break;
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _getLocationAndMarkersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: SplashScreen());
          } else if (snapshot.hasError) {
            print(snapshot.error);
            print(snapshot.stackTrace);
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            return FlutterMap(
              mapController: _mapController,
              options: _mapOptions,
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                  userAgentPackageName: 'noise_map',
                ),
                NoiseMarkerClusterLayerWidget(
                  markers: _clusteredMarkers.toSet().toList(),
                ),
                if (showPersonButton)
                  MarkerLayer(
                    markers: [
                      _currentLocationMarker,
                    ],
                  ),
              ],
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(
          Icons.my_location,
        ),
        onPressed: () {
          _moveToCurrentLocation();
        },
      ),
    );
  }
}
