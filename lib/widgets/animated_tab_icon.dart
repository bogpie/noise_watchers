import 'package:flutter/material.dart';

class AnimatedTabIcon extends StatelessWidget {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final bool isActive;
  final Color activeColor;
  final Color inactiveColor;
  final Duration duration;

  const AnimatedTabIcon({
    Key? key,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.isActive,
    required this.activeColor,
    this.inactiveColor = Colors.grey,
    this.duration = const Duration(milliseconds: 350),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: duration,
      firstChild: Icon(
        inactiveIcon,
        color: inactiveColor,
      ),
      secondChild: Icon(
        activeIcon,
        color: activeColor,
      ),
      crossFadeState:
      isActive ? CrossFadeState.showSecond : CrossFadeState.showFirst,
    );
  }
}
