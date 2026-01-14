import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost/daily_planner_api/api.php';
    }
    // Android emulator (if running on real phone use your PC IP: http://192.168.x.x/daily_planner_api/api.php)
    return 'http://10.0.2.2/daily_planner_api/api.php';
  }

  static Future<List<Task>> getAllTasks() async {
    final res = await http.get(Uri.parse(baseUrl));
    final data = jsonDecode(res.body);
    if (data['success'] == true) {
      return (data['data'] as List).map((e) => Task.fromJson(e)).toList();
    }
    throw Exception(data['message'] ?? 'Failed to load tasks');
  }

  static Future<List<Task>> getTasksByDate(String date) async {
    final res = await http.get(Uri.parse('$baseUrl?date=$date'));
    final data = jsonDecode(res.body);
    if (data['success'] == true) {
      return (data['data'] as List).map((e) => Task.fromJson(e)).toList();
    }
    throw Exception(data['message'] ?? 'Failed to load tasks by date');
  }

  static Future<Map<String, dynamic>> createTask(Task task) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toJson()),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateTask(Task task) async {
    final res = await http.put(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toJson()),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteTask(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl?id=$id'));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> toggleCompletion(
    int id,
    bool isCompleted,
  ) async {
    final res = await http.put(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id, 'is_completed': isCompleted ? 1 : 0}),
    );
    return jsonDecode(res.body);
  }
}
