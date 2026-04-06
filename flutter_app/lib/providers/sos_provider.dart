import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:math';
import '../models/models.dart';

class SOSProvider with ChangeNotifier {
  static const String _storageKey = 'sos_messages';

  final List<SOSMessage> _sosMessages = [];
  List<SOSMessage> get sosMessages => _sosMessages;
  final Random _random = Random();
  Timer? _simulationTimer;
  bool _isSimulationRunning = false;
  bool _isBackendAvailable = false;
  DateTime? _lastBackendCheck;

  bool get isSimulationRunning => _isSimulationRunning;
  bool get isBackendAvailable => _isBackendAvailable;
  DateTime? get lastBackendCheck => _lastBackendCheck;

  Uri get _priorityEndpoint {
    const host = kIsWeb ? 'localhost' : '127.0.0.1';
    return Uri.parse('http://$host:5000/prioritize');
  }

  Uri get _healthEndpoint {
    const host = kIsWeb ? 'localhost' : '127.0.0.1';
    return Uri.parse('http://$host:5000/health');
  }

  SOSProvider() {
    _loadFromStorage();
    refreshBackendStatus();
  }

  int get totalCount => _sosMessages.length;
  int get criticalCount =>
      _sosMessages.where((s) => s.severity == 'Critical').length;
  int get pendingCount =>
      _sosMessages.where((s) => s.status == 'pending').length;
  int get inProgressCount =>
      _sosMessages.where((s) => s.status == 'in-progress').length;
  int get resolvedCount =>
      _sosMessages.where((s) => s.status == 'resolved').length;
  double get avgPriority {
    if (_sosMessages.isEmpty) return 0;
    final total =
        _sosMessages.fold<double>(0, (sum, s) => sum + s.priorityScore);
    return total / _sosMessages.length;
  }

  Map<String, int> get severityBreakdown {
    return {
      'Low': _sosMessages.where((s) => s.severity == 'Low').length,
      'Medium': _sosMessages.where((s) => s.severity == 'Medium').length,
      'Critical': _sosMessages.where((s) => s.severity == 'Critical').length,
    };
  }

  List<SOSMessage> get recentHighPriority {
    final sorted = List<SOSMessage>.from(_sosMessages)
      ..sort((a, b) {
        final p = b.priorityScore.compareTo(a.priorityScore);
        if (p != 0) return p;
        return b.timestamp.compareTo(a.timestamp);
      });
    return sorted.take(3).toList();
  }

  Future<void> refreshBackendStatus() async {
    bool nextStatus = false;
    try {
      final response =
          await http.get(_healthEndpoint).timeout(const Duration(seconds: 3));
      nextStatus = response.statusCode == 200;
    } catch (_) {
      nextStatus = false;
    }

    _isBackendAvailable = nextStatus;
    _lastBackendCheck = DateTime.now();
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
      final decoded = jsonDecode(encoded);
      if (decoded is List) {
        _sosMessages
          ..clear()
          ..addAll(
            decoded.whereType<Map>().map(
                (item) => SOSMessage.fromJson(Map<String, dynamic>.from(item))),
          );
      }
    } catch (_) {
      _sosMessages.clear();
    }
    notifyListeners();
  }

  Future<void> _persistMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_sosMessages.map((message) => message.toJson()).toList()),
    );
  }

  Future<void> sendSOS(String message, String severity, int peopleAffected,
      double lat, double lng) async {
    double priorityScore;

    try {
      final response = await http
          .post(
            _priorityEndpoint,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': message,
              'severity': severity,
              'people_affected': peopleAffected,
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        priorityScore = (data['priority_score'] as num).toDouble();
      } else {
        priorityScore = _estimatePriority(severity, peopleAffected, message);
      }
    } catch (_) {
      priorityScore = _estimatePriority(severity, peopleAffected, message);
    }

    final sos = SOSMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'current_user_id',
      message: message,
      severity: severity,
      peopleAffected: peopleAffected,
      priorityScore: priorityScore,
      status: 'pending',
      timestamp: DateTime.now(),
      lat: lat,
      lng: lng,
    );
    _sosMessages.add(sos);
    await _persistMessages();
    notifyListeners();
  }

  double _estimatePriority(
      String severity, int peopleAffected, String message) {
    final severityWeight = switch (severity) {
      'Critical' => 3.0,
      'Medium' => 2.0,
      _ => 1.0,
    };
    final keywordCount = ['help', 'emergency', 'injured', 'fire', 'accident']
        .where((word) => message.toLowerCase().contains(word))
        .length;
    return severityWeight + (peopleAffected * 0.25) + (keywordCount * 0.5);
  }

  void updateSOSStatus(String id, String status) {
    final index = _sosMessages.indexWhere((s) => s.id == id);
    if (index != -1) {
      _sosMessages[index] = _sosMessages[index].copyWith(status: status);
      _persistMessages();
      notifyListeners();
    }
  }

  List<SOSMessage> getSortedSOS() {
    final sorted = List<SOSMessage>.from(_sosMessages);
    sorted.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return sorted;
  }

  void addMockIncident() {
    final timestamp = DateTime.now();
    final index = _sosMessages.length + 1;
    final severities = ['Low', 'Medium', 'Critical'];
    final severity = severities[index % severities.length];
    final severityBoost = switch (severity) {
      'Critical' => 2.4,
      'Medium' => 1.5,
      _ => 0.8,
    };

    _sosMessages.add(
      SOSMessage(
        id: timestamp.microsecondsSinceEpoch.toString(),
        userId: 'simulated_user_$index',
        message: 'Simulated incident #$index near sector ${index % 9 + 1}',
        severity: severity,
        peopleAffected: (index % 6) + 1,
        priorityScore: severityBoost + ((index % 4) * 0.35),
        status: 'pending',
        timestamp: timestamp,
        lat: 37.7749 + (_random.nextDouble() * 0.04) - 0.02,
        lng: -122.4194 + (_random.nextDouble() * 0.04) - 0.02,
      ),
    );
    _persistMessages();
    notifyListeners();
  }

  void startLiveSimulation({Duration every = const Duration(seconds: 8)}) {
    if (_isSimulationRunning) return;
    _isSimulationRunning = true;
    _simulationTimer = Timer.periodic(every, (_) {
      addMockIncident();
      _autoResolveOldIncidents();
    });
    notifyListeners();
  }

  void stopLiveSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
    if (_isSimulationRunning) {
      _isSimulationRunning = false;
      notifyListeners();
    }
  }

  void toggleLiveSimulation() {
    if (_isSimulationRunning) {
      stopLiveSimulation();
    } else {
      startLiveSimulation();
    }
  }

  void _autoResolveOldIncidents() {
    final now = DateTime.now();
    for (var i = 0; i < _sosMessages.length; i++) {
      final msg = _sosMessages[i];
      if (msg.status != 'resolved' &&
          now.difference(msg.timestamp).inMinutes >= 2) {
        final nextStatus = msg.status == 'pending' ? 'in-progress' : 'resolved';
        _sosMessages[i] = msg.copyWith(status: nextStatus);
      }
    }
    _persistMessages();
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
