import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/chess_webview_widget.dart';
import 'puzzle_play_screen.dart';

class PuzzleListScreen extends StatefulWidget {
  final List<String> puzzleIds;

  const PuzzleListScreen({
    super.key,
    required this.puzzleIds,
  });

  @override
  State<PuzzleListScreen> createState() => _PuzzleListScreenState();
}

class _PuzzleListScreenState extends State<PuzzleListScreen> {
  bool loading = true;
  List<Map<String, dynamic>> puzzles = [];

  @override
  void initState() {
    super.initState();
    loadSessionPuzzles();
  }

  Future<void> loadSessionPuzzles() async {
    try {
      setState(() => loading = true);

      final List<Map<String, dynamic>> loaded = [];

      for (final id in widget.puzzleIds) {
        // Rating puzzle placeholder
        if (id.startsWith("RATING_")) {
          loaded.add({
            "_id": id,
            "isRating": true,
            "solved": false,
          });
          continue;
        }

        final res = await ApiClient.dio.get("/puzzles/$id");
        loaded.add(res.data);
      }

      puzzles = loaded;
    } catch (e) {
      debugPrint("Session puzzle load error: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  int get solvedCount =>
      puzzles.where((p) => p["solved"] == true).length;

  bool get allSolved =>
      puzzles.isNotEmpty && solvedCount == puzzles.length;

  Map<String, dynamic>? get nextUnsolved {
    for (final p in puzzles) {
      if (p["solved"] != true) return p;
    }
    return null;
  }

  Future<void> _openPuzzle(Map<String, dynamic> puzzle) async {
    if (puzzle["isRating"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Rating puzzles coming soon 🚧"),
        ),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PuzzlePlayScreen(puzzle: puzzle),
      ),
    );

    await loadSessionPuzzles();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: "Puzzle Session",
      showBack: true,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : puzzles.isEmpty
              ? const Center(
                  child: Text(
                    "No puzzles for today",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔢 PROGRESS
                    Text(
                      "Progress: $solvedCount / ${puzzles.length}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// 🎉 SESSION COMPLETE
                    if (allSolved)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.15),
                          borderRadius:
                              BorderRadius.circular(10),
                          border:
                              Border.all(color: Colors.green),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "🎉 Puzzle Session Complete!",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text("Back to Drill"),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 12),

                    /// 🧩 PUZZLE LIST
                    Expanded(
                      child: ListView.separated(
                        itemCount: puzzles.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final p = puzzles[index];
                          final solved = p["solved"] == true;
                          final isNext =
                              nextUnsolved?["_id"] ==
                                  p["_id"];

                          return GestureDetector(
                            onTap: () => _openPuzzle(p),
                            child: Container(
                              padding:
                                  const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isNext
                                    ? Colors.blue
                                        .withOpacity(0.15)
                                    : Colors.black26,
                                borderRadius:
                                    BorderRadius.circular(10),
                                border: Border.all(
                                  color: solved
                                      ? Colors.green
                                      : isNext
                                          ? Colors.blue
                                          : Colors.grey,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceBetween,
                                    children: [
                                      Text(
                                        p["isRating"] == true
                                            ? "RATING PUZZLE"
                                            : p["classification"] ??
                                                "PUZZLE",
                                        style: TextStyle(
                                          fontWeight:
                                              FontWeight.bold,
                                          color: solved
                                              ? Colors.green
                                              : isNext
                                                  ? Colors.blue
                                                  : Colors
                                                      .white,
                                        ),
                                      ),
                                      Icon(
                                        solved
                                            ? Icons.check_circle
                                            : Icons.extension,
                                        color: solved
                                            ? Colors.green
                                            : Colors.grey,
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  if (p["fen"] != null &&
                                      p["isRating"] !=
                                          true)
                                    SizedBox(
                                      height: 140,
                                      width: 140,
                                      child:
                                          ChessWebViewWidget(
                                        fen: p["fen"],
                                        isBlackSide:
                                            false,
                                      ),
                                    ),

                                  const SizedBox(height: 8),

                                  Text(
                                    solved
                                        ? "Solved"
                                        : isNext
                                            ? "Next puzzle"
                                            : "Tap to solve",
                                    style: const TextStyle(
                                      color:
                                          Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
