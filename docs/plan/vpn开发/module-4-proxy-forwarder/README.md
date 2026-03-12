# 模块4：代理转发模块

> 原文链接：[用户需求原文](../00-用户需求原文.md)  
> 总体规划：[总体规划](../01-总体规划.md)

## 模块信息

- **文件位置**：`lib/vpn/proxy_forwarder.dart`
- **依赖模块**：SSH客户端模块、正向代理服务模块
- **可并发开发**：否（需要等待模块2和3完成）

## 功能需求

1. 协调SSH客户端和代理服务器
2. 管理完整的代理链路
3. 监控转发状态
4. 处理异常和重连

## 任务清单

### 集成任务
- [ ] 集成SSH客户端模块
- [ ] 集成正向代理服务模块
- [ ] 实现模块间通信

### 核心功能任务
- [ ] 实现代理链路启动
- [ ] 实现代理链路停止
- [ ] 实现状态监控
- [ ] 实现异常处理
- [ ] 实现自动恢复机制

### 测试任务
- [ ] 编写集成测试
- [ ] 编写端到端测试
- [ ] 编写异常恢复测试

## 技术实现

### 核心类设计
```dart
class ProxyForwarder {
  final SSHClient sshClient;
  final ProxyServer proxyServer;
  
  ProxyForwarderState state;
  
  Future<void> start();
  Future<void> stop();
  void monitorStatus();
  Future<void> handleError(Exception e);
}
```

## 数据流

```
网页客户端
    ↓
Flutter代理服务器 (端口A)
    ↓
SSH本地代理 (端口B)
    ↓
SSH隧道
    ↓
远端服务器
    ↓
目标网站
```

## 关键技术点

1. **模块协调**：确保SSH和代理服务正确启动顺序
2. **状态同步**：实时监控各组件状态
3. **错误传播**：正确处理各层级错误
4. **资源管理**：确保资源正确释放
