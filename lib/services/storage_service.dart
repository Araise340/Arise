import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/training_category.dart';

class StorageService {
  static const _key = 'training_categories';

  Future<List<TrainingCategory>> loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return [];
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => TrainingCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCategories(List<TrainingCategory> categories) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(categories.map((e) => e.toJson()).toList());
    await prefs.setString(_key, jsonStr);
  }
}
