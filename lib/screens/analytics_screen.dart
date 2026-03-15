import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  /// PIE CHART
  Widget statusChart(int pending, int progress, int completed) {
    return SizedBox(
      height: 320,
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 60,
          sections: [
            PieChartSectionData(
              color: Colors.orange,
              value: pending.toDouble(),
              title: "Pending\n$pending",
              radius: 90,
            ),
            PieChartSectionData(
              color: Colors.blue,
              value: progress.toDouble(),
              title: "Progress\n$progress",
              radius: 90,
            ),
            PieChartSectionData(
              color: Colors.green,
              value: completed.toDouble(),
              title: "Done\n$completed",
              radius: 90,
            ),
          ],
        ),
      ),
    );
  }

  /// BAR CHART
  Widget priorityChart(int low, int medium, int high) {
    return SizedBox(
      height: 320,
      child: BarChart(
        BarChartData(
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0:
                      return const Text("Low");
                    case 1:
                      return const Text("Medium");
                    case 2:
                      return const Text("High");
                  }
                  return const Text("");
                },
              ),
            ),
          ),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: low.toDouble(),
                  color: Colors.green,
                  width: 30,
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: medium.toDouble(),
                  color: Colors.orange,
                  width: 30,
                ),
              ],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [
                BarChartRodData(
                  toY: high.toDouble(),
                  color: Colors.red,
                  width: 30,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// CARD CONTAINER
  Widget chartCard(String title, Widget chart) {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            chart,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Analytics")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("tasks").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!.docs;

          int pending = 0;
          int inProgress = 0;
          int completed = 0;

          int high = 0;
          int medium = 0;
          int low = 0;

          for (var task in tasks) {
            final data = task.data() as Map<String, dynamic>;

            final status = data["status"] ?? "";
            final priority = data["priority"] ?? "";

            if (status == "pending") pending++;
            if (status == "in progress") inProgress++;
            if (status == "completed") completed++;

            if (priority == "High") high++;
            if (priority == "Medium") medium++;
            if (priority == "Low") low++;
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              /// MOBILE
              if (constraints.maxWidth < 700) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      chartCard(
                        "Task Status Distribution",
                        statusChart(pending, inProgress, completed),
                      ),
                      const SizedBox(height: 30),
                      chartCard(
                        "Task Priority Distribution",
                        priorityChart(low, medium, high),
                      ),
                    ],
                  ),
                );
              }

              /// TABLET + DESKTOP
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: chartCard(
                        "Task Status Distribution",
                        statusChart(pending, inProgress, completed),
                      ),
                    ),

                    const SizedBox(width: 20),

                    Expanded(
                      child: chartCard(
                        "Task Priority Distribution",
                        priorityChart(low, medium, high),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
