import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mesh_provider.dart';
import '../providers/sos_provider.dart';
import '../models/models.dart';

class MeshVisualization extends StatefulWidget {
  const MeshVisualization({super.key});

  @override
  State<MeshVisualization> createState() => _MeshVisualizationState();
}

class _MeshVisualizationState extends State<MeshVisualization>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meshProvider = Provider.of<MeshProvider>(context);
    final sosProvider = Provider.of<SOSProvider>(context);
    final nodes = meshProvider.nodes;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111D30),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Nodes: ${nodes.length} • Links: ${meshProvider.activeLinks} • Queue: ${meshProvider.messageQueue.length}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => meshProvider.discoverNodes(),
                icon: const Icon(Icons.radar),
                label: const Text('Discover'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: sosProvider.sosMessages.isEmpty
                    ? null
                    : () {
                        final latest = sosProvider.sosMessages.last.id;
                        meshProvider.sendMessageToMesh(latest);
                      },
                icon: const Icon(Icons.send_to_mobile),
                label: const Text('Queue Latest SOS'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0F1726),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF2D415C)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomPaint(
                  painter: MeshPainter(nodes, _controller.value),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
        if (nodes.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
                'No mesh nodes yet. Tap Discover to simulate a network.',
                style: TextStyle(color: Colors.white70)),
          ),
      ],
    );
  }
}

class MeshPainter extends CustomPainter {
  final List<MeshNode> nodes;
  final double animationValue;

  MeshPainter(this.nodes, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (nodes.isEmpty) {
      final painter = TextPainter(
        text: const TextSpan(
          text: 'Waiting for mesh discovery...',
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      painter.paint(
          canvas,
          Offset((size.width - painter.width) / 2,
              (size.height - painter.height) / 2));
      return;
    }

    final minLat = nodes.map((n) => n.lat).reduce((a, b) => a < b ? a : b);
    final maxLat = nodes.map((n) => n.lat).reduce((a, b) => a > b ? a : b);
    final minLng = nodes.map((n) => n.lng).reduce((a, b) => a < b ? a : b);
    final maxLng = nodes.map((n) => n.lng).reduce((a, b) => a > b ? a : b);
    final latRange = (maxLat - minLat).abs() < 0.0001 ? 1 : (maxLat - minLat);
    final lngRange = (maxLng - minLng).abs() < 0.0001 ? 1 : (maxLng - minLng);

    Offset positionFor(MeshNode node) {
      final usableWidth = size.width - 80;
      final usableHeight = size.height - 80;
      final x = 40 + ((node.lng - minLng) / lngRange) * usableWidth;
      final y = 40 + ((maxLat - node.lat) / latRange) * usableHeight;
      return Offset(x, y);
    }

    // Draw connections
    for (final node in nodes) {
      for (final connectedId in node.connectedNodes) {
        final connectedMatches = nodes.where((n) => n.id == connectedId);
        if (connectedMatches.isEmpty) continue;
        final connectedNode = connectedMatches.first;
        canvas.drawLine(
          positionFor(node),
          positionFor(connectedNode),
          paint,
        );
      }
    }

    // Draw nodes
    final nodePaint = Paint()..color = Colors.orange;
    for (final node in nodes) {
      final position = positionFor(node);
      canvas.drawCircle(
        position,
        10 + animationValue * 5,
        nodePaint,
      );

      final labelPainter = TextPainter(
        text: TextSpan(
          text: node.id,
          style: const TextStyle(color: Colors.white, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(canvas, position + const Offset(-10, 16));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
