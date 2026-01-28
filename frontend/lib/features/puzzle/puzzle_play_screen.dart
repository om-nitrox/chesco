import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/chess_webview_widget.dart';
import '../../core/widgets/primary_button.dart';

class PuzzlePlayScreen extends StatefulWidget {
  final Map<String, dynamic> puzzle;

  const PuzzlePlayScreen({
    super.key,
    required this.puzzle,
  });

  @override
  State<PuzzlePlayScreen> createState() => _PuzzlePlayScreenState();
}

class _PuzzlePlayScreenState extends State<PuzzlePlayScreen> {
  static const int totalSeconds = 60;

  Timer? _timer;
  int remaining = totalSeconds;

  bool submitting = false;
  bool? correct;
  String? message;

  String? selectedMove; // 🔥 board se aaya move

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (remaining <= 1) {
        t.cancel();
        _onTimeUp();
      } else {
        setState(() => remaining--);
      }
    });
  }

  Future<void> _onTimeUp() async {
    if (submitting || correct != null) return;

    setState(() {
      correct = false;
      message = "Time up ⏱️";
    });

    await Future.delayed(const Duration(seconds: 1));
    if (mounted) Navigator.pop(context);
  }

  Future<void> submitMove() async {
    if (submitting || selectedMove == null || correct != null) return;

    _timer?.cancel();

    setState(() {
      submitting = true;
      message = null;
      correct = null;
    });

    try {
      final res = await ApiClient.dio.post(
        "/puzzles/solve/${widget.puzzle["_id"]}",
        data: {
          "move": selectedMove, // 🔥 board move
        },
      );

      final isCorrect = res.data["correct"] == true;

      setState(() {
        correct = isCorrect;
        message = isCorrect ? "Correct ✅" : "Wrong ❌";
      });

      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() {
        correct = false;
        message = "Error submitting move";
      });
    } finally {
      submitting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fen = widget.puzzle["fen"];

    return AppScaffold(
      title: "Puzzle",
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// ⏱ TIMER
          Text(
            "Time left: $remaining s",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: remaining <= 10 ? Colors.red : Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          /// ♟️ BOARD (MOVE CAPTURE ENABLED)
          if (fen != null)
            SizedBox(
              height: 320,
              width: 320,
              child: ChessWebViewWidget(
                fen: fen,
                isBlackSide: false,
                onMovePlayed: (move) {
                  if (correct != null) return;
                  setState(() {
                    selectedMove = move;
                  });
                },
              ),
            ),

          const SizedBox(height: 16),

          /// 🧠 CLASSIFICATION
          Text(
            widget.puzzle["classification"] ?? "TACTIC",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _colorFor(widget.puzzle["classification"]),
            ),
          ),

          const SizedBox(height: 12),

          /// ♟️ SELECTED MOVE DISPLAY
          if (selectedMove != null)
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 16,
              ),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue),
              ),
              child: Text(
                "Selected move: $selectedMove",
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          const SizedBox(height: 16),

          /// ▶️ SUBMIT
          PrimaryButton(
            text: submitting ? "Checking..." : "Submit Move",
            onTap: (submitting || selectedMove == null || correct != null)
                ? null
                : submitMove,
          ),

          const SizedBox(height: 16),

          /// ✅ RESULT
          if (message != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (correct == true ? Colors.green : Colors.red)
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: correct == true ? Colors.green : Colors.red,
                ),
              ),
              child: Text(
                message!,
                style: TextStyle(
                  color: correct == true ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Color _colorFor(String? c) {
  switch (c) {
    case "BLUNDER":
      return Colors.red;
    case "MISTAKE":
      return Colors.orange;
    default:
      return Colors.blueGrey;
  }
}
