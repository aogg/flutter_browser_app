# iOS平台VPN功能差异说明

> 原文链接：[用户需求原文](../00-用户需求原文.md)

## 平台特性

- **系统版本**：支持iOS 12.0 及以上
- **架构支持**：arm64 (iPhone 5s及以上)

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

### ⚠️ 重要限制

1. **后台运行限制**
   - iOS对后台运行有严格限制
   - 应用进入后台后，网络连接会在短时间内被挂起
   - **无法像Android一样保持长时间后台连接**
   - 建议：应用切换到后台时自动断开VPN

2. **网络权限**
   - 需要在Info.plist中声明网络使用说明
   ```xml
   <key>NSAppTransportSecurity</key>
   <dict>
       <key>NSAllowsArbitraryLoads</key>
       <true/>
   </dict>
   ```

3. **文件访问限制**
   - 私钥文件需要存储在应用沙盒内
   - 无法直接访问系统文件路径
   - 需要使用文件选择器导入私钥

## 实现要点

### 1. 后台模式配置

虽然有限制，但可以尝试配置后台模式：

```xml
<!-- Info.plist -->
<key>UIBackgroundModes</key>
<array>
    <key>fetch</key>
    <key>processing</key>
</array>
```

**注意**：即使配置了后台模式，iOS仍会在一定时间后挂起网络连接。

### 2. 生命周期管理

```dart
// 监听应用生命周期
class VPNManager with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // 应用进入后台，建议断开VPN
      disconnectVPN();
    }
  }
}
```

### 3. 文件选择器

使用file_picker包导入私钥：

```dart
FilePickerResult? result = await FilePicker.platform.pickFiles();
if (result != null) {
  File file = File(result.files.single.path!);
  String privateKey = await file.readAsString();
}
```

## 测试要点

1. 不同iOS版本测试（12.0, 14.0, 15.0, 16.0+）
2. 应用切换到后台的行为测试
3. 锁屏后的连接状态测试
4. 内存限制测试
5. 私钥文件导入测试

## 已知问题

1. **后台连接无法保持**
   - iOS系统限制，无法长时间保持后台网络连接
   - 建议在UI上明确提示用户

2. **文件路径限制**
   - 无法使用绝对路径访问私钥
   - 需要用户通过文件选择器导入

3. **App Store审核**
   - 需要明确说明网络使用目的
   - 可能需要提供隐私政策

## 与Android的主要差异

| 功能 | Android | iOS |
|------|---------|-----|
| 后台运行 | ✅ 支持（Foreground Service） | ❌ 严格限制 |
| 长连接保持 | ✅ 可以 | ❌ 不可以 |
| 文件系统访问 | ✅ 相对自由 | ❌ 沙盒限制 |
| 通知显示 | ✅ 必需（前台服务） | ⚠️ 可选 |

## 优化建议

1. **明确提示用户**：在UI上说明iOS无法后台保持连接
2. **自动断开机制**：应用进入后台时自动断开VPN
3. **快速重连**：应用返回前台时提供一键重连
4. **状态保存**：保存最后使用的VPN配置，方便快速重连
5. **文件管理**：提供私钥文件的导入和管理功能
