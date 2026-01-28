import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_scaffold.dart';
import 'home_provider.dart';
import 'widgets/streak_card.dart';
import 'widgets/drill_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeProvider()..loadHome(),
      child: Consumer<HomeProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return AppScaffold(
            title: "Home",
            child: Column(
              children: [
                // 🔥 STREAK CARD
                StreakCard(
                  currentStreak: provider.currentStreak,
                  longestStreak: provider.longestStreak,
                ),

                const SizedBox(height: 16),

                // 🧠 DAILY DRILL CARD
                if (!provider.drillExists)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      "Today's drill not generated yet.\nPlease check again at your scheduled time.",
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  DrillCard(
                    drillCompleted: provider.drillCompleted,
                    drillId: provider.drillId,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
