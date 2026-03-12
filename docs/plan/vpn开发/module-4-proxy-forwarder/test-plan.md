# 模块4：代理转发模块测试计划

> 原文链接：[用户需求原文](../../00-用户需求原文.md)  
> 模块说明：[代理转发模块](../README.md)

## 测试目标

验证代理转发模块的集成功能、协调能力和异常处理。

## 测试环境

- Flutter测试框架
- Mock SSH客户端
- Mock 代理服务器

## 单元测试清单

### 1. 模块集成测试

- [ ] 测试SSH客户端和代理服务器集成
- [ ] 测试模块间通信
- [ ] 测试启动顺序

### 2. 代理链路测试

- [ ] 测试完整代理链路启动
- [ ] 测试代理链路停止
- [ ] 测试链路状态监控

### 3. 状态管理测试

- [ ] 测试状态同步
- [ ] 测试状态变化通知
- [ ] 测试错误状态传播

### 4. 异常处理测试

- [ ] 测试SSH连接失败处理
- [ ] 测试代理服务启动失败处理
- [ ] 测试运行时异常恢复
- [ ] 测试资源清理

## 集成测试清单

### 1. 端到端测试

- [ ] 测试完整VPN连接流程
- [ ] 测试数据端到端传输
- [ ] 测试多次启动/停止

### 2. 异常场景测试

- [ ] 测试网络中断恢复
- [ ] 测试组件故障恢复
- [ ] 测试并发操作处理

## 测试用例示例

### 测试用例1：启动代理链路

```dart
test('启动代理链路', () async {
  final sshClient = MockSSHClient();
  final proxyServer = MockProxyServer();
  
  final forwarder = ProxyForwarder(
    sshClient: sshClient,
    proxyServer: proxyServer,
  );
  
  await forwarder.start();
  expect(forwarder.state, ProxyForwarderState.running);
  
  await forwarder.stop();
});
```

### 测试用例2：异常处理

```dart
test('SSH连接失败处理', () async {
  final sshClient = MockSSHClient();
  when(sshClient.connect()).thenThrow(Exception('连接失败'));
  
  final proxyServer = MockProxyServer();
  final forwarder = ProxyForwarder(
    sshClient: sshClient,
    proxyServer: proxyServer,
  );
  
  expect(
    () => forwarder.start(),
    throwsA(isA<Exception>()),
  );
});
```

## 测试执行

```bash
flutter test test/vpn/proxy_forwarder_test.dart
```

## 测试覆盖率目标

- 代码覆盖率：≥ 85%
- 分支覆盖率：≥ 75%
