import 'package:flutter/material.dart';

class StyledFilterChip extends StatelessWidget {
  final IconData? iconData;
  final String label;
  final bool isSelected;
  final ValueChanged<bool>? onSelected;

  const StyledFilterChip({
    super.key,
    this.iconData,
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: Theme.of(context).colorScheme.primary,
        width: 1.0,
      ),
      selectedColor: Theme.of(context).colorScheme.primary,
      label: Row(
        children: [
          Visibility(
            visible: !isSelected && iconData != null,
            child: Icon(
              iconData,
              color: isSelected
                  ? Colors.white
                  : Theme.of(context).colorScheme.primary,
              size: 16.0,
            ),
          ),
          Visibility(
            visible: !isSelected && iconData != null,
            child: const SizedBox(width: 8.0),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? Colors.white
                      : Theme.of(context).colorScheme.primary,
                ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: onSelected,
    );
  }
}

class StyledChip extends StatelessWidget {
  final IconData? iconData;
  final String label;

  const StyledChip({
    super.key,
    this.iconData,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      side: BorderSide(
        color: Theme.of(context).colorScheme.primary,
        width: 1.0,
      ),
      label: Row(
        children: [
          Icon(
            iconData,
            size: 16.0,
          ),
          const SizedBox(width: 8.0),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }
}
