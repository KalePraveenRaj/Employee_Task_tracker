import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AssignTaskScreen extends StatefulWidget {
  const AssignTaskScreen({super.key});

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final deadlineController = TextEditingController();

  List<Map<String, dynamic>> employees = [];

  String? selectedEmployeeId;
  String? selectedPriority;

  final List<String> priorities = ["Low", "Medium", "High"];

  @override
  void initState() {
    super.initState();
    loadEmployees();
  }

  /// LOAD EMPLOYEES
  Future<void> loadEmployees() async {
    final snapshot = await FirebaseFirestore.instance.collection("users").get();

    setState(() {
      employees = snapshot.docs.map((doc) {
        final data = doc.data();
        data["id"] = doc.id;
        return data;
      }).toList();
    });
  }

  /// DATE PICKER
  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      deadlineController.text = "${picked.year}-${picked.month}-${picked.day}";
    }
  }

  /// ASSIGN TASK
  Future<void> assignTask() async {
    if (titleController.text.isEmpty ||
        selectedEmployeeId == null ||
        selectedPriority == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    await FirebaseFirestore.instance.collection("tasks").add({
      "title": titleController.text.trim(),
      "description": descriptionController.text.trim(),
      "assignedTo": selectedEmployeeId,
      "priority": selectedPriority,
      "status": "pending",
      "deadline": deadlineController.text,
      "createdAt": Timestamp.now(),
    });

    Navigator.pop(context);
  }

  /// RESPONSIVE WIDTH
  double getFormWidth(double width) {
    if (width > 1200) return 600; // desktop
    if (width > 800) return 500; // tablet
    return double.infinity; // mobile
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Assign Task")),

      body: LayoutBuilder(
        builder: (context, constraints) {
          double width = getFormWidth(constraints.maxWidth);

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),

                child: Card(
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(25),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.assignment_add, size: 50),

                        const SizedBox(height: 20),

                        /// TITLE
                        TextField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: "Task Title",
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 15),

                        /// DESCRIPTION
                        TextField(
                          controller: descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: "Description",
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 15),

                        /// EMPLOYEE
                        DropdownButtonFormField<String>(
                          hint: const Text("Select Employee"),
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          value: selectedEmployeeId,
                          items: employees.map((emp) {
                            return DropdownMenuItem<String>(
                              value: emp["id"],
                              child: Text(emp["name"] ?? "Employee"),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedEmployeeId = value;
                            });
                          },
                        ),

                        const SizedBox(height: 15),

                        /// PRIORITY
                        DropdownButtonFormField<String>(
                          hint: const Text("Select Priority"),
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          value: selectedPriority,
                          items: priorities.map((p) {
                            return DropdownMenuItem(value: p, child: Text(p));
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedPriority = value;
                            });
                          },
                        ),

                        const SizedBox(height: 15),

                        /// DEADLINE
                        TextField(
                          controller: deadlineController,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: "Deadline",
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          onTap: pickDate,
                        ),

                        const SizedBox(height: 25),

                        /// BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: assignTask,
                            child: const Text("Assign Task"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
