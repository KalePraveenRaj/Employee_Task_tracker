import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // LOGIN
  static Future<User?> login(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  // REGISTER
  static Future<void> register(
    String name,
    String email,
    String password,
    String department,
  ) async {
    final user = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _db.collection("users").doc(user.user!.uid).set({
      "name": name,
      "email": email,
      "department": department,
      "role": "employee",
    });
  }

  // GET USERS
  static Future<List<Map<String, dynamic>>> getUsers() async {
    final snapshot = await _db.collection("users").get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data["id"] = doc.id;
      return data;
    }).toList();
  }

  // CREATE TASK
  static Future<void> createTask(Map<String, dynamic> task) async {
    await _db.collection("tasks").add(task);
  }

  // GET TASKS
  static Future<List<Map<String, dynamic>>> getTasks(String token) async {
    final snapshot = await _db.collection("tasks").get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data["id"] = doc.id;
      return data;
    }).toList();
  }

  // UPDATE TASK
  static Future<void> updateTask(String id, String status) async {
    await _db.collection("tasks").doc(id).update({"status": status});
  }

  // DELETE TASK
  static Future<void> deleteTask(String id) async {
    await _db.collection("tasks").doc(id).delete();
  }
}
