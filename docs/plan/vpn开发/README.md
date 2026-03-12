# VPN配置功能开发计划

## 文档索引

### 核心文档
- [用户需求原文](./00-用户需求原文.md) - 原始需求描述
- [总体规划](./01-总体规划.md) - 架构设计和模块划分

### 功能模块

#### 模块1：VPN配置UI模块
- [模块说明](./module-1-vpn-ui/README.md)
- [测试计划](./module-1-vpn-ui/test-plan.md)
- TUI设计：
  - [设置页面入口](./module-1-vpn-ui/tui/00-settings-entry/entry.md)
  - [配置列表页面](./module-1-vpn-ui/tui/01-list-page/list.md)
  - [添加配置流程](./module-1-vpn-ui/tui/02-add-config/add-flow.md)
  - [连接VPN流程](./module-1-vpn-ui/tui/03-connect-flow/connect.md)
  - [编辑配置流程](./module-1-vpn-ui/tui/04-edit-flow/edit.md)

#### 模块2：SSH客户端模块
- [模块说明](./module-2-ssh-client/README.md)
- [测试计划](./module-2-ssh-client/test-plan.md)

#### 模块3：正向代理服务模块
- [模块说明](./module-3-proxy-server/README.md)
- [测试计划](./module-3-proxy-server/test-plan.md)

#### 模块4：代理转发模块
- [模块说明](./module-4-proxy-forwarder/README.md)
- [测试计划](./module-4-proxy-forwarder/test-plan.md)

#### 模块5：VPN状态管理模块
- [模块说明](./module-5-vpn-model/README.md)
- [测试计划](./module-5-vpn-model/test-plan.md)

### 平台差异说明

- [Android平台](./platform-differences/android.md) - ✅ 完全支持，需要前台服务
- [iOS平台](./platform-differences/ios.md) - ⚠️ 后台运行受限
- [Windows平台](./platform-differences/windows.md) - ✅ 完全支持
- [macOS平台](./platform-differences/macos.md) - ✅ 完全支持
- [Linux平台](./platform-differences/linux.md) - ✅ 完全支持
- [Web平台](./platform-differences/web.md) - ❌ 不支持

## 开发流程

### 第一阶段：并发开发（可同时进行）
1. 模块1：VPN配置UI
2. 模块2：SSH客户端
3. 模块3：正向代理服务
4. 模块5：VPN状态管理

### 第二阶段：集成开发
5. 模块4：代理转发（依赖模块2和3）

### 第三阶段：测试优化
- 单元测试（每个模块独立测试）
- 集成测试（模块间协作测试）
- 端到端测试（完整功能流程测试）
- 多平台测试（各平台适配测试）

## 技术栈

- **Flutter**: UI框架
- **dartssh2**: SSH客户端库（不依赖系统ssh命令）
- **dart:io**: Socket编程
- **Provider**: 状态管理
- **shared_preferences**: 数据持久化

## 关键技术点

1. **不依赖系统SSH**：使用dartssh2纯Dart实现
2. **代理链路**：网页 → Flutter代理 → SSH代理 → 远端服务器
3. **状态管理**：实时监控连接状态
4. **错误处理**：自动重连机制
5. **多平台适配**：针对不同平台的特殊处理

## UI特性

- VPN类型选择（SSH隧道、OpenVPN、WireGuard等）
- 启动/停止按钮控制
- 实时连接状态显示
- 从设置页面便捷访问

## 测试策略

每个模块都有独立的测试计划，包括：
- 单元测试：验证模块内部功能
- 集成测试：验证模块间协作
- Widget测试：验证UI交互（模块1）
- 端到端测试：验证完整流程

测试覆盖率目标：代码覆盖率 ≥ 80%
