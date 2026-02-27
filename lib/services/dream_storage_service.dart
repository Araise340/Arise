import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dream_entry.dart';

class DreamStorageService {
  static const _key = 'dream_entries';

  Future<Map<String, DreamEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return {};
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return map.map(
      (k, v) => MapEntry(k, DreamEntry.fromJson(v as Map<String, dynamic>)),
    );
  }

  Future<void> saveEntries(Map<String, DreamEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(entries.map((k, v) => MapEntry(k, v.toJson())));
    await prefs.setString(_key, jsonStr);
  }
}
