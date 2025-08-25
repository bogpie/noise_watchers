import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../screens/map_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/record_screen.dart';
import '../screens/rewards_screen.dart';
import 'animated_tab_icon.dart';

class TabItem {
  final Widget screen;
  final IconData icon;
  final IconData inactiveIcon;
  final String label;

  const TabItem({
    required this.screen,
    required this.icon,
    required this.label,
    required this.inactiveIcon,
  });
}

final List<TabItem> _tabs = [
  const TabItem(
    screen: RecordScreen(),
    icon: Icons.mic,
    inactiveIcon: Icons.mic_none_outlined,
    label: 'Record',
  ),
  const TabItem(
    screen: MapScreen(),
    icon: Icons.map,
    inactiveIcon: Icons.map_outlined,
    label: 'Map',
  ),
  const TabItem(
    screen: RewardsScreen(),
    icon: Icons.star,
    inactiveIcon: Icons.star_outline,
    label: 'Rewards',
  ),
  const TabItem(
    screen: ProfileScreen(),
    icon: Icons.person,
    inactiveIcon: Icons.person_outline,
    label: 'Profile',
  ),
];

class ContentWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabChanged;
  final bool isWide;

  const ContentWidget({
    Key? key,
    required this.currentIndex,
    required this.onTabChanged,
    required this.isWide,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return isWide
        ? WideContentWidget(
            currentIndex: currentIndex,
            onTabChanged: onTabChanged,
          )
        : NarrowContentWidget(
            currentIndex: currentIndex,
            onTabChanged: onTabChanged,
          );
  }
}

class NarrowContentWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  const NarrowContentWidget({
    Key? key,
    required this.currentIndex,
    required this.onTabChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: _tabs[currentIndex].screen,
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: kIsWeb,
        showUnselectedLabels: kIsWeb,
        currentIndex: currentIndex,
        onTap: onTabChanged,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        items: _tabs
            .map(
              (tab) => BottomNavigationBarItem(
                icon: AnimatedTabIcon(
                  activeIcon: tab.icon,
                  inactiveIcon: tab.inactiveIcon,
                  isActive: currentIndex == _tabs.indexOf(tab),
                  activeColor: Theme.of(context).colorScheme.primary,
                ),
                label: tab.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class WideContentWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  const WideContentWidget({
    Key? key,
    required this.currentIndex,
    required this.onTabChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        /*
         Used to make the navigation rail scrollable if there isn't
         enough space to display all the tabs
        */
        LayoutBuilder(
          builder: (context, constraint) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraint.maxHeight),
                child: IntrinsicHeight(
                  child: NavigationRail(
                    selectedIndex: currentIndex,
                    onDestinationSelected: onTabChanged,
                    labelType: kIsWeb
                        ? NavigationRailLabelType.all
                        : NavigationRailLabelType.selected,
                    selectedIconTheme: IconThemeData(
                        color: Theme.of(context).colorScheme.primary),
                    unselectedIconTheme:
                        const IconThemeData(color: Colors.grey),
                    destinations: _tabs
                        .map(
                          (tab) => NavigationRailDestination(
                            icon: AnimatedTabIcon(
                              activeIcon: tab.icon,
                              inactiveIcon: tab.inactiveIcon,
                              isActive: currentIndex == _tabs.indexOf(tab),
                              activeColor:
                                  Theme.of(context).colorScheme.primary,
                            ),
                            label: Text(tab.label),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            );
          },
        ),
        const VerticalDivider(thickness: 1, width: 1),
        Expanded(
          child: _tabs[currentIndex].screen,
        ),
      ],
    );
  }
}
