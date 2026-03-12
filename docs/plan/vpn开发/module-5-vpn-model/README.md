# 模块5：VPN状态管理模块

> 原文链接：[用户需求原文](../00-用户需求原文.md)  
> 总体规划：[总体规划](../01-总体规划.md)

## 模块信息

- **文件位置**：`lib/models/vpn_model.dart`
- **依赖模块**：无
- **可并发开发**：是

## 功能需求

1. VPN配置数据模型
2. VPN连接状态管理
3. 配置持久化存储
4. 状态变化通知

## 任务清单

### 数据模型任务
- [ ] 定义VPN配置数据类
- [ ] 定义VPN连接状态枚举
- [ ] 实现数据序列化/反序列化

### 状态管理任务
- [ ] 实现Provider状态管理
- [ ] 实现配置列表管理
- [ ] 实现当前连接状态管理
- [ ] 实现状态变化通知

### 持久化任务
- [ ] 实现配置保存
- [ ] 实现配置加载
- [ ] 实现配置删除
- [ ] 实现配置更新

### 测试任务
- [ ] 编写数据模型测试
- [ ] 编写状态管理测试
- [ ] 编写持久化测试

## 技术实现

### 数据模型
```dart
class VPNConfig {
  final String id;
  final String name;
  final String host;
  final int port;
  final String username;
  final AuthType authType;
  final String? password;
  final String? privateKey;
  final int localProxyPort;
  
  Map<String, dynamic> toJson();
  factory VPNConfig.fromJson(Map<String, dynamic> json);
}

enum VPNConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error
}
```

### 状态管理
```dart
class VPNModel extends ChangeNotifier {
  List<VPNConfig> _configs = [];
  VPNConfig? _activeConfig;
  VPNConnectionState _state = VPNConnectionState.disconnected;
  
  Future<void> addConfig(VPNConfig config);
  Future<void> removeConfig(String id);
  Future<void> updateConfig(VPNConfig config);
  Future<void> connect(String id);
  Future<void> disconnect();
}
```

## 持久化方案

使用shared_preferences存储配置：
```yaml
dependencies:
  shared_preferences: ^2.2.0
```

## 关键技术点

1. **Provider模式**：使用ChangeNotifier通知UI更新
2. **数据持久化**：使用shared_preferences
3. **状态机**：管理VPN连接状态转换
4. **数据安全**：敏感信息加密存储
