import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (!_initialized) {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
    }
  }

  Future<void> saveMap(String key, Map<String, String> data) async {
    await init();
    final jsonStr = jsonEncode(data);
    print('Saving to $key: $jsonStr'); // Debug log
    await _prefs.setString(key, jsonStr);
    
    // Verify save
    final saved = _prefs.getString(key);
    print('Verified $key: $saved'); // Debug log
  }

  Future<Map<String, String>> loadMap(String key) async {
    await init();
    final jsonStr = _prefs.getString(key);
    print('Loading from $key: $jsonStr'); // Debug log
    
    if (jsonStr == null || jsonStr.isEmpty) {
      return {};
    }
    
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, v.toString()));
  }

  Future<void> saveString(String key, String value) async {
    await init();
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }
}

final storage = StorageService();