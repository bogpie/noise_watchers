// ignore_for_file: constant_identifier_names

import 'package:flutter/material.dart';

class TagModel {
  final String name;

  TagModel({
    required this.name,
  });

}

IconData getIconData(String tag) {
  switch (tag) {
    case 'crowd':
      return Icons.people;
    case 'industrial':
      return Icons.build;
    case 'music':
      return Icons.music_note;
    case 'nature':
      return Icons.eco;
    case 'traffic':
      return Icons.traffic;
    case 'other':
      return Icons.question_mark;
    default:
      return Icons.more_horiz;
  }
}

final List<TagModel> tags = [
  TagModel(
    name: 'any',
  ),
  TagModel(
    name: 'crowd',
  ),
  TagModel(
    name: 'industrial',
  ),
  TagModel(
    name: 'music',
  ),
  TagModel(
    name: 'nature',
  ),
  TagModel(
    name: 'traffic',
  ),
  TagModel(
    name: 'other',
  ),
];

enum TagEnum {
  any,
  crowd,
  industrial,
  music,
  nature,
  traffic,
  other,
}

extension TagEnumExtension on TagEnum {
  String toStringReadable() {
    switch (this) {
      case TagEnum.any:
        return 'any';
      case TagEnum.crowd:
        return 'crowd';
      case TagEnum.industrial:
        return 'industrial';
      case TagEnum.music:
        return 'music';
      case TagEnum.nature:
        return 'nature';
      case TagEnum.traffic:
        return 'traffic';
      case TagEnum.other:
        return 'other';
      default:
        return 'any';
    }
  }
}