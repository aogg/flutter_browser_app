# Android平台VPN功能差异说明

> 原文链接：[用户需求原文](../00-用户需求原文.md)

## 平台特性

- **系统版本**：支持Android 5.0 (API 21) 及以上
- **架构支持**：arm64-v8a, armeabi-v7a, x86_64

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
   - 支持后台服务
   - 可使用Foreground Service保持连接

### ⚠️ 部分限制

1. **网络权限**
   - 需要在AndroidManifest.xml中声明网络权限
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
   ```

2. **后台限制**
   - Android 8.0+后台服务受限
   - 需要使用Foreground Service并显示通知
   - 需要声明FOREGROUND_SERVICE权限

3. **电池优化**
   - 可能被系统电池优化影响
   - 建议引导用户关闭应用的电池优化

## 实现要点

### 1. 后台服务实现

需要创建Foreground Service保持VPN连接：

```kotlin
// MainActivity.kt
class VpnService : Service() {
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notification = createNotification()
        startForeground(NOTIFICATION_ID, notification)
        return START_STICKY
    }
}
```

### 2. 权限配置

AndroidManifest.xml需要添加：

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

### 3. 代理端口选择

- 建议使用1024以上端口（无需root权限）
- 默认端口：1080（SOCKS5标准端口）

## 测试要点

1. 不同Android版本测试（5.0, 8.0, 10.0, 12.0+）
2. 后台运行稳定性测试
3. 网络切换测试（WiFi ↔ 移动网络）
4. 电池优化影响测试
5. 应用切换到后台后的连接保持

## 已知问题

1. **Android 12+通知权限**
   - 需要动态请求通知权限
   - 否则Foreground Service无法启动

2. **某些厂商系统限制**
   - 小米、华为等厂商可能有额外的后台限制
   - 需要引导用户手动设置允许后台运行

## 优化建议

1. 使用WorkManager管理后台任务
2. 实现网络状态监听，自动重连
3. 提供电池优化白名单引导
4. 添加连接状态通知栏显示
