import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:noise_map/providers/filter_provider.dart';
import 'package:noise_map/providers/record_tag_provider.dart';
import 'package:noise_map/providers/tab_provider.dart';
import 'package:noise_map/screens/auth_screen.dart';
import 'package:noise_map/screens/filter_screen.dart';
import 'package:noise_map/screens/home_screen.dart';
import 'package:noise_map/screens/map_screen.dart';
import 'package:noise_map/screens/record_screen.dart';
import 'package:noise_map/screens/rewards_screen.dart';
import 'package:noise_map/screens/splash_screen.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const NoiseWatcherApp());
}

class NoiseWatcherApp extends StatelessWidget {
  const NoiseWatcherApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color themeColor = const Color.fromARGB(255, 63, 17, 177);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<FilterProvider>(
          create: (context) => FilterProvider()..loadState(),
        ),
        ChangeNotifierProvider<TabProvider>(
          create: (context) => TabProvider()..loadState(),
        ),
        ChangeNotifierProvider<RecordTagProvider>(
          create: (context) => RecordTagProvider()..loadState(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NoiseWatchers',
        theme: ThemeData().copyWith(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: themeColor, // #3f11b1
          ),
          iconTheme: IconThemeData(
            color: themeColor,
          ),
          listTileTheme: ListTileThemeData(
            iconColor: themeColor,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.onInverseSurface,
            ),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: themeColor,
            iconTheme: IconThemeData(
              color: themeColor,
            ),
            toolbarTextStyle: TextTheme(
              titleLarge: TextStyle(
                color: themeColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ).bodyMedium,
            titleTextStyle: TextTheme(
              titleLarge: TextStyle(
                color: themeColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ).titleLarge,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: themeColor,
            ),
          ),
        ),
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }

            if (snapshot.hasError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(snapshot.error.toString()),
                ),
              );
            }
            if (snapshot.hasData) {
              return const HomeScreen();
            }
            return const AuthScreen();
          },
        ),
        routes: {
          RecordScreen.routeName: (context) => const RecordScreen(),
          MapScreen.routeName: (context) => const MapScreen(),
          FilterScreen.routeName: (context) => const FilterScreen(),
          RewardsScreen.routeName: (context) => const RewardsScreen(),
        },
      ),
    );
  }
}
