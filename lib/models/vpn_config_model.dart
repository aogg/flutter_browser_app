import 'dart:convert';

enum AuthType { password, privateKey }

class VpnConfig {
  final String id;
  final String name;
  final String host;
  final int port;
  final String username;
  final AuthType authType;
  final int localProxyPort;
  final int sshTunnelPort;
  bool isEnabled;

  VpnConfig({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.username,
    required this.authType,
    this.localProxyPort = 8888,
    this.sshTunnelPort = 1080,
    this.isEnabled = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'username': username,
        'authType': authType.name,
        'localProxyPort': localProxyPort,
        'sshTunnelPort': sshTunnelPort,
        'isEnabled': isEnabled,
      };

  factory VpnConfig.fromJson(Map<String, dynamic> json) => VpnConfig(
        id: json['id'],
        name: json['name'],
        host: json['host'],
        port: json['port'],
        username: json['username'],
        authType: AuthType.values.firstWhere((e) => e.name == json['authType']),
        localProxyPort: json['localProxyPort'] ?? 8888,
        sshTunnelPort: json['sshTunnelPort'] ?? 1080,
        isEnabled: json['isEnabled'] ?? false,
      );

  VpnConfig copyWith({
    String? name,
    String? host,
    int? port,
    String? username,
    AuthType? authType,
    int? localProxyPort,
    int? sshTunnelPort,
    bool? isEnabled,
  }) =>
      VpnConfig(
        id: id,
        name: name ?? this.name,
        host: host ?? this.host,
        port: port ?? this.port,
        username: username ?? this.username,
        authType: authType ?? this.authType,
        localProxyPort: localProxyPort ?? this.localProxyPort,
        sshTunnelPort: sshTunnelPort ?? this.sshTunnelPort,
        isEnabled: isEnabled ?? this.isEnabled,
      );
}
