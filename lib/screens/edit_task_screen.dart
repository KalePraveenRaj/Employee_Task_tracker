// import 'package:flutter/material.dart';
// import '../services/api_service.dart';

// class EditTaskScreen extends StatefulWidget {
//   final String token;
//   final Map task;

//   const EditTaskScreen({super.key, required this.token, required this.task});

//   @override
//   State<EditTaskScreen> createState() => _EditTaskScreenState();
// }

// class _EditTaskScreenState extends State<EditTaskScreen> {
//   String selectedStatus = "pending";

//   final List<String> statusOptions = ["pending", "in progress", "completed"];

//   @override
//   void initState() {
//     super.initState();
//     selectedStatus = widget.task["status"] ?? "pending";
//   }

//   void updateTask() async {
//     await ApiService.updateTask(
//       widget.token,
//       widget.task["id"].toString(),
//       selectedStatus,
//     );

//     Navigator.pop(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Update Task Status")),
//       body: Center(
//         child: Card(
//           elevation: 12,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Container(
//             width: 320,
//             padding: const EdgeInsets.all(25),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Icon(Icons.edit_note, size: 50),
//                 const SizedBox(height: 15),

//                 const Text(
//                   "Task Status",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),

//                 const SizedBox(height: 20),

//                 DropdownButtonFormField<String>(
//                   value: selectedStatus,
//                   decoration: const InputDecoration(
//                     border: OutlineInputBorder(),
//                   ),
//                   items: statusOptions.map((status) {
//                     return DropdownMenuItem(
//                       value: status,
//                       child: Text(status.toUpperCase()),
//                     );
//                   }).toList(),
//                   onChanged: (value) {
//                     setState(() {
//                       selectedStatus = value!;
//                     });
//                   },
//                 ),

//                 const SizedBox(height: 30),

//                 SizedBox(
//                   width: double.infinity,
//                   height: 45,
//                   child: ElevatedButton(
//                     onPressed: updateTask,
//                     child: const Text("Update Task"),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditTaskScreen extends StatefulWidget {
  final Map<String, dynamic> task;

  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  String selectedStatus = "pending";

  final List<String> statusOptions = ["pending", "in progress", "completed"];

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.task["status"] ?? "pending";
  }

  /// UPDATE TASK STATUS IN FIRESTORE
  Future<void> updateTask() async {
    try {
      await FirebaseFirestore.instance
          .collection("tasks")
          .doc(widget.task["id"])
          .update({"status": selectedStatus});

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating task: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Update Task Status")),
      body: Center(
        child: Card(
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.edit_note, size: 50),

                const SizedBox(height: 15),

                const Text(
                  "Task Status",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                /// STATUS DROPDOWN
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: statusOptions.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),

                const SizedBox(height: 30),

                /// UPDATE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: updateTask,
                    child: const Text("Update Task"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
