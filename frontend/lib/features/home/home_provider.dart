import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/session/app_session.dart';

class HomeProvider extends ChangeNotifier {
  bool loading = true;

  int currentStreak = 0;
  int longestStreak = 0;

  String? drillId;
  bool drillCompleted = false;
  bool drillExists = true;

  Future<void> loadHome() async {
    try {
      loading = true;
      notifyListeners();

      final userId = AppSession.userId;
      if (userId == null) {
        throw Exception("User not logged in");
      }

      // 1️⃣ Fetch user profile (streak + chess.com username)
      final userRes = await ApiClient.dio.get("/users/$userId");

      currentStreak = userRes.data["currentStreak"] ?? 0;
      longestStreak = userRes.data["longestStreak"] ?? 0;

      // 🔥 VERY IMPORTANT: store chess.com username in session
      AppSession.chessComUsername =
          userRes.data["chessComUsername"];

      // 2️⃣ Fetch today's drill
      try {
        final drillRes =
            await ApiClient.dio.get("/drills/today/$userId");

        if (drillRes.data == null) {
          drillExists = false;
        } else {
          drillExists = true;
          drillId = drillRes.data["_id"];
          drillCompleted =
              drillRes.data["completed"] ?? false;
        }
      } catch (_) {
        drillExists = false;
      }
    } catch (e) {
      debugPrint("Home load error: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
