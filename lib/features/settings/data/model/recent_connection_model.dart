import 'dart:convert';

import '../../../../core/services/shared_preferences_service.dart';

class RecentConnection {
  final String ip;
  final int port;
  final String name;
  final DateTime lastUsed;

  RecentConnection({
    required this.ip,
    required this.port,
    required this.name,
    required this.lastUsed,
  });

  Map<String, dynamic> toJson() => {
    'ip': ip,
    'port': port,
    'name': name,
    'lastUsed': lastUsed.toIso8601String(),
  };

  factory RecentConnection.fromJson(Map<String, dynamic> json) {
    return RecentConnection(
      ip: json['ip'],
      port: json['port'],
      name: json['name'],
      lastUsed: DateTime.parse(json['lastUsed']),
    );
  }
}

class ConnectionStorage {
  static const String key = 'recent_connections';

  Future<List<RecentConnection>> getConnections() async {
    final rawList = SharedPreferencesService.getString(key);
    if (rawList == null) return [];

    final List<dynamic> decoded = jsonDecode(rawList);
    return decoded.map((item) => RecentConnection.fromJson(item)).toList();
  }

  Future<void> saveConnection(RecentConnection connection) async {
    final connections = await getConnections();

    final filtered = connections
        .where((c) => !(c.ip == connection.ip && c.port == connection.port))
        .toList();

    filtered.insert(0, connection);

    final limited = filtered.take(10).toList();

    await SharedPreferencesService.setString(
      key,
      jsonEncode(limited.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> clearConnections() async {
    await SharedPreferencesService.remove(key);
  }
}
