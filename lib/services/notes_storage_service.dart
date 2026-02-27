import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_category.dart';

class NotesStorageService {
  static const _key = 'note_categories';

  Future<List<NoteCategory>> loadNoteCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return [];
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => NoteCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveNoteCategories(List<NoteCategory> categories) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(categories.map((e) => e.toJson()).toList());
    await prefs.setString(_key, jsonStr);
  }
}
