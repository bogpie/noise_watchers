import 'package:flutter/material.dart';

class SizedCard extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;
  final EdgeInsets padding;
  final EdgeInsets margin;

  const SizedCard({
    Key? key,
    this.width,
    this.height,
    this.child,
    this.margin = const EdgeInsets.all(4.0),
    this.padding = const EdgeInsets.all(8.0),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? 900,
      height: height,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Card(
          elevation: 4,
          margin: margin,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
