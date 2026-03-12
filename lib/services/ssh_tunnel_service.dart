import 'dart:async';
import 'dart:io';
import 'package:dartssh2/dartssh2.dart';
import '../models/vpn_config_model.dart';

enum TunnelStatus { disconnected, connecting, connected, error }

class SshTunnelService {
  SSHClient? _client;
  SSHSocket? _tunnel;
  TunnelStatus _status = TunnelStatus.disconnected;
  String? _errorMessage;
  final _statusController = StreamController<TunnelStatus>.broadcast();

  Stream<TunnelStatus> get statusStream => _statusController.stream;
  TunnelStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<bool> connect(VpnConfig config, String credential) async {
    try {
      _updateStatus(TunnelStatus.connecting);

      final socket = await SSHSocket.connect(config.host, config.port);

      _client = SSHClient(
        socket,
        username: config.username,
        onPasswordRequest: config.authType == AuthType.password
            ? () => credential
            : null,
        identities: config.authType == AuthType.privateKey
            ? [SSHKeyPair.fromPem(credential)]
            : null,
      );

      await _client!.authenticated;

      _tunnel = await _client!.forwardLocal('127.0.0.1', config.sshTunnelPort);

      _updateStatus(TunnelStatus.connected);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _updateStatus(TunnelStatus.error);
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      _tunnel?.close();
      _client?.close();
      _tunnel = null;
      _client = null;
      _updateStatus(TunnelStatus.disconnected);
    } catch (e) {
      _errorMessage = e.toString();
      _updateStatus(TunnelStatus.error);
    }
  }

  void _updateStatus(TunnelStatus status) {
    _status = status;
    _statusController.add(status);
  }

  void dispose() {
    disconnect();
    _statusController.close();
  }
}
