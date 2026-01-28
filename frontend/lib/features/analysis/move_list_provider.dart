import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';

class MoveListProvider extends ChangeNotifier {
  final String gameId;

  MoveListProvider(this.gameId);

  bool loading = true;
  List<Map<String, dynamic>> moves = [];

  Future<void> loadMoves() async {
    try {
      loading = true;
      notifyListeners();

      final res =
          await ApiClient.dio.get("/analysis/moves/$gameId");

      final List data = res.data ?? [];

      moves = data.map<Map<String, dynamic>>((m) {
        return {
          // 🔥 REQUIRED
          "_id": m["_id"],

          // move info
          "moveNumber": m["moveNumber"],
          "playedMove": m["playedMove"],

          // 🔥 NEW (FOR ARROWS)
          "fromSquare": m["fromSquare"],
          "toSquare": m["toSquare"],

          "bestMove": m["bestMove"],
          "classification": m["classification"],
          "phase": m["phase"],

          // eval
          "evalBefore": m["evalBefore"],
          "evalAfter": m["evalAfter"],
          "evalDrop": m["evalDrop"],

          // board
          "fenBefore": m["fenBefore"],
          "fenAfter": m["fenAfter"],

          // optional cached explanation
          "explanation": m["explanation"],
        };
      }).toList();

      // safety sort
      moves.sort(
        (a, b) =>
            (a["moveNumber"] ?? 0).compareTo(b["moveNumber"] ?? 0),
      );
    } catch (e) {
      debugPrint("Move load error: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
