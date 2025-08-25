import 'package:flutter/material.dart';
import 'package:noise_map/helpers/date_time_helper.dart';
import 'package:noise_map/helpers/time_extensions.dart';
import 'package:noise_map/models/filter_model.dart';
import 'package:noise_map/models/tag_model.dart';
import 'package:noise_map/providers/filter_provider.dart';
import 'package:noise_map/providers/record_tag_provider.dart';
import 'package:noise_map/widgets/sized_card.dart';
import 'package:noise_map/widgets/styled_chips.dart';
import 'package:provider/provider.dart';


class FilterWidget extends StatelessWidget {
  final bool isActive;
  final bool isAnonymous;
  final Widget child;

  const FilterWidget({
    Key? key,
    required this.isActive,
    required this.isAnonymous,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isActive
          ? null
          : () {
              showLockedFilterDialog(context, isAnonymous);
            },
      child: SizedCard(
        child: Opacity(
          opacity: isActive ? 1.0 : 0.5,
          child: child,
        ),
      ),
    );
  }
}

class UserRecordingsFilterWidget extends StatelessWidget {
  const UserRecordingsFilterWidget({
    Key? key,
    required this.isEnabled,
    required this.isAnonymous,
  }) : super(key: key);

  final bool isEnabled;
  final bool isAnonymous;

  @override
  Widget build(BuildContext context) {
    return FilterWidget(
      isActive: isEnabled,
      isAnonymous: isAnonymous,
      child: InkWell(
        onTap: isEnabled
            ? () {
                Provider.of<FilterProvider>(context, listen: false)
                    .toggleShowOnlyMyRecordings();
              }
            : null,
        child: ListTile(
          leading: const Icon(Icons.person),
          contentPadding: const EdgeInsets.all(4.0),
          title: const Text('Show only my recordings'),
          trailing: Switch(
            value: Provider.of<FilterProvider>(context)
                .filter
                .showOnlyMyRecordings,
            onChanged: isEnabled
                ? (value) {
                    Provider.of<FilterProvider>(context, listen: false)
                        .showOnlyMyRecordings = value;
                  }
                : null,
          ),
        ),
      ),
    );
  }
}

class FilterWithChipsWidget extends StatelessWidget {
  const FilterWithChipsWidget({
    Key? key,
    required this.isActive,
    required this.isAnonymous,
    required this.title,
    required this.chips,
    this.footer,
    this.iconData = Icons.filter_alt,
  }) : super(key: key);

  final bool isActive;
  final bool isAnonymous;
  final String title;
  final List<Widget> chips;
  final String? footer;
  final IconData iconData;

  @override
  Widget build(BuildContext context) {
    return FilterWidget(
      isActive: isActive,
      isAnonymous: isAnonymous,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(4.0),
            leading: Icon(iconData),
            title: Text(title),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Wrap(
              children: chips,
            ),
          ),
          if (footer != null)
            Column(
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    footer!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class DateRangeFilterWidget extends StatelessWidget {
  const DateRangeFilterWidget({
    Key? key,
    required this.isEnabled,
    required this.isAnonymous,
  }) : super(key: key);

  final bool isEnabled;
  final bool isAnonymous;

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    final filter = filterProvider.filter;

    return FilterWithChipsWidget(
      isActive: isEnabled,
      isAnonymous: isAnonymous,
      title: 'Date range',
      footer: getSelectedDateRangeText(filter.dateRange),
      iconData: Icons.calendar_month,
      chips: DateRangeEnum.values.map(
        (dateRange) {
          final selectedDateRange = filter.dateRange;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: StyledFilterChip(
              iconData: Icons.calendar_today,
              label: dateRange.toStringReadable(),
              isSelected: selectedDateRange == dateRange,
              onSelected: isEnabled
                  ? (bool isSelected) {
                      if (isSelected) {
                        filterProvider.dateRange = dateRange;
                      } else {
                        filterProvider.dateRange = DateRangeEnum.allTime;
                      }
                    }
                  : null,
            ),
          );
        },
      ).toList(),
    );
  }
}

class TimeOfDayRangeFilterWidget extends StatelessWidget {
  const TimeOfDayRangeFilterWidget({
    Key? key,
    required this.isEnabled,
    required this.isAnonymous,
  }) : super(key: key);

  final bool isEnabled;
  final bool isAnonymous;

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    final filter = filterProvider.filter;

    return FilterWithChipsWidget(
      isActive: isEnabled,
      isAnonymous: isAnonymous,
      title: 'Time of day range',
      footer: getSelectedTimeOfDayRangeText(filter.timeOfDayRange),
      iconData: Icons.access_time,
      chips: TimeOfDayRangeEnum.values.map(
        (timeOfDayRange) {
          final selectedTimeOfDayRange = filter.timeOfDayRange;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: StyledFilterChip(
              label: timeOfDayRange.toStringReadable(),
              isSelected: selectedTimeOfDayRange == timeOfDayRange,
              onSelected: isEnabled
                  ? (isSelected) {
                      if (isSelected) {
                        filterProvider.timeOfDayRange = timeOfDayRange;
                      } else {
                        filterProvider.timeOfDayRange = TimeOfDayRangeEnum.wholeDay;
                      }
                    }
                  : null,
            ),
          );
        },
      ).toList(),
    );
  }
}

class TagFilterWidget extends StatefulWidget {
  const TagFilterWidget({
    Key? key,
    required this.isEnabled,
    required this.isAnonymous,
    required this.isRecord,
  }) : super(key: key);

  final bool isEnabled;
  final bool isAnonymous;
  final bool isRecord;

  @override
  State<TagFilterWidget> createState() => _TagFilterWidgetState();
}

class _TagFilterWidgetState extends State<TagFilterWidget> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final FilterProvider filterProvider = Provider.of<FilterProvider>(context);

    final RecordTagProvider recordTagProvider =
        Provider.of<RecordTagProvider>(context);

    final TagEnum selectedTag =
        widget.isRecord ? recordTagProvider.tag : filterProvider.filter.tag;

    return FilterWithChipsWidget(
      isActive: widget.isEnabled,
      isAnonymous: widget.isAnonymous,
      title: 'Tag',
      iconData: Icons.tag,
      chips: TagEnum.values.map(
        (tag) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: StyledFilterChip(
              iconData: widget.isRecord && tag == TagEnum.any
                  ? null
                  : getIconData(
                      tag.toStringReadable(),
                    ),
              label: widget.isRecord && tag == TagEnum.any
                  ? 'None'
                  : tag.toStringReadable().toUpperCamelCase(),
              isSelected: selectedTag == tag,
              onSelected: widget.isEnabled
                  ? (bool isSelected) {
                      if (isSelected) {
                        if (widget.isRecord) {
                          recordTagProvider.tag = tag;
                        } else {
                          filterProvider.tag = tag;
                        }
                      } else {
                        if (widget.isRecord) {
                          recordTagProvider.tag = TagEnum.any;
                        } else {
                          filterProvider.tag = TagEnum.any;
                        }
                      }
                    }
                  : null,
            ),
          );
        },
      ).toList(),
    );
  }
}

void showLockedFilterDialog(BuildContext context, bool isAnonymous) {
  if (isAnonymous) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Log in to record noise measurements, get points, '
              'and unlock this filter',
        ),
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Not enough points to unlock this filter, '
              'record more noise measurements',
        ),
      ),
    );
  }
}
