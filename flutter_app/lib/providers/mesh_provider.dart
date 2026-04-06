import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/models.dart';

class MeshProvider with ChangeNotifier {
  static const String _storageKey = 'mesh_state';

  final List<MeshNode> _nodes = [];
  List<MeshNode> get nodes => _nodes;
  final List<String> _messageQueue = [];
  List<String> get messageQueue => _messageQueue;
  final Random _random = Random();
  Timer? _queueTimer;

  int get activeLinks =>
      _nodes.fold<int>(0, (sum, node) => sum + node.connectedNodes.length) ~/ 2;

  MeshProvider() {
    _loadFromStorage();
    _startQueueProcessor();
  }

  void addNode(MeshNode node) {
    final exists = _nodes.any((n) => n.id == node.id);
    if (!exists) {
      _nodes.add(node);
      _persistState();
      notifyListeners();
    }
  }

  void discoverNodes() {
    if (_nodes.isEmpty) {
      _nodes.add(
        MeshNode(
          id: 'node1',
          userId: 'user1',
          lat: 37.7749,
          lng: -122.4194,
          connectedNodes: const [],
        ),
      );
      _persistState();
      notifyListeners();
      return;
    }

    final next = _nodes.length + 1;
    final newId = 'node$next';
    final anchor = _nodes[_random.nextInt(_nodes.length)];
    final connected = _nodes
        .where((_) => _random.nextBool())
        .take(2)
        .map((n) => n.id)
        .toSet();
    connected.add(anchor.id);
    final newNode = MeshNode(
      id: newId,
      userId: 'user$next',
      lat: anchor.lat + (_random.nextDouble() * 0.02) - 0.01,
      lng: anchor.lng + (_random.nextDouble() * 0.02) - 0.01,
      connectedNodes: connected.toList(),
    );

    _nodes.add(newNode);
    for (final id in connected) {
      final idx = _nodes.indexWhere((n) => n.id == id);
      if (idx == -1) continue;
      final current = _nodes[idx];
      if (!current.connectedNodes.contains(newId)) {
        _nodes[idx] = MeshNode(
          id: current.id,
          userId: current.userId,
          lat: current.lat,
          lng: current.lng,
          connectedNodes: [...current.connectedNodes, newId],
        );
      }
    }
    _persistState();
    notifyListeners();
  }

  void sendMessageToMesh(String messageId) {
    _messageQueue.add(messageId);
    _persistState();
    notifyListeners();
  }

  void forwardMessage(String messageId, String toNodeId) {
    _messageQueue.remove(messageId);
    _persistState();
    notifyListeners();
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_storageKey);
    if (encoded == null || encoded.isEmpty) {
      notifyListeners();
      return;
    }

    try {
      final decoded = jsonDecode(encoded) as Map<String, dynamic>;
      final nodes = decoded['nodes'];
      final queue = decoded['queue'];

      _nodes
        ..clear()
        ..addAll(
          (nodes as List<dynamic>? ?? const []).whereType<Map>().map(
              (item) => MeshNode.fromJson(Map<String, dynamic>.from(item))),
        );
      _messageQueue
        ..clear()
        ..addAll(List<String>.from(queue as List<dynamic>? ?? const []));
    } catch (_) {
      _nodes.clear();
      _messageQueue.clear();
    }

    notifyListeners();
  }

  Future<void> _persistState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'nodes': _nodes.map((node) => node.toJson()).toList(),
        'queue': _messageQueue,
      }),
    );
  }

  void _startQueueProcessor() {
    _queueTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_messageQueue.isNotEmpty) {
        _messageQueue.removeAt(0);
        _persistState();
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _queueTimer?.cancel();
    super.dispose();
  }
}
