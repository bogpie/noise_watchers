import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:noise_map/models/reward_model.dart';
import 'package:noise_map/screens/splash_screen.dart';
import 'package:noise_map/widgets/filter/filter_column.dart';
import 'package:provider/provider.dart';

import '../providers/filter_provider.dart';
import '../repository/firebase_repository.dart';
import '../widgets/hover_icon_button.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({Key? key}) : super(key: key);
  static const routeName = '/filter';

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late Future<UserProgress> _calculateUserProgressFuture;

  @override
  void initState() {
    super.initState();
    _calculateUserProgressFuture = calculateUserProgress();
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    bool isAnonymous = user == null || user.isAnonymous;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Filter',
        ),
        actions: [
          HoverIconButton(
            onPressed: () {
              Provider.of<FilterProvider>(context, listen: false).resetFilter();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Filter has been reset'),
                ),
              );
            },
            icon: const Icon(
              Icons.delete,
            ),
            tooltip: "Reset filter",
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: FutureBuilder<UserProgress>(
              future: _calculateUserProgressFuture,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data == null) {
                    return const Center(
                      child: Text('No data'),
                    );
                  }
                  final UserProgress userProgress = snapshot.data!;
                  return FilterColumn(
                    userProgress: userProgress,
                    isAnonymous: isAnonymous,
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                    ),
                  );
                } else {
                  return const SplashScreen();
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
