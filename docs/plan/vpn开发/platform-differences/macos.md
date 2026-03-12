# macOS平台VPN功能差异说明

> 原文链接：[用户需求原文](../00-用户需求原文.md)

## 平台特性

- **系统版本**：支持macOS 10.14 及以上
- **架构支持**：x64, arm64 (Apple Silicon)

## 功能支持情况

### ✅ 完全支持

1. **SSH客户端**
   - dartssh2库完全支持
   - 密码认证和密钥认证均可用
   - 动态端口转发（SOCKS5代理）

2. **本地代理服务**
   - Socket监听任意端口
   - HTTP CONNECT代理
   - SOCKS5代理

3. **后台运行**
   - 完全支持后台运行
   - 支持菜单栏应用模式
   - 支持登录时启动

### ⚠️ 注意事项

1. **网络权限**
   - macOS 10.15+需要网络权限授权
   - 首次运行会弹出权限请求

2. **沙盒限制**
   - App Store版本需要启用网络沙盒
   - 需要在entitlements中声明网络权限

3. **文件访问**
   - 可以访问用户目录下的私钥文件
   - 建议使用~/.ssh/路径
   - 支持文件选择器

## 实现要点

### 1. 菜单栏应用

使用menubar包实现菜单栏应用：

```yaml
dependencies:
  menubar: ^0.1.0
```

### 2. 权限配置

在macos/Runner/DebugProfile.entitlements中添加：

```xml
<key>com.apple.security.network.client</key>
<true/>
<key>com.apple.security.network.server</key>
<true/>
```

### 3. 登录时启动

使用launch_at_startup包：

```yaml
dependencies:
  launch_at_startup: ^0.2.0
```

### 4. 私钥路径

支持标准SSH私钥路径：
- `~/.ssh/id_rsa`
- `~/.ssh/id_ed25519`

## 测试要点

1. Intel和Apple Silicon芯片测试
2. 不同macOS版本测试（10.14, 11.0, 12.0, 13.0+）
3. 网络权限授权流程测试
4. 菜单栏应用功能测试
5. 登录时启动测试
6. 私钥文件访问测试

## 已知问题

1. **Apple Silicon兼容性**
   - 需要编译arm64版本
   - 某些依赖可能需要更新

2. **公证要求**
   - 分发需要Apple公证
   - 需要开发者账号

## 与其他桌面平台的差异

| 功能 | Windows | macOS | Linux |
|------|---------|-------|-------|
| 系统托盘/菜单栏 | ✅ 系统托盘 | ✅ 菜单栏 | ✅ 系统托盘 |
| 开机自启动 | ✅ 支持 | ✅ 支持 | ✅ 支持 |
| 文件系统访问 | ✅ 自由 | ⚠️ 沙盒限制 | ✅ 自由 |
| 权限管理 | ⚠️ 防火墙 | ⚠️ 网络权限 | ✅ 无限制 |

## 优化建议

1. 实现菜单栏应用模式（更符合macOS习惯）
2. 支持Touch Bar快捷操作
3. 支持系统代理设置集成
4. 添加macOS通知中心支持
5. 支持Spotlight搜索
