import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/vpn_config_model.dart';

class VpnConfigDialog extends StatefulWidget {
  final VpnConfig? config;

  const VpnConfigDialog({super.key, this.config});

  @override
  State<VpnConfigDialog> createState() => _VpnConfigDialogState();
}

class _VpnConfigDialogState extends State<VpnConfigDialog> {
  late TextEditingController _nameController;
  late TextEditingController _hostController;
  late TextEditingController _portController;
  late TextEditingController _usernameController;
  late TextEditingController _credentialController;
  late TextEditingController _localPortController;
  late TextEditingController _tunnelPortController;
  AuthType _authType = AuthType.password;

  @override
  void initState() {
    super.initState();
    final config = widget.config;
    _nameController = TextEditingController(text: config?.name ?? '');
    _hostController = TextEditingController(text: config?.host ?? '');
    _portController = TextEditingController(text: config?.port.toString() ?? '22');
    _usernameController = TextEditingController(text: config?.username ?? '');
    _credentialController = TextEditingController();
    _localPortController = TextEditingController(text: config?.localProxyPort.toString() ?? '8888');
    _tunnelPortController = TextEditingController(text: config?.sshTunnelPort.toString() ?? '1080');
    _authType = config?.authType ?? AuthType.password;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.config == null ? '添加 VPN' : '编辑 VPN'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: '名称'),
            ),
            TextField(
              controller: _hostController,
              decoration: const InputDecoration(labelText: '服务器地址'),
            ),
            TextField(
              controller: _portController,
              decoration: const InputDecoration(labelText: 'SSH 端口'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: '用户名'),
            ),
            DropdownButtonFormField<AuthType>(
              value: _authType,
              decoration: const InputDecoration(labelText: '认证方式'),
              items: const [
                DropdownMenuItem(value: AuthType.password, child: Text('密码')),
                DropdownMenuItem(value: AuthType.privateKey, child: Text('私钥')),
              ],
              onChanged: (value) => setState(() => _authType = value!),
            ),
            TextField(
              controller: _credentialController,
              decoration: InputDecoration(
                labelText: _authType == AuthType.password ? '密码' : '私钥',
              ),
              obscureText: _authType == AuthType.password,
              maxLines: _authType == AuthType.privateKey ? 5 : 1,
            ),
            TextField(
              controller: _localPortController,
              decoration: const InputDecoration(labelText: '本地代理端口'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _tunnelPortController,
              decoration: const InputDecoration(labelText: 'SSH 隧道端口'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('保存'),
        ),
      ],
    );
  }

  void _save() {
    final config = VpnConfig(
      id: widget.config?.id ?? const Uuid().v4(),
      name: _nameController.text,
      host: _hostController.text,
      port: int.parse(_portController.text),
      username: _usernameController.text,
      authType: _authType,
      localProxyPort: int.parse(_localPortController.text),
      sshTunnelPort: int.parse(_tunnelPortController.text),
    );

    Navigator.pop(context, {
      'config': config,
      'credential': _credentialController.text.isNotEmpty ? _credentialController.text : null,
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _credentialController.dispose();
    _localPortController.dispose();
    _tunnelPortController.dispose();
    super.dispose();
  }
}
