import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:noise_map/screens/splash_screen.dart';
import 'package:noise_map/widgets/hover_icon_button.dart';
import 'package:noise_map/widgets/sized_card.dart';

import '../helpers/time_extensions.dart';
import '../models/period_model.dart';
import '../models/reward_model.dart';
import '../repository/firebase_repository.dart';
import '../widgets/forbidden_widget.dart';
import '../widgets/rewards/rewards_widget.dart';

class RewardsScreen extends StatefulWidget {
  static const routeName = '/rewards';

  const RewardsScreen({Key? key}) : super(key: key);

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  late Future<UserProgress> _calculateUserProgressFuture;
  Future<int> _calculateWeeklyProgressFuture = calculateWeeklyProgress();

  @override
  void initState() {
    super.initState();
    _calculateUserProgressFuture = calculateUserProgress();
    _calculateWeeklyProgressFuture = calculateWeeklyProgress();
  }

  @override
  Widget build(BuildContext context) {
    bool isAnonymous = FirebaseAuth.instance.currentUser?.isAnonymous ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rewards',
        ),
        actions: [
          HoverIconButton(
            onPressed: () {
              showInfoDialog(context);
            },
            icon: Icon(
              Icons.info,
              color: Theme.of(context).colorScheme.primary,
            ),
            tooltip: "Show details",
          )
        ],
      ),
      body: (isAnonymous)
          ? const ForbiddenWidget()
          : Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: FutureBuilder<UserProgress>(
                  future: _calculateUserProgressFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      if (snapshot.data == null) {
                        return const Center(
                          child: Text('No data'),
                        );
                      }
                      final UserProgress userProgress = snapshot.data!;
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedCard(
                              child: Center(
                                child: Text(
                                  'You have a total of ${userProgress.points} '
                                  '${userProgress.points == 1 ? 'point' : 'points'}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            // Combined weekly progress and leaderboard card
                            FutureBuilder<int>(
                              future: _calculateWeeklyProgressFuture,
                              builder: (context, weeklySnapshot) {
                                final weeklyPoints = weeklySnapshot.hasData ? weeklySnapshot.data! : 0;
                                return SizedCard(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(right: 12.0),
                                            decoration: const BoxDecoration(
                                              color: Colors.amber,
                                              shape: BoxShape.circle,
                                            ),
                                            padding: const EdgeInsets.all(8.0),
                                            child: const Icon(
                                              Icons.calendar_today,
                                              color: Colors.white,
                                              size: 24,
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'This week',
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'You have $weeklyPoints ${weeklyPoints == 1 ? 'point' : 'points'}',
                                                style: const TextStyle(
                                                  fontStyle: FontStyle.italic,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      // TODO: Fetch and display top 3 users for this week
                                      const ListTile(
                                        leading: CircleAvatar(child: Text('1')),
                                        title: Text('Andreea A.'),
                                        subtitle: Text('12 points', style: TextStyle(fontStyle: FontStyle.italic)),
                                      ),
                                      const ListTile(
                                        leading: CircleAvatar(child: Text('2')),
                                        title: Text('Marian B.'),
                                        subtitle: Text('9 points', style: TextStyle(fontStyle: FontStyle.italic)),
                                      ),
                                      ListTile(
                                        leading: const CircleAvatar(child: Text('3')),
                                        title: const Text(
                                          'Bogdan P.',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '$weeklyPoints ${weeklyPoints == 1 ? 'point' : 'points'}',
                                          style: const TextStyle(fontStyle: FontStyle.italic),
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.pushNamed(context, '/leaderboard');
                                          },
                                          child: const Text('View More'),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            SizedCard(
                              child: Column(
                                children: [
                                  const Text(
                                    'Today\'s progress',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Column(
                                    children: userProgress.claimedToday.entries.map(
                                      (MapEntry<String, bool> entry) {
                                        return ListTile(
                                          title: Text(entry.key.toUpperCamelCase()),
                                          leading: entry.value
                                              ? const Icon(
                                                  Icons.check,
                                                  color: Colors.green,
                                                )
                                              : const Icon(
                                                  Icons.close,
                                                  color: Colors.red,
                                                ),
                                        );
                                      },
                                    ).toList(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 8.0,
                            ),
                            RewardsWidget(
                              userProgress: userProgress,
                            ),
                          ],
                        ),
                      );
                    } else {
                      return const Center(
                        child: SplashScreen(),
                      );
                    }
                  },
                ),
              ),
            ),
    );
  }

  void showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Points Information'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'You earn 1 point for each recording in the following periods:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),

            // Text('Morning: 6 AM - 11:59 AM'),
            // Text('Afternoon: 12 PM - 5:59 PM'),
            // Text('Evening: 6 PM - 11:59 PM'),
            // Text('Night: 12 AM - 5:59 AM'),

            for (var period in periods)
              Text(
                '${period.name}: '
                '${TimeOfDayExtension.format(period.startTime)} - '
                '${TimeOfDayExtension.format(period.endTime)}',
              ),
            const SizedBox(height: 16),
            const Text('Please note: You can only earn 1 point per period per day.'),
            const SizedBox(height: 8),
            const Text('Weekly progress resets at the end of this week, on Sunday 23\:59 EEST \(Romania time\).'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
