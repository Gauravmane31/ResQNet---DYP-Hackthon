import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sos_provider.dart';
import '../providers/auth_provider.dart';
import '../models/models.dart';

class DashboardList extends StatefulWidget {
  const DashboardList({super.key});

  @override
  State<DashboardList> createState() => _DashboardListState();
}

class _DashboardListState extends State<DashboardList> {
  String _query = '';
  String _severityFilter = 'All';
  String _statusFilter = 'All';
  bool _sortByPriority = true;

  @override
  Widget build(BuildContext context) {
    final sosProvider = Provider.of<SOSProvider>(context);
    final items = _buildVisibleList(sosProvider.sosMessages);

    return Column(
      children: [
        _buildToolbar(),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Text(
                    'No SOS requests match the current filters.',
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final sos = items[index];
                    return _buildIncidentCard(context, sos);
                  },
                ),
        ),
      ],
    );
  }

  List<SOSMessage> _buildVisibleList(List<SOSMessage> allItems) {
    final filtered = allItems.where((sos) {
      final matchesQuery = _query.isEmpty ||
          sos.message.toLowerCase().contains(_query.toLowerCase());
      final matchesSeverity =
          _severityFilter == 'All' || sos.severity == _severityFilter;
      final matchesStatus =
          _statusFilter == 'All' || sos.status == _statusFilter;
      return matchesQuery && matchesSeverity && matchesStatus;
    }).toList();

    if (_sortByPriority) {
      filtered.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    } else {
      filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }
    return filtered;
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by message',
              hintStyle: const TextStyle(color: Colors.white60),
              filled: true,
              fillColor: const Color(0xFF1A2030),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...['All', 'Low', 'Medium', 'Critical'].map((severity) {
                return ChoiceChip(
                  label: Text(severity),
                  selected: _severityFilter == severity,
                  onSelected: (_) => setState(() => _severityFilter = severity),
                );
              }),
              ...['All', 'pending', 'in-progress', 'resolved'].map((status) {
                return FilterChip(
                  label: Text(status),
                  selected: _statusFilter == status,
                  onSelected: (_) => setState(() => _statusFilter = status),
                );
              }),
              ActionChip(
                avatar: Icon(
                    _sortByPriority ? Icons.priority_high : Icons.schedule),
                label:
                    Text(_sortByPriority ? 'Sort: Priority' : 'Sort: Latest'),
                onPressed: () =>
                    setState(() => _sortByPriority = !_sortByPriority),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncidentCard(BuildContext context, SOSMessage sos) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _showSOSDetails(context, sos),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF192333), Color(0xFF121A28)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: const Color(0xFF334966)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    sos.message,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _statusWidget(sos.status),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _pill('Severity ${sos.severity}',
                    _severityColor(sos.severity).withValues(alpha: 0.9)),
                _pill('People ${sos.peopleAffected}', const Color(0xFF4CC9F0)),
                _pill('Priority ${sos.priorityScore.toStringAsFixed(2)}',
                    const Color(0xFFF4A261)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'Critical':
        return const Color(0xFFE63946);
      case 'Medium':
        return const Color(0xFFF4A261);
      default:
        return const Color(0xFF2A9D8F);
    }
  }

  Widget _statusWidget(String status) {
    Color color;
    switch (status) {
      case 'pending':
        color = const Color(0xFFE63946);
        break;
      case 'in-progress':
        color = const Color(0xFFF4A261);
        break;
      case 'resolved':
        color = const Color(0xFF2A9D8F);
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.all(Radius.circular(4))),
      child: Text(status,
          style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  void _showSOSDetails(BuildContext context, SOSMessage sos) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('SOS Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Message: ${sos.message}'),
            Text('Severity: ${sos.severity}'),
            Text('People Affected: ${sos.peopleAffected}'),
            Text('Priority: ${sos.priorityScore}'),
            Text('Status: ${sos.status}'),
            if (authProvider.currentUser?.isRescueTeam ?? false) ...[
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  final sosProvider =
                      Provider.of<SOSProvider>(context, listen: false);
                  sosProvider.updateSOSStatus(sos.id, 'in-progress');
                  Navigator.pop(context);
                },
                child: const Text('Mark In-Progress'),
              ),
              ElevatedButton(
                onPressed: () {
                  final sosProvider =
                      Provider.of<SOSProvider>(context, listen: false);
                  sosProvider.updateSOSStatus(sos.id, 'resolved');
                  Navigator.pop(context);
                },
                child: const Text('Mark Resolved'),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }
}
