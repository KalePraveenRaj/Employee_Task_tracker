import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'assign_task_screen.dart';
import 'edit_task_screen.dart';
import 'login_screen.dart';
import 'analytics_screen.dart';

class AdminDashboard extends StatefulWidget {
  final VoidCallback toggleTheme;

  const AdminDashboard({super.key, required this.toggleTheme});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  /// LOGOUT
  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(toggleTheme: widget.toggleTheme),
      ),
      (route) => false,
    );
  }

  /// CHECK OVERDUE TASK
  bool isOverdue(Map<String, dynamic> task) {
    if (task["deadline"] == null || task["deadline"] == "") return false;

    try {
      DateTime deadline = DateTime.parse(task["deadline"]);
      DateTime today = DateTime.now();

      DateTime deadlineDate = DateTime(
        deadline.year,
        deadline.month,
        deadline.day,
      );

      DateTime todayDate = DateTime(today.year, today.month, today.day);

      return deadlineDate.isBefore(todayDate) && task["status"] != "completed";
    } catch (_) {
      return false;
    }
  }

  /// RESPONSIVE DASHBOARD CARD
  Widget dashboardCard(String title, int value, IconData icon, [Color? color]) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 10),
            Text(
              value.toString(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }

  /// TASK CARD
  Widget taskCard(Map<String, dynamic> task) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),

      child: Padding(
        padding: const EdgeInsets.all(14),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            /// TITLE
            Text(
              task["title"] ?? "Untitled Task",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            /// EMPLOYEE NAME
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection("users")
                  .doc(task["assignedTo"])
                  .get(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text("Employee: Loading...");
                }

                final user = snapshot.data!.data() as Map<String, dynamic>?;

                return Text("Employee: ${user?["name"] ?? "Unknown"}");
              },
            ),

            const SizedBox(height: 6),

            /// DEADLINE
            Text(
              "Deadline: ${task["deadline"] ?? "No deadline"}",
              style: TextStyle(
                color: isOverdue(task) ? Colors.red : null,
                fontWeight: isOverdue(task) ? FontWeight.bold : null,
              ),
            ),

            const SizedBox(height: 10),

            /// STATUS + PRIORITY
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(label: Text(task["priority"] ?? "None")),

                Chip(label: Text(task["status"] ?? "Unknown")),

                if (isOverdue(task))
                  const Chip(
                    label: Text("Overdue"),
                    backgroundColor: Colors.red,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            /// ACTION BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditTaskScreen(task: task),
                      ),
                    );
                  },
                ),

                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection("tasks")
                        .doc(task["id"])
                        .delete();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// DETERMINE GRID COLUMNS
  int getCrossAxisCount(double width) {
    if (width > 1200) return 5; // desktop
    if (width > 900) return 4; // large tablet
    if (width > 600) return 3; // tablet

    return 2; // mobile
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),

        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),

          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AssignTaskScreen()),
          );
        },
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("tasks")
              .orderBy("createdAt", descending: true)
              .snapshots(),

          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;

            final tasks = docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data["id"] = doc.id;

              return data;
            }).toList();

            int pending = tasks.where((t) => t["status"] == "pending").length;

            int inProgress = tasks
                .where((t) => t["status"] == "in progress")
                .length;

            int completed = tasks
                .where((t) => t["status"] == "completed")
                .length;

            int overdue = tasks.where((t) => isOverdue(t)).length;

            return LayoutBuilder(
              builder: (context, constraints) {
                int columns = getCrossAxisCount(constraints.maxWidth);

                return Column(
                  children: [
                    /// RESPONSIVE DASHBOARD GRID
                    GridView.count(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.6,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),

                      children: [
                        dashboardCard("Total", tasks.length, Icons.task),

                        dashboardCard("Pending", pending, Icons.pending),

                        dashboardCard(
                          "In Progress",
                          inProgress,
                          Icons.autorenew,
                        ),

                        dashboardCard(
                          "Completed",
                          completed,
                          Icons.check_circle,
                        ),

                        dashboardCard(
                          "Overdue",
                          overdue,
                          Icons.warning,
                          Colors.red,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// TASK LIST
                    Expanded(
                      child: tasks.isEmpty
                          ? const Center(child: Text("No Tasks Available"))
                          : ListView.builder(
                              itemCount: tasks.length,
                              itemBuilder: (context, index) {
                                return taskCard(tasks[index]);
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
