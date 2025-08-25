import 'package:flutter/material.dart';
import 'package:noise_map/helpers/time_extensions.dart';
import 'package:noise_map/widgets/sized_card.dart';

import '../../models/reward_model.dart';

class RewardsWidget extends StatelessWidget {
  final UserProgress userProgress;

  const RewardsWidget({
    required this.userProgress,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedCard(
      child: Column(
        children: rewards.map(
          (Reward reward) {
            final bool hasEnoughPoints =
                userProgress.points >= reward.pointsRequired;
            final double opacity = hasEnoughPoints ? 1.0 : 0.5;

            return Opacity(
              opacity: opacity,
              child: ListTile(
                leading: hasEnoughPoints
                    ? const Icon(
                        Icons.lock_open,
                        color: Colors.green,
                      )
                    : const Icon(
                        Icons.lock,
                        color: Colors.red,
                      ),
                title: Text('${reward.type.name.toUpperCamelCase()} reward'),
                subtitle: Text(reward.description),
                trailing: Text(
                  '${reward.pointsRequired} '
                  '${reward.pointsRequired == 1 ? 'point' : 'points'}',
                ),
                onTap: hasEnoughPoints
                    ? () => showClaimedRewardDialog(context, reward)
                    : () => showUnclaimedRewardDialog(context, reward),
              ),
            );
          },
        ).toList(),
      ),
    );
  }
}

void showClaimedRewardDialog(BuildContext context, Reward reward) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'This filter is unlocked. Go to the map filter screen to use it.',
      ),
    ),
  );
}

void showUnclaimedRewardDialog(BuildContext context, Reward reward) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'This filter is locked. Record more noise measurements to unlock.',
      ),
    ),
  );
}
