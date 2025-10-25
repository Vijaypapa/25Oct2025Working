import 'package:shared_preferences/shared_preferences.dart';

class QuotaService {
  static const String _likesKey = 'daily_likes';
  static const String _superLikesKey = 'daily_superlikes';
  static const String _messagesKey = 'daily_messages';
  static const String _profilesViewedKey = 'profiles_viewed';
  static const String _lastResetKey = 'last_reset_date';

  static Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  static Future<void> _checkReset() async {
    final prefs = await _prefs;
    final lastReset = prefs.getString(_lastResetKey);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toString();

    if (lastReset != today) {
      await prefs.setInt(_likesKey, 0);
      await prefs.setInt(_superLikesKey, 0);
      await prefs.setInt(_messagesKey, 0);
      await prefs.setInt(_profilesViewedKey, 0);
      await prefs.setString(_lastResetKey, today);
    }
  }

  static Future<bool> canLike() async {
    await _checkReset();
    final prefs = await _prefs;
    final likesUsed = prefs.getInt(_likesKey) ?? 0;
    return likesUsed < 20;
  }

  static Future<bool> canSuperLike() async {
    await _checkReset();
    final prefs = await _prefs;
    final superLikesUsed = prefs.getInt(_superLikesKey) ?? 0;
    return superLikesUsed < 5;
  }

  static Future<bool> canMessage() async {
    await _checkReset();
    final prefs = await _prefs;
    final messagesUsed = prefs.getInt(_messagesKey) ?? 0;
    return messagesUsed < 2;
  }

  static Future<bool> canViewProfile(bool isVerified) async {
    if (isVerified) return true;

    await _checkReset();
    final prefs = await _prefs;
    final profilesViewed = prefs.getInt(_profilesViewedKey) ?? 0;
    return profilesViewed < 10;
  }

  static Future<void> incrementLikes() async {
    await _checkReset();
    final prefs = await _prefs;
    final current = prefs.getInt(_likesKey) ?? 0;
    await prefs.setInt(_likesKey, current + 1);
  }

  static Future<void> incrementSuperLikes() async {
    await _checkReset();
    final prefs = await _prefs;
    final current = prefs.getInt(_superLikesKey) ?? 0;
    await prefs.setInt(_superLikesKey, current + 1);
  }

  static Future<void> incrementMessages() async {
    await _checkReset();
    final prefs = await _prefs;
    final current = prefs.getInt(_messagesKey) ?? 0;
    await prefs.setInt(_messagesKey, current + 1);
  }

  static Future<void> incrementProfilesViewed() async {
    await _checkReset();
    final prefs = await _prefs;
    final current = prefs.getInt(_profilesViewedKey) ?? 0;
    await prefs.setInt(_profilesViewedKey, current + 1);
  }

  static Future<Map<String, int>> getUsageStats() async {
    await _checkReset();
    final prefs = await _prefs;
    return {
      'likesUsed': prefs.getInt(_likesKey) ?? 0,
      'superLikesUsed': prefs.getInt(_superLikesKey) ?? 0,
      'messagesUsed': prefs.getInt(_messagesKey) ?? 0,
      'profilesViewed': prefs.getInt(_profilesViewedKey) ?? 0,
    };
  }
}