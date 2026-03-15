import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_task_screen.dart';
import 'login_screen.dart';

class TaskScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final String employeeId;

  const TaskScreen({
    super.key,
    required this.toggleTheme,
    required this.employeeId,
  });

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(toggleTheme: widget.toggleTheme),
      ),
      (route) => false,
    );
  }

  bool isOverdue(Map<String, dynamic> task) {
    if (task["deadline"] == null) return false;

    try {
      DateTime deadline = DateTime.parse(task["deadline"]);
      return deadline.isBefore(DateTime.now()) && task["status"] != "completed";
    } catch (_) {
      return false;
    }
  }

  /// STATUS TILE
  Widget summaryTile(String title, int count, IconData icon, [Color? color]) {
    return SizedBox(
      width: 140,
      child: Card(
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 6),
              Text(
                count.toString(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Tasks"),
        actions: [
          IconButton(
            icon: const Icon(Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("tasks")
              .where("assignedTo", isEqualTo: widget.employeeId)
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

            /// SORT
            tasks.sort(
              (a, b) => (b["createdAt"] as Timestamp).compareTo(
                a["createdAt"] as Timestamp,
              ),
            );

            /// COUNTS
            int pending = tasks.where((t) => t["status"] == "pending").length;

            int inProgress = tasks
                .where((t) => t["status"] == "in progress")
                .length;

            int completed = tasks
                .where((t) => t["status"] == "completed")
                .length;

            int overdue = tasks.where((t) => isOverdue(t)).length;

            return Column(
              children: [
                /// STATUS TILES
                Wrap(
                  spacing: 15,
                  runSpacing: 15,
                  children: [
                    summaryTile("Pending", pending, Icons.pending),

                    summaryTile("In Progress", inProgress, Icons.autorenew),

                    summaryTile("Completed", completed, Icons.check_circle),

                    summaryTile("Overdue", overdue, Icons.warning, Colors.red),
                  ],
                ),

                const SizedBox(height: 20),

                /// TASK LIST
                Expanded(
                  child: tasks.isEmpty
                      ? const Center(child: Text("No Tasks Assigned"))
                      : ListView.builder(
                          itemCount: tasks.length,

                          itemBuilder: (context, index) {
                            final task = tasks[index];

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),

                              child: Padding(
                                padding: const EdgeInsets.all(12),

                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      task["title"] ?? "",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Text("Priority: ${task["priority"]}"),

                                    Text("Status: ${task["status"]}"),

                                    Text(
                                      "Deadline: ${task["deadline"]}",
                                      style: TextStyle(
                                        color: isOverdue(task)
                                            ? Colors.red
                                            : null,
                                        fontWeight: isOverdue(task)
                                            ? FontWeight.bold
                                            : null,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton(
                                          child: const Text("Update"),
                                          onPressed: () async {
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    EditTaskScreen(task: task),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
