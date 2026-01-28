import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/session/app_session.dart';

class AnalysisProvider extends ChangeNotifier {
  bool loading = false;

  // 🔥 STRONGLY TYPED
  final List<Map<String, dynamic>> games = [];

  Future<void> loadGames({bool force = false}) async {
    try {
      if (loading) return;

      loading = true;
      notifyListeners();

      // 🔑 CLEAR OLD STATE (MOST IMPORTANT)
      games.clear();

      final userId = AppSession.userId;
      if (userId == null) {
        throw Exception("User not logged in");
      }

      final res =
          await ApiClient.dio.get("/analysis/games/$userId");

      final List data = res.data ?? [];

      for (final g in data) {
        if (g is Map<String, dynamic>) {
          games.add(g);
        }
      }
    } catch (e) {
      debugPrint("Analysis load error: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
