class AppSession {
  /// Logged-in user's backend id
  static String? userId;

  /// Logged-in user's chess.com username
  /// (used for board orientation, eval bar perspective, sync, etc.)
  static String? chessComUsername;

  /// Optional helper to clear session on logout
  static void clear() {
    userId = null;
    chessComUsername = null;
  }
}
