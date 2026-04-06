import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/sos_provider.dart';

class ChartsWidget extends StatelessWidget {
  const ChartsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final sosProvider = Provider.of<SOSProvider>(context);
    final messages = sosProvider.sosMessages;

    if (messages.isEmpty) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.query_stats,
                      size: 36, color: Color(0xFF4CC9F0)),
                  const SizedBox(height: 8),
                  const Text('No incidents yet',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text(
                      'Add or simulate incidents to generate live analytics.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: sosProvider.addMockIncident,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generate Sample Incident'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Count by severity
    final severityCount = <String, int>{};
    for (final msg in messages) {
      severityCount[msg.severity] = (severityCount[msg.severity] ?? 0) + 1;
    }

    final statusCount = <String, int>{};
    for (final msg in messages) {
      statusCount[msg.status] = (statusCount[msg.status] ?? 0) + 1;
    }

    final recent = messages.length <= 12
        ? messages
        : messages.sublist(messages.length - 12);
    final trendSpots = recent
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.priorityScore))
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final cards = [
          _chartCard(
            title: 'SOS Requests by Severity',
            height: 220,
            child: PieChart(
              PieChartData(
                sections: severityCount.entries.map((e) {
                  return PieChartSectionData(
                    value: e.value.toDouble(),
                    title: '${e.key}: ${e.value}',
                    color: _getColor(e.key),
                    radius: 70,
                  );
                }).toList(),
              ),
            ),
          ),
          _chartCard(
            title: 'Priority Scores Over Time',
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true),
                minY: 0,
                lineBarsData: [
                  LineChartBarData(
                    spots: trendSpots,
                    isCurved: true,
                    color: const Color(0xFFD94F38),
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFFD94F38).withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _chartCard(
            title: 'Status Distribution',
            height: 220,
            child: BarChart(
              BarChartData(
                barGroups:
                    statusCount.entries.toList().asMap().entries.map((entry) {
                  final i = entry.key;
                  final value = entry.value;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: value.value.toDouble(),
                        color: const Color(0xFF4CC9F0),
                        width: 28,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  );
                }).toList(),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final statuses = statusCount.keys.toList();
                        if (value.toInt() < 0 ||
                            value.toInt() >= statuses.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(statuses[value.toInt()],
                            style: const TextStyle(fontSize: 10));
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ];

        if (isWide) {
          return GridView.count(
            padding: const EdgeInsets.all(12),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: cards,
          );
        }

        return ListView(
          padding: const EdgeInsets.all(12),
          children: cards,
        );
      },
    );
  }

  Widget _chartCard(
      {required String title, required Widget child, required double height}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111D30),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SizedBox(height: height, child: child),
        ],
      ),
    );
  }

  Color _getColor(String severity) {
    switch (severity) {
      case 'Low':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Critical':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
