import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  static final SettingsService _inst = SettingsService._internal();
  factory SettingsService() => _inst;
  SettingsService._internal();

  String? _localeCode; // e.g. 'vi' or 'en'
  String? get localeCode => _localeCode;

  Future<void> init() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('locale');
    if (raw != null && raw.isNotEmpty) {
      _localeCode = raw;
    } else {
      _localeCode = 'vi';  // Default to Vietnamese
      await sp.setString('locale', 'vi');
    }
  }

  Future<void> setLocale(String? code) async {
    _localeCode = code;
    final sp = await SharedPreferences.getInstance();
    if (code == null) {
      await sp.remove('locale');
    } else {
      await sp.setString('locale', code);
    }
    notifyListeners();
  }
}

final settings = SettingsService();
