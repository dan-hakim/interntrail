import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/application.dart';

/// Saves and loads applications on the phone.
class ApplicationStorage {
  static const _key = 'applications';

  Future<List<Application>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return [];

    final items = jsonDecode(text) as List<dynamic>;
    return items
        .map((item) => Application.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<Application> applications) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(applications.map((a) => a.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
