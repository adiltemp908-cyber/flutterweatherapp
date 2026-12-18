import 'package:shared_preferences/shared_preferences.dart';

/// Remembers who is signed in, so the app doesn't ask again after a restart.
///
/// This uses shared_preferences: a small key-value store kept on the phone.
/// It is NOT encrypted, so never save a password here.
class SessionStorage {
  SessionStorage({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  // The "names" the values are saved under.
  static const _emailKey = 'session_email';
  static const _savedAtKey = 'session_saved_at'; // milliseconds since 1970

  /// After this long, the user has to sign in again.
  static const sessionLength = Duration(days: 30);

  /// Called when sign-in succeeds.
  Future<void> save(String email) async {
    try {
      await _prefs.setString(_emailKey, email);
      await _prefs.setInt(_savedAtKey, DateTime.now().millisecondsSinceEpoch);
    } catch (_) {
      // If saving fails, the user is simply asked to sign in again next time.
    }
  }

  /// Returns the signed-in email, or null if nobody is signed in
  /// (or the saved session has expired).
  Future<String?> readEmail() async {
    try {
      final email = await _prefs.getString(_emailKey);
      final savedAt = await _prefs.getInt(_savedAtKey);
      if (email == null || savedAt == null) return null;

      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(savedAt),
      );
      if (age > sessionLength) {
        await clear();
        return null;
      }
      return email;
    } catch (_) {
      return null;
    }
  }

  /// Called on sign out.
  Future<void> clear() async {
    try {
      await _prefs.remove(_emailKey);
      await _prefs.remove(_savedAtKey);
    } catch (_) {
      // Nothing useful to do if this fails.
    }
  }
}
