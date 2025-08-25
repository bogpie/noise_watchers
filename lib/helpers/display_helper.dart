import 'package:flutter/material.dart';

double screenWidth(context) => MediaQuery.of(context).size.width;

double screenHeight(context) => MediaQuery.of(context).size.height;

bool isLandscape(context) =>
    MediaQuery.of(context).orientation == Orientation.landscape;

bool isPortrait(context) =>
    MediaQuery.of(context).orientation == Orientation.portrait;

