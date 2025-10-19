import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TaskStorage {
  static const key = 'tasks_list';

  Future<void> saveTasks(List<Map<String, dynamic>> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(tasks));
  }

  Future<List<Map<String, dynamic>>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);
    if (data == null) return [];
    final List decoded = jsonDecode(data);
    return decoded.cast<Map<String, dynamic>>();
  }
}
