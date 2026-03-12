# 模块2：SSH客户端模块

> 原文链接：[用户需求原文](../00-用户需求原文.md)  
> 总体规划：[总体规划](../01-总体规划.md)

## 模块信息

- **文件位置**：`lib/vpn/ssh_client.dart`
- **依赖模块**：无
- **可并发开发**：是

## 功能需求

1. 建立SSH连接（不依赖系统ssh命令）
2. 支持密码认证
3. 支持密钥认证
4. 创建本地端口转发（动态转发/SOCKS代理）
5. 维持连接心跳
6. 连接状态监控
7. 错误处理和重连机制

## 任务清单

### 依赖引入任务
- [ ] 添加dartssh2依赖到pubspec.yaml
- [ ] 验证dartssh2库功能

### 核心功能任务
- [ ] 实现SSH连接建立
- [ ] 实现密码认证
- [ ] 实现密钥认证
- [ ] 实现动态端口转发（SOCKS5代理）
- [ ] 实现连接心跳机制
- [ ] 实现连接状态监控
- [ ] 实现自动重连机制
- [ ] 实现连接断开和资源清理

### 测试任务
- [ ] 编写SSH连接测试
- [ ] 编写认证功能测试
- [ ] 编写端口转发测试
- [ ] 编写重连机制测试

## 技术实现

### 使用的库
```yaml
dependencies:
  dartssh2: ^2.9.0
```

### 核心类设计
```dart
class SSHClient {
  // SSH连接配置
  final String host;
  final int port;
  final String username;
  final String? password;
  final String? privateKey;
  final int localProxyPort;
  
  // 连接状态
  SSHConnectionState state;
  
  // 方法
  Future<void> connect();
  Future<void> disconnect();
  Future<void> startPortForwarding();
  void monitorConnection();
}
```

## 关键技术点

1. **不依赖系统ssh**：使用dartssh2纯Dart实现
2. **动态端口转发**：实现SOCKS5代理协议
3. **连接保活**：定期发送心跳包
4. **错误恢复**：网络中断时自动重连
