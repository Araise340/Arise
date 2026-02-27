import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business_idea.dart';

class BusinessStorageService {
  static const _key = 'business_ideas';

  Future<List<BusinessIdea>> loadIdeas() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return [];
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => BusinessIdea.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveIdeas(List<BusinessIdea> ideas) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(ideas.map((e) => e.toJson()).toList()));
  }
}
