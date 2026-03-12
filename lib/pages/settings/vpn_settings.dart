import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/vpn_config_model.dart';
import '../../services/vpn_manager_service.dart';
import '../../services/ssh_tunnel_service.dart';
import 'vpn_config_dialog.dart';

class VpnSettingsPage extends StatefulWidget {
  const VpnSettingsPage({super.key});

  @override
  State<VpnSettingsPage> createState() => _VpnSettingsPageState();
}

class _VpnSettingsPageState extends State<VpnSettingsPage> {
  final _vpnManager = VpnManagerService();
  TunnelStatus _status = TunnelStatus.disconnected;

  @override
  void initState() {
    super.initState();
    _loadConfigs();
    _vpnManager.statusStream.listen((status) {
      setState(() => _status = status);
    });
  }

  Future<void> _loadConfigs() async {
    await _vpnManager.loadConfigs();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VPN 设置')),
      body: ListView.builder(
        itemCount: _vpnManager.configs.length,
        itemBuilder: (context, index) {
          final config = _vpnManager.configs[index];
          return ListTile(
            title: Text(config.name),
            subtitle: Text('${config.username}@${config.host}:${config.port}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (config.isEnabled) _buildStatusIcon(),
                Switch(
                  value: config.isEnabled,
                  onChanged: (value) => _toggleVpn(config, value),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _editConfig(config),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteConfig(config),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addConfig,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatusIcon() {
    switch (_status) {
      case TunnelStatus.connected:
        return const Icon(Icons.check_circle, color: Colors.green);
      case TunnelStatus.connecting:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case TunnelStatus.error:
        return const Icon(Icons.error, color: Colors.red);
      default:
        return const Icon(Icons.circle, color: Colors.grey);
    }
  }

  Future<void> _toggleVpn(VpnConfig config, bool enable) async {
    if (enable) {
      final success = await _vpnManager.connect(config);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('连接失败')),
        );
      }
    } else {
      await _vpnManager.disconnect();
    }
    setState(() {});
  }

  Future<void> _addConfig() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const VpnConfigDialog(),
    );
    if (result != null) {
      await _vpnManager.addConfig(result['config'], result['credential']);
      setState(() {});
    }
  }

  Future<void> _editConfig(VpnConfig config) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => VpnConfigDialog(config: config),
    );
    if (result != null) {
      await _vpnManager.updateConfig(result['config'], result['credential']);
      setState(() {});
    }
  }

  Future<void> _deleteConfig(VpnConfig config) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除配置'),
        content: Text('确定删除 ${config.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _vpnManager.deleteConfig(config.id);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _vpnManager.dispose();
    super.dispose();
  }
}
