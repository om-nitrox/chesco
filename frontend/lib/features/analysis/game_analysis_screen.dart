import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/eval_bar.dart';
import '../../core/widgets/chess_webview_widget.dart';
import '../../core/api/api_client.dart';
import '../../core/session/app_session.dart';
import 'move_list_provider.dart';

class GameAnalysisScreen extends StatefulWidget {
  final Map<String, dynamic> game;

  const GameAnalysisScreen({super.key, required this.game});

  @override
  State<GameAnalysisScreen> createState() => _GameAnalysisScreenState();
}

class _GameAnalysisScreenState extends State<GameAnalysisScreen>
    with SingleTickerProviderStateMixin {
  int cursor = 0;
  bool loadingExplanation = false;

  Map<String, dynamic>? explanation;

  final List<String> fenTimeline = [];
  late bool isUserWhite;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);

    final pgn = widget.game["pgn"] as String;
    final whitePlayer =
        RegExp(r'\[White "(.*)"\]').firstMatch(pgn)?.group(1);

    isUserWhite =
        whitePlayer != null && whitePlayer == AppSession.chessComUsername;
  }

  void _buildFenTimelineOnce(List<Map<String, dynamic>> moves) {
    if (fenTimeline.isNotEmpty) return;

    fenTimeline.add(
      "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
    );

    for (final m in moves) {
      final fen = m["fenAfter"];
      if (fen != null && fen.toString().isNotEmpty) {
        fenTimeline.add(fen.toString());
      }
    }
  }

  Future<void> _fetchExplanation(String moveId) async {
    try {
      setState(() {
        loadingExplanation = true;
        explanation = null;
      });

      final res = await ApiClient.dio.post(
        "/coach/explain-move",
        data: {"moveId": moveId},
      );

      setState(() => explanation = res.data);
    } catch (_) {
      setState(() {
        explanation = {
          "summary": "Explanation unavailable.",
          "goodMoves": [],
          "threats": [],
          "plans": [],
          "concepts": [],
        };
      });
    } finally {
      setState(() => loadingExplanation = false);
    }
  }

  String _arrowColor(String classification) {
    switch (classification) {
      case "BLUNDER":
        return "red";
      case "MISTAKE":
        return "orange";
      case "INACCURACY":
        return "yellow";
      default:
        return "green";
    }
  }

  Widget _buildBulletList(List items) {
    if (items.isEmpty) {
      return const Text(
        "Nothing notable here.",
        style: TextStyle(color: Colors.white54),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map<Widget>(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                "• $e",
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: "Game Analysis",
      showBack: true,
      child: ChangeNotifierProvider(
        create: (_) => MoveListProvider(widget.game["_id"])..loadMoves(),
        child: Consumer<MoveListProvider>(
          builder: (context, provider, _) {
            if (provider.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            _buildFenTimelineOnce(provider.moves);

            final rawEval = cursor == 0
                ? 0.0
                : (provider.moves[cursor - 1]["evalAfter"] ?? 0.0).toDouble();

            /// ===== ARROW DATA (FINAL FIX) =====
            String? from;
            String? to;
            String? arrowColor;

            if (cursor > 0) {
              final move = provider.moves[cursor - 1];

              from = move["fromSquare"];
              to = move["toSquare"];

              if (from != null && to != null) {
                arrowColor =
                    _arrowColor(move["classification"] ?? "");
              }
            }

            return Column(
              children: [
                const SizedBox(height: 8),

                /// ♟️ BOARD + EVAL BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 320,
                      width: 320,
                      child: ChessWebViewWidget(
                        fen: fenTimeline[cursor],
                        isBlackSide: !isUserWhite,
                        from: from,
                        to: to,
                        arrowColor: arrowColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    EvalBar(
                      eval: rawEval,
                      height: 320,
                      isBlackSide: !isUserWhite,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                /// ◀ ▶ NAVIGATION
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous),
                      onPressed: cursor > 0
                          ? () {
                              setState(() {
                                cursor--;
                                explanation = null;
                              });
                            }
                          : null,
                    ),
                    Text(
                      cursor == 0
                          ? "Start Position"
                          : "Move $cursor / ${fenTimeline.length - 1}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next),
                      onPressed: cursor < fenTimeline.length - 1
                          ? () async {
                              setState(() {
                                cursor++;
                                explanation = null;
                              });
                              await _fetchExplanation(
                                provider.moves[cursor - 1]["_id"],
                              );
                            }
                          : null,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                /// 🧠 EXPLANATION
                if (cursor > 0)
                  Expanded(
                    child: loadingExplanation
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : explanation == null
                            ? const SizedBox()
                            : Column(
                                children: [
                                  TabBar(
                                    controller: _tabController,
                                    isScrollable: true,
                                    tabs: const [
                                      Tab(text: "Summary"),
                                      Tab(text: "Threats"),
                                      Tab(text: "Good"),
                                      Tab(text: "Plans"),
                                      Tab(text: "Concepts"),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: TabBarView(
                                      controller: _tabController,
                                      children: [
                                        Text(
                                          explanation!["summary"] ?? "",
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        _buildBulletList(
                                            explanation!["threats"] ?? []),
                                        _buildBulletList(
                                            explanation!["goodMoves"] ?? []),
                                        _buildBulletList(
                                            explanation!["plans"] ?? []),
                                        _buildBulletList(
                                            explanation!["concepts"] ?? []),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
