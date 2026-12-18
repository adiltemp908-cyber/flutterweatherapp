import 'package:shared_preferences/shared_preferences.dart';


class SessionStorage {
  SessionStorage({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  
  static const _emailKey = 'session_email';
  static const _savedAtKey = 'session_saved_at'; 

  
  static const sessionLength = Duration(days: 30);

  
  Future<void> save(String email) async {
    try {
      await _prefs.setString(_emailKey, email);
      await _prefs.setInt(_savedAtKey, DateTime.now().millisecondsSinceEpoch);
    } catch (_) {
      
    }
  }

  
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

  
  Future<void> clear() async {
    try {
      await _prefs.remove(_emailKey);
      await _prefs.remove(_savedAtKey);
    } catch (_) {
      
    }
  }
}
