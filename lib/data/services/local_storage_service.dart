import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../models/trip_model.dart';

class LocalStorageService {
  // ─── Box Names ────────────────────────
  static const String _tripsBox = 'trips_box';
  static const String _userBox = 'user_box';

  // ─── SharedPreferences Keys ───────────
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _isDarkKey = 'is_dark';
  static const String _onboardingKey = 'onboarding_done';

  // ═══════════════════════════════════════
  // HIVE INIT
  // ═══════════════════════════════════════
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_tripsBox);
    await Hive.openBox(_userBox);
  }

  // ═══════════════════════════════════════
  // AUTH TOKEN - SharedPreferences
  // ═══════════════════════════════════════

  /// Save auth token after login
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    print('✅ Token saved to SharedPreferences');
  }

  /// Get saved token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Delete token on logout
  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    print('✅ Token removed from SharedPreferences');
  }

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ═══════════════════════════════════════
  // USER DATA - SharedPreferences
  // ═══════════════════════════════════════

  /// Save user data locally
  static Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode(user.toMap());
    await prefs.setString(_userKey, userJson);
    print('✅ User saved to SharedPreferences');
  }

  /// Get saved user
  static Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;
    return UserModel.fromMap(jsonDecode(userJson));
  }

  /// Delete user data on logout
  static Future<void> deleteUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // ═══════════════════════════════════════
  // TRIPS CACHE - Hive
  // ═══════════════════════════════════════

  /// Save trips list to Hive (offline cache)
  static Future<void> saveTrips(List<TripModel> trips) async {
    final box = Hive.box(_tripsBox);
    final tripsJson = trips.map((t) => t.toMap()).toList();
    await box.put('all_trips', tripsJson);
    await box.put('saved_at', DateTime.now().toIso8601String());
    print('✅ ${trips.length} trips saved to Hive');
  }

  /// Get trips from Hive cache
  static Future<List<TripModel>> getTrips() async {
    final box = Hive.box(_tripsBox);
    final data = box.get('all_trips');
    if (data == null) return [];

    final list = (data as List);
    print('✅ ${list.length} trips loaded from Hive cache');
    return list
        .map((e) => TripModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Save single trip to Hive
  static Future<void> saveTrip(TripModel trip) async {
    final box = Hive.box(_tripsBox);
    await box.put('trip_${trip.id}', trip.toMap());
    print('✅ Trip "${trip.title}" saved to Hive');
  }

  /// Delete trip from Hive
  static Future<void> deleteTrip(String tripId) async {
    final box = Hive.box(_tripsBox);
    await box.delete('trip_$tripId');
    print('✅ Trip $tripId deleted from Hive');
  }

  /// Clear all cached trips
  static Future<void> clearTrips() async {
    final box = Hive.box(_tripsBox);
    await box.clear();
    print('✅ All trips cleared from Hive');
  }

  // ═══════════════════════════════════════
  // SETTINGS - SharedPreferences
  // ═══════════════════════════════════════
  static Future<void> setDarkTheme(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isDarkKey, val);
  }

  static Future<bool> isDarkTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isDarkKey) ?? false;
  }

  static Future<void> setOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  static Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  // ═══════════════════════════════════════
  // CLEAR ALL (Logout)
  // ═══════════════════════════════════════
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await Hive.box(_tripsBox).clear();
    await Hive.box(_userBox).clear();
    print('✅ All local storage cleared');
  }
}