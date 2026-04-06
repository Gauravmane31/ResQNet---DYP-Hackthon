import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/sos_provider.dart';
import '../models/models.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final MapController _mapController = MapController();
  String _severityFilter = 'All';
  SOSMessage? _selected;

  @override
  Widget build(BuildContext context) {
    final sosProvider = Provider.of<SOSProvider>(context);
    final messages = sosProvider.sosMessages.where((m) {
      return _severityFilter == 'All' || m.severity == _severityFilter;
    }).toList();

    if (_selected != null && !messages.any((m) => m.id == _selected!.id)) {
      _selected = null;
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: const LatLng(37.7749, -122.4194),
            initialZoom: 13.0,
            onTap: (_, __) => setState(() => _selected = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.app',
            ),
            MarkerLayer(
              markers: messages.map((sos) {
                return Marker(
                  point: LatLng(sos.lat, sos.lng),
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = sos),
                    child: Icon(
                      _selected?.id == sos.id ? Icons.place : Icons.location_on,
                      color: _severityColor(sos.severity),
                      size: _selected?.id == sos.id ? 42 : 36,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xE6111D30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Incidents: ${messages.length}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          right: 90,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...['All', 'Low', 'Medium', 'Critical'].map(
                  (severity) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(severity),
                      selected: _severityFilter == severity,
                      onSelected: (_) =>
                          setState(() => _severityFilter = severity),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed:
                      messages.isEmpty ? null : () => _zoomToFit(messages),
                  icon: const Icon(Icons.fit_screen, size: 16),
                  label: const Text('Fit'),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xD9111D30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Legend', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                _Legend(color: Color(0xFF2A9D8F), label: 'Low'),
                _Legend(color: Color(0xFFF4A261), label: 'Medium'),
                _Legend(color: Color(0xFFE63946), label: 'Critical'),
              ],
            ),
          ),
        ),
        if (_selected != null)
          Positioned(
            right: 12,
            bottom: 12,
            child: SizedBox(
              width: 260,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_selected!.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Text('Severity: ${_selected!.severity}'),
                      Text('People affected: ${_selected!.peopleAffected}'),
                      Text('Status: ${_selected!.status}'),
                      Text(
                          'Priority: ${_selected!.priorityScore.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _zoomToFit(List<SOSMessage> messages) {
    final latitudes = messages.map((m) => m.lat).toList();
    final longitudes = messages.map((m) => m.lng).toList();
    latitudes.sort();
    longitudes.sort();
    final center = LatLng(
      (latitudes.first + latitudes.last) / 2,
      (longitudes.first + longitudes.last) / 2,
    );
    _mapController.move(center, 12.4);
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
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, color: color, size: 10),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
