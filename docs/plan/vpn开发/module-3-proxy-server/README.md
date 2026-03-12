# 模块3：正向代理服务模块

> 原文链接：[用户需求原文](../00-用户需求原文.md)  
> 总体规划：[总体规划](../01-总体规划.md)

## 模块信息

- **文件位置**：`lib/vpn/proxy_server.dart`
- **依赖模块**：无
- **可并发开发**：是

## 功能需求

1. 启动HTTP/SOCKS5代理服务器
2. 监听指定端口
3. 接收网页客户端的代理请求
4. 将请求转发到上游代理（SSH代理）
5. 返回响应数据给客户端

## 任务清单

### 核心功能任务
- [ ] 实现HTTP CONNECT代理协议
- [ ] 实现SOCKS5代理协议
- [ ] 实现代理服务器监听
- [ ] 实现请求解析
- [ ] 实现数据转发逻辑
- [ ] 实现错误处理

### 测试任务
- [ ] 编写HTTP代理测试
- [ ] 编写SOCKS5代理测试
- [ ] 编写数据转发测试

## 技术实现

### 核心类设计
```dart
class ProxyServer {
  final int port;
  final String upstreamHost;
  final int upstreamPort;
  
  ServerSocket? _server;
  bool _isRunning = false;
  
  Future<void> start();
  Future<void> stop();
  void _handleClient(Socket client);
  Future<void> _forwardData(Socket client, Socket upstream);
}
```

## 代理协议

### HTTP CONNECT
```
CONNECT example.com:443 HTTP/1.1
Host: example.com:443
```

### SOCKS5
- 握手协商
- 认证（可选）
- 连接请求
- 数据转发

## 关键技术点

1. **Socket编程**：使用Dart的dart:io库
2. **异步处理**：处理多个并发连接
3. **数据转发**：双向流式传输
4. **协议解析**：正确解析HTTP/SOCKS5协议
