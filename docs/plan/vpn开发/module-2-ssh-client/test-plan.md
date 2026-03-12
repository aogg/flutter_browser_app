# 模块2：SSH客户端模块测试计划

> 原文链接：[用户需求原文](../../00-用户需求原文.md)  
> 模块说明：[SSH客户端模块](../README.md)

## 测试目标

验证SSH客户端模块的功能正确性、稳定性和安全性。

## 测试环境

- Flutter测试框架
- 测试SSH服务器（本地或远程）
- 不同网络环境（WiFi、移动网络、弱网）

## 单元测试清单

### 1. SSH连接测试

- [ ] 测试成功建立SSH连接
- [ ] 测试连接超时处理
- [ ] 测试无效主机地址
- [ ] 测试无效端口号
- [ ] 测试网络不可达情况

### 2. 密码认证测试

- [ ] 测试正确密码认证成功
- [ ] 测试错误密码认证失败
- [ ] 测试空密码处理
- [ ] 测试特殊字符密码

### 3. 密钥认证测试

- [ ] 测试有效私钥认证成功
- [ ] 测试无效私钥认证失败
- [ ] 测试加密私钥（带密码）
- [ ] 测试不同密钥格式（RSA、ED25519）
- [ ] 测试私钥文件不存在

### 4. 端口转发测试

- [ ] 测试动态端口转发（SOCKS5）
- [ ] 测试本地端口监听
- [ ] 测试端口已被占用情况
- [ ] 测试数据转发正确性
- [ ] 测试并发连接处理

### 5. 连接保活测试

- [ ] 测试心跳机制
- [ ] 测试长时间空闲连接
- [ ] 测试网络中断检测
- [ ] 测试自动重连机制

### 6. 错误处理测试

- [ ] 测试连接中断处理
- [ ] 测试认证失败处理
- [ ] 测试资源清理
- [ ] 测试异常情况恢复

## 集成测试清单

### 1. 端到端连接测试

- [ ] 测试完整连接流程（连接→认证→转发→断开）
- [ ] 测试多次连接/断开循环
- [ ] 测试快速重连

### 2. 性能测试

- [ ] 测试连接建立时间
- [ ] 测试数据传输速度
- [ ] 测试内存使用情况
- [ ] 测试CPU使用情况

### 3. 稳定性测试

- [ ] 测试长时间运行稳定性（24小时）
- [ ] 测试网络切换场景
- [ ] 测试弱网环境
- [ ] 测试高并发场景

## 测试用例示例

### 测试用例1：成功建立SSH连接

```dart
test('SSH连接成功', () async {
  final client = SSHClient(
    host: 'test.example.com',
    port: 22,
    username: 'testuser',
    password: 'testpass',
    localProxyPort: 1080,
  );
  
  await client.connect();
  expect(client.state, SSHConnectionState.connected);
  
  await client.disconnect();
});
```

### 测试用例2：密码认证失败

```dart
test('密码认证失败', () async {
  final client = SSHClient(
    host: 'test.example.com',
    port: 22,
    username: 'testuser',
    password: 'wrongpass',
    localProxyPort: 1080,
  );
  
  expect(
    () => client.connect(),
    throwsA(isA<AuthenticationException>()),
  );
});
```

### 测试用例3：端口转发功能

```dart
test('SOCKS5代理转发', () async {
  final client = SSHClient(
    host: 'test.example.com',
    port: 22,
    username: 'testuser',
    password: 'testpass',
    localProxyPort: 1080,
  );
  
  await client.connect();
  await client.startPortForwarding();
  
  // 验证本地端口已监听
  expect(client.isProxyRunning, true);
  
  await client.disconnect();
});
```

## 测试数据准备

### SSH测试服务器配置

```yaml
测试服务器1（密码认证）:
  host: test1.example.com
  port: 22
  username: testuser1
  password: testpass1

测试服务器2（密钥认证）:
  host: test2.example.com
  port: 22
  username: testuser2
  privateKey: /path/to/test_key
```

## 测试执行

```bash
# 运行所有测试
flutter test test/vpn/ssh_client_test.dart

# 运行特定测试
flutter test test/vpn/ssh_client_test.dart --name "SSH连接成功"
```

## 测试覆盖率目标

- 代码覆盖率：≥ 80%
- 分支覆盖率：≥ 70%
- 关键路径覆盖率：100%
