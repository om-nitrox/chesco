import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_scaffold.dart';
import 'analysis_provider.dart';
import 'game_analysis_screen.dart';

class GamesListScreen extends StatelessWidget {
  const GamesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // 🔥 PROVIDER CREATED ONCE PER SCREEN
      create: (_) => AnalysisProvider()..loadGames(),
      child: Consumer<AnalysisProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (provider.games.isEmpty) {
            return const AppScaffold(
              title: "Analysis",
              child: Center(
                child: Text(
                  "No games found",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            );
          }

          return AppScaffold(
            title: "Analysis",
            child: RefreshIndicator(
              onRefresh: () async {
                await provider.loadGames(force: true);
              },
              child: ListView.builder(
                key: const PageStorageKey("games-list"), // 🔥 FIX
                itemCount: provider.games.length,
                itemBuilder: (context, i) {
                  final g = provider.games[i];

                  return ListTile(
                    title: Text(
                      "Game ${provider.games.length - i}",
                    ),
                    subtitle: Text(
                      g["result"] ?? "Result",
                    ),
                    trailing:
                        const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              GameAnalysisScreen(game: g),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
