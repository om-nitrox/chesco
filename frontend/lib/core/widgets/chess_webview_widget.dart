import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ChessWebViewWidget extends StatefulWidget {
  final String fen;
  final bool isBlackSide;

  /// Optional arrow rendering
  final String? from;
  final String? to;
  final String? arrowColor;

  /// 🔥 NEW: move callback
  final ValueChanged<String>? onMovePlayed;

  const ChessWebViewWidget({
    super.key,
    required this.fen,
    required this.isBlackSide,
    this.from,
    this.to,
    this.arrowColor,
    this.onMovePlayed,
  });

  @override
  State<ChessWebViewWidget> createState() => _ChessWebViewWidgetState();
}

class _ChessWebViewWidgetState extends State<ChessWebViewWidget> {
  late final WebViewController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)

      /// ♻️ Existing channel (READY signal)
      ..addJavaScriptChannel(
        'Flutter',
        onMessageReceived: (msg) {
          debugPrint("🟢 WebView says: ${msg.message}");
          if (msg.message == "READY") {
            _ready = true;
            _sync();
          }
        },
      )

      /// 🔥 NEW: Move channel
      ..addJavaScriptChannel(
        'MoveChannel',
        onMessageReceived: (msg) {
          final move = msg.message;
          debugPrint("♟️ Move played: $move");

          if (widget.onMovePlayed != null) {
            widget.onMovePlayed!(move);
          }
        },
      )

      ..loadFlutterAsset('assets/chess/board.html');
  }

  Future<void> _sync() async {
    if (!_ready) return;

    final side = widget.isBlackSide ? "black" : "white";
    final fenJson = jsonEncode(widget.fen);

    await _controller.runJavaScript(
      "setOrientation('$side');",
    );

    await _controller.runJavaScript(
      "setFen($fenJson);",
    );

    if (widget.from != null &&
        widget.to != null &&
        widget.arrowColor != null) {
      // wait a frame to ensure board is ready
      await Future.delayed(const Duration(milliseconds: 120));

      await _controller.runJavaScript(
        "showArrow('${widget.from}','${widget.to}','${widget.arrowColor}');",
      );
    } else {
      await _controller.runJavaScript("clearArrow();");
    }
  }

  @override
  void didUpdateWidget(covariant ChessWebViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}
