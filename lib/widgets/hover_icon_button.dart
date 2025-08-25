import 'package:flutter/material.dart';
import 'package:noise_map/helpers/color_helper.dart';

class HoverIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Icon icon;
  final Color? color;
  final String? tooltip;
  final Color? hoverColor;

  const HoverIconButton({
    Key? key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.color,
    this.hoverColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: icon,
      color: color ?? Theme.of(context).iconTheme.color,
      hoverColor: hoverColor ?? ColorExtension.hoverColor,
      tooltip: tooltip,
    );
  }
}
