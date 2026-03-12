# 模块3：正向代理服务模块测试计划

> 原文链接：[用户需求原文](../../00-用户需求原文.md)  
> 模块说明：[正向代理服务模块](../README.md)

## 测试目标

验证正向代理服务的功能正确性、性能和稳定性。

## 测试环境

- Flutter测试框架
- 上游代理服务器（SSH代理）
- HTTP/SOCKS5客户端测试工具

## 单元测试清单

### 1. HTTP CONNECT代理测试

- [ ] 测试HTTP CONNECT请求解析
- [ ] 测试HTTPS连接建立
- [ ] 测试HTTP响应转发
- [ ] 测试无效HTTP请求处理

### 2. SOCKS5代理测试

- [ ] 测试SOCKS5握手协商
- [ ] 测试SOCKS5连接请求
- [ ] 测试SOCKS5数据转发
- [ ] 测试SOCKS5错误响应

### 3. 服务器启动/停止测试

- [ ] 测试服务器成功启动
- [ ] 测试端口监听
- [ ] 测试服务器正常停止
- [ ] 测试端口释放

### 4. 数据转发测试

- [ ] 测试客户端到上游的数据转发
- [ ] 测试上游到客户端的数据转发
- [ ] 测试双向数据流
- [ ] 测试大数据包转发

### 5. 并发连接测试

- [ ] 测试多个并发连接
- [ ] 测试连接池管理
- [ ] 测试连接超时处理
- [ ] 测试连接关闭清理

### 6. 错误处理测试

- [ ] 测试上游连接失败
- [ ] 测试客户端断开连接
- [ ] 测试网络异常处理
- [ ] 测试资源泄漏防护

## 集成测试清单

### 1. 端到端代理测试

- [ ] 测试完整HTTP代理流程
- [ ] 测试完整SOCKS5代理流程
- [ ] 测试与SSH代理集成

### 2. 性能测试

- [ ] 测试吞吐量
- [ ] 测试延迟
- [ ] 测试并发连接数
- [ ] 测试内存使用

### 3. 稳定性测试

- [ ] 测试长时间运行
- [ ] 测试高负载场景
- [ ] 测试异常恢复

## 测试用例示例

### 测试用例1：启动代理服务器

```dart
test('启动代理服务器', () async {
  final server = ProxyServer(
    port: 8080,
    upstreamHost: 'localhost',
    upstreamPort: 1080,
  );
  
  await server.start();
  expect(server.isRunning, true);
  
  await server.stop();
});
```

### 测试用例2：HTTP CONNECT代理

```dart
test('HTTP CONNECT代理', () async {
  final server = ProxyServer(
    port: 8080,
    upstreamHost: 'localhost',
    upstreamPort: 1080,
  );
  
  await server.start();
  
  // 模拟HTTP CONNECT请求
  final client = await Socket.connect('localhost', 8080);
  client.write('CONNECT example.com:443 HTTP/1.1\r\n\r\n');
  
  final response = await client.first;
  expect(String.fromCharCodes(response), contains('200'));
  
  await client.close();
  await server.stop();
});
```

### 测试用例3：数据转发

```dart
test('数据转发正确性', () async {
  final server = ProxyServer(
    port: 8080,
    upstreamHost: 'localhost',
    upstreamPort: 1080,
  );
  
  await server.start();
  
  final testData = 'Hello, World!';
  final client = await Socket.connect('localhost', 8080);
  client.write(testData);
  
  // 验证数据正确转发
  // ...
  
  await client.close();
  await server.stop();
});
```

## 测试执行

```bash
# 运行所有测试
flutter test test/vpn/proxy_server_test.dart

# 运行特定测试
flutter test test/vpn/proxy_server_test.dart --name "启动代理服务器"
```

## 测试覆盖率目标

- 代码覆盖率：≥ 80%
- 分支覆盖率：≥ 70%
- 关键路径覆盖率：100%
