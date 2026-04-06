class User {
  final String id;
  final String name;
  final String phone;
  final String location;
  final bool isRescueTeam;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.location,
    this.isRescueTeam = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'location': location,
        'isRescueTeam': isRescueTeam,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'].toString(),
        name: json['name'].toString(),
        phone: json['phone'].toString(),
        location: json['location'].toString(),
        isRescueTeam: json['isRescueTeam'] == true,
      );

  User copyWith({
    String? id,
    String? name,
    String? phone,
    String? location,
    bool? isRescueTeam,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      isRescueTeam: isRescueTeam ?? this.isRescueTeam,
    );
  }
}

class SOSMessage {
  final String id;
  final String userId;
  final String message;
  final String severity;
  final int peopleAffected;
  final double priorityScore;
  final String status; // pending, in-progress, resolved
  final DateTime timestamp;
  final double lat;
  final double lng;

  SOSMessage({
    required this.id,
    required this.userId,
    required this.message,
    required this.severity,
    required this.peopleAffected,
    required this.priorityScore,
    required this.status,
    required this.timestamp,
    required this.lat,
    required this.lng,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'message': message,
        'severity': severity,
        'peopleAffected': peopleAffected,
        'priorityScore': priorityScore,
        'status': status,
        'timestamp': timestamp.toIso8601String(),
        'lat': lat,
        'lng': lng,
      };

  factory SOSMessage.fromJson(Map<String, dynamic> json) => SOSMessage(
        id: json['id'].toString(),
        userId: json['userId'].toString(),
        message: json['message'].toString(),
        severity: json['severity'].toString(),
        peopleAffected: (json['peopleAffected'] as num).toInt(),
        priorityScore: (json['priorityScore'] as num).toDouble(),
        status: json['status'].toString(),
        timestamp: DateTime.parse(json['timestamp'].toString()),
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
      );

  SOSMessage copyWith({
    String? id,
    String? userId,
    String? message,
    String? severity,
    int? peopleAffected,
    double? priorityScore,
    String? status,
    DateTime? timestamp,
    double? lat,
    double? lng,
  }) {
    return SOSMessage(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      message: message ?? this.message,
      severity: severity ?? this.severity,
      peopleAffected: peopleAffected ?? this.peopleAffected,
      priorityScore: priorityScore ?? this.priorityScore,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

class MeshNode {
  final String id;
  final String userId;
  final double lat;
  final double lng;
  final List<String> connectedNodes;

  MeshNode({
    required this.id,
    required this.userId,
    required this.lat,
    required this.lng,
    required this.connectedNodes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'lat': lat,
        'lng': lng,
        'connectedNodes': connectedNodes,
      };

  factory MeshNode.fromJson(Map<String, dynamic> json) => MeshNode(
        id: json['id'].toString(),
        userId: json['userId'].toString(),
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        connectedNodes: List<String>.from(json['connectedNodes']),
      );
}
