import 'package:flutter/cupertino.dart';
import 'package:noise_map/models/reward_model.dart';

import 'filter_widgets.dart';

class FilterColumn extends StatelessWidget {
  final UserProgress userProgress;
  final bool isAnonymous;

  const FilterColumn({
    Key? key,
    required this.userProgress,
    required this.isAnonymous,
  }) : super(key: key);


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        UserRecordingsFilterWidget(
          isEnabled: userProgress.points >=
              rewards[RewardType.silver.index].pointsRequired,
          isAnonymous: isAnonymous,
        ),
        const SizedBox(height: 8),
        TimeOfDayRangeFilterWidget(
          isEnabled: userProgress.points >=
              rewards[RewardType.bronze.index].pointsRequired,
          isAnonymous: isAnonymous,
        ),
        const SizedBox(height: 8),
        DateRangeFilterWidget(
          isEnabled: userProgress.points >=
              rewards[RewardType.gold.index].pointsRequired,
          isAnonymous: isAnonymous,
        ),
        const SizedBox(height: 8),
        TagFilterWidget(
          isEnabled: userProgress.points >=
              rewards[RewardType.platinum.index].pointsRequired,
          isAnonymous: isAnonymous,
          isRecord: false,
        ),
      ],
    );
  }
}
