import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _savedTripsKey = 'saved_trips';

  Future<void> saveTrip(Map<String, dynamic> tripData) async {
    final prefs = await SharedPreferences.getInstance();
    final trips = await getSavedTrips();
    tripData['saved_at'] = DateTime.now().toIso8601String();
    trips.add(tripData);
    await prefs.setString(_savedTripsKey, jsonEncode(trips));
  }

  Future<List<Map<String, dynamic>>> getSavedTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final tripsJson = prefs.getString(_savedTripsKey);
    if (tripsJson == null) return [];
    final decoded = jsonDecode(tripsJson) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> clearTrips() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_savedTripsKey);
  }
}
