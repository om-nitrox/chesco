import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/primary_button.dart';
import 'widgets/drill_section_tile.dart';

class DrillScreen extends StatefulWidget {
  final String drillId;

  const DrillScreen({
    super.key,
    required this.drillId,
  });

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  bool loading = true;
  Map<String, dynamic>? drill;

  @override
  void initState() {
    super.initState();
    loadDrill();
  }

  Future<void> loadDrill() async {
    try {
      setState(() => loading = true);

      final res =
          await ApiClient.dio.get("/drills/today/${widget.drillId}");

      drill = res.data;
    } catch (e) {
      debugPrint("Failed to load drill: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> finishDrill(BuildContext context) async {
    await ApiClient.dio.post("/drills/complete/${widget.drillId}");
    Navigator.pop(context); // back to Home
  }

  String _titleForSection(Map<String, dynamic> section) {
    switch (section["type"]) {
      case "PUZZLES":
        return "Puzzles";
      case "OPENING":
        return "Opening Review";
      case "MIDDLEGAME":
        return "Middlegame Review";
      case "ENDGAME":
        return "Endgame Review";
      default:
        return section["type"];
    }
  }

  String _subtitleForSection(Map<String, dynamic> section) {
    if (section["type"] == "PUZZLES") {
      final p = section["puzzles"];
      return
          "${p["total"]} puzzles • "
          "${p["fromUserGames"]} from your games • "
          "${p["fromRating"]} rating based";
    }

    final insights = section["insights"] as List? ?? [];
    return "${insights.length} key positions";
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: "Daily Drill",
      showBack: true,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : drill == null
              ? const Center(
                  child: Text(
                    "Failed to load drill",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Training",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// 🔥 SECTIONS (DYNAMIC)
                    ...List.generate(
                      drill!["sections"].length,
                      (i) {
                        final section = drill!["sections"][i];

                        return DrillSectionTile(
                          title: _titleForSection(section),
                          minutes: section["time"] ?? 0,
                          subtitle: _subtitleForSection(section),
                          onTap: () {
                            // 🔜 Next step:
                            // PUZZLES -> Puzzle flow
                            // OPENING/MIDDLE/ENDGAME -> Insight viewer
                          },
                        );
                      },
                    ),

                    const Spacer(),

                    /// ✅ FINISH BUTTON
                    PrimaryButton(
                      text: "Finish Drill",
                      onTap: () => finishDrill(context),
                    ),
                  ],
                ),
    );
  }
}
