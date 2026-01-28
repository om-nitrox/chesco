import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_client.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/app_scaffold.dart';

/// ================= PROVIDER =================

class ProfileProvider extends ChangeNotifier {
  bool loading = true;

  String coachType = "FRIENDLY";
  int dailyDrillTime = 30;

  int? blitzRating;
  int? rapidRating;
  int? bulletRating;

  Future<void> loadProfile() async {
    try {
      loading = true;
      notifyListeners();

      final userId = AppSession.userId!;
      final res = await ApiClient.dio.get("/users/$userId");

      coachType = res.data["coachType"] ?? "FRIENDLY";
      dailyDrillTime = res.data["dailyDrillTime"] ?? 30;

      blitzRating = res.data["chessRating"]?["blitz"];
      rapidRating = res.data["chessRating"]?["rapid"];
      bulletRating = res.data["chessRating"]?["bullet"];
    } catch (e) {
      debugPrint("Profile load error: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String coach,
    required int drillTime,
  }) async {
    try {
      final userId = AppSession.userId!;
      await ApiClient.dio.put(
        "/users/$userId",
        data: {
          "coachType": coach,
          "dailyDrillTime": drillTime,
        },
      );

      coachType = coach;
      dailyDrillTime = drillTime;
      notifyListeners();
    } catch (e) {
      debugPrint("Profile update error: $e");
    }
  }
}

/// ================= SCREEN =================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileProvider()..loadProfile(),
      child: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return AppScaffold(
            title: "Profile",
            child: ListView(
              children: [
                // ♟️ RATINGS
                _RatingCard(
                  blitz: provider.blitzRating,
                  rapid: provider.rapidRating,
                  bullet: provider.bulletRating,
                ),

                const SizedBox(height: 20),

                // 🧠 COACH TYPE
                _SectionTitle("Coach Style"),
                _CoachSelector(
                  selected: provider.coachType,
                  onChanged: (v) {
                    provider.updateProfile(
                      coach: v,
                      drillTime: provider.dailyDrillTime,
                    );
                  },
                ),

                const SizedBox(height: 20),

                // ⏱️ DAILY DRILL TIME
                _SectionTitle("Daily Drill Time"),
                _DrillTimeSelector(
                  selected: provider.dailyDrillTime,
                  onChanged: (v) {
                    provider.updateProfile(
                      coach: provider.coachType,
                      drillTime: v,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// ================= WIDGETS =================

class _RatingCard extends StatelessWidget {
  final int? blitz;
  final int? rapid;
  final int? bullet;

  const _RatingCard({
    this.blitz,
    this.rapid,
    this.bullet,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Chess.com Ratings",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _ratingRow("Blitz", blitz),
          _ratingRow("Rapid", rapid),
          _ratingRow("Bullet", bullet),
        ],
      ),
    );
  }

  Widget _ratingRow(String label, int? rating) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            rating != null ? rating.toString() : "--",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _CoachSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _CoachSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const options = ["FRIENDLY", "STRICT", "ROASTER"];

    return Wrap(
      spacing: 10,
      children: options.map((o) {
        final selectedColor =
            selected == o ? Colors.green : Colors.grey;
        return ChoiceChip(
          label: Text(o),
          selected: selected == o,
          selectedColor: selectedColor.withOpacity(0.3),
          onSelected: (_) => onChanged(o),
        );
      }).toList(),
    );
  }
}

class _DrillTimeSelector extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _DrillTimeSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const times = [15, 30, 60];

    return Wrap(
      spacing: 10,
      children: times.map((t) {
        return ChoiceChip(
          label: Text("$t min"),
          selected: selected == t,
          onSelected: (_) => onChanged(t),
        );
      }).toList(),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
}
