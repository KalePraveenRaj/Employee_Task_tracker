import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://localhost:8080";

  // ================= LOGIN =================
  static Future<String?> login(
    String email,
    String password,
    String role,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password, "role": role}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["token"];
      }

      return null;
    } catch (e) {
      print("Login Error: $e");
      return null;
    }
  }

  // ================= REGISTER =================
  static Future<bool> register(
    String name,
    String email,
    String password,
    String department,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
          "role": "employee",
          "department": department,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Register Error: $e");
      return false;
    }
  }

  // ================= GET TASKS =================
  static Future<List> getTasks(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/tasks/"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      print("Task Error: $e");
      return [];
    }
  }

  // ================= CREATE TASK =================
  static Future<void> createTask(
    String token,
    String title,
    String description,
    String assignedTo,
    String priority,
    String deadline,
  ) async {
    try {
      await http.post(
        Uri.parse("$baseUrl/tasks/"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "title": title,
          "description": description,
          "assigned_to": assignedTo,
          "priority": priority,
          "deadline": deadline,
        }),
      );
    } catch (e) {
      print("Create Task Error: $e");
    }
  }

  // ================= UPDATE TASK STATUS =================
  static Future<void> updateTask(
    String token,
    String taskId,
    String status,
  ) async {
    try {
      await http.put(
        Uri.parse("$baseUrl/tasks/$taskId"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"status": status}),
      );
    } catch (e) {
      print("Update Task Error: $e");
    }
  }

  // ================= DELETE TASK =================
  static Future<void> deleteTask(String token, String id) async {
    try {
      await http.delete(
        Uri.parse("$baseUrl/tasks/$id"),
        headers: {"Authorization": "Bearer $token"},
      );
    } catch (e) {
      print("Delete Task Error: $e");
    }
  }

  // ================= GET USERS =================
  static Future<List> getUsers(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/users/"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      print("Get Users Error: $e");
      return [];
    }
  }
}
