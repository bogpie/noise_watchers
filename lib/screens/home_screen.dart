import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers/display_helper.dart';
import '../providers/tab_provider.dart';
import '../widgets/content_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: ContentWidget(
        currentIndex: Provider.of<TabProvider>(context).currentIndex,
        onTabChanged: (int index) {
          setState(
            () => _currentIndex = index,
          );
          Provider.of<TabProvider>(context, listen: false).currentIndex = _currentIndex;
        },
        isWide: isLandscape(context),
      ),
    );
  }
}
