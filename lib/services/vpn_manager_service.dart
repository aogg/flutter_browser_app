import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/vpn_config_model.dart';
import 'ssh_tunnel_service.dart';
import 'proxy_server_service.dart';

class VpnManagerService {
  static const _configsKey = 'vpn_configs';
  final _storage = const FlutterSecureStorage();
  final _sshService = SshTunnelService();
  final _proxyService = ProxyServerService();

  List<VpnConfig> _configs = [];
  VpnConfig? _activeConfig;

  List<VpnConfig> get configs => _configs;
  VpnConfig? get activeConfig => _activeConfig;
  Stream<TunnelStatus> get statusStream => _sshService.statusStream;
  TunnelStatus get status => _sshService.status;

  Future<void> loadConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_configsKey);
    if (json != null) {
      final list = jsonDecode(json) as List;
      _configs = list.map((e) => VpnConfig.fromJson(e)).toList();
    }
  }

  Future<void> saveConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_configs.map((e) => e.toJson()).toList());
    await prefs.setString(_configsKey, json);
  }

  Future<void> addConfig(VpnConfig config, String credential) async {
    _configs.add(config);
    await saveConfigs();
    await _storage.write(key: 'vpn_cred_${config.id}', value: credential);
  }

  Future<void> updateConfig(VpnConfig config, String? credential) async {
    final index = _configs.indexWhere((c) => c.id == config.id);
    if (index != -1) {
      _configs[index] = config;
      await saveConfigs();
      if (credential != null) {
        await _storage.write(key: 'vpn_cred_${config.id}', value: credential);
      }
    }
  }

  Future<void> deleteConfig(String id) async {
    _configs.removeWhere((c) => c.id == id);
    await saveConfigs();
    await _storage.delete(key: 'vpn_cred_$id');
  }

  Future<bool> connect(VpnConfig config) async {
    final credential = await _storage.read(key: 'vpn_cred_${config.id}');
    if (credential == null) return false;

    final sshConnected = await _sshService.connect(config, credential);
    if (!sshConnected) return false;

    final proxyStarted = await _proxyService.start(
      config.localProxyPort,
      config.sshTunnelPort,
    );

    if (proxyStarted) {
      _activeConfig = config;
      config.isEnabled = true;
      await saveConfigs();
      return true;
    }

    await _sshService.disconnect();
    return false;
  }

  Future<void> disconnect() async {
    await _proxyService.stop();
    await _sshService.disconnect();
    if (_activeConfig != null) {
      _activeConfig!.isEnabled = false;
      await saveConfigs();
      _activeConfig = null;
    }
  }

  void dispose() {
    disconnect();
    _sshService.dispose();
  }
}
