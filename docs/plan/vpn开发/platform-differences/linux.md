# Linux平台VPN功能差异说明

> 原文链接：[用户需求原文](../00-用户需求原文.md)

## 平台特性

- **系统版本**：支持主流Linux发行版（Ubuntu 18.04+, Debian 10+, Fedora 30+等）
- **架构支持**：x64, arm64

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
   - 支持系统托盘
   - 支持systemd服务

### ✅ 无特殊限制

Linux平台对网络应用限制最少，几乎所有功能都可以正常使用。

## 实现要点

### 1. 系统托盘

使用system_tray包：

```yaml
dependencies:
  system_tray: ^2.0.0
```

### 2. systemd服务（可选）

可以创建systemd服务实现开机自启动：

```ini
[Unit]
Description=Flutter Browser VPN
After=network.target

[Service]
Type=simple
User=%i
ExecStart=/path/to/flutter_browser
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

### 3. 文件路径

- 完全支持绝对路径
- 标准SSH私钥路径：`~/.ssh/id_rsa`
- 无沙盒限制

### 4. 端口权限

- 1024以下端口需要root权限或CAP_NET_BIND_SERVICE能力
- 建议使用1024以上端口

## 测试要点

1. 不同发行版测试（Ubuntu, Debian, Fedora, Arch等）
2. 不同桌面环境测试（GNOME, KDE, XFCE等）
3. Wayland和X11显示服务器测试
4. 系统托盘功能测试
5. 文件权限测试

## 已知问题

1. **系统托盘兼容性**
   - 某些桌面环境可能不支持系统托盘
   - 需要提供无托盘模式

2. **依赖库**
   - 可能需要安装额外的系统库
   - 建议提供依赖检查脚本

## 优化建议

1. 提供AppImage或Snap打包，简化安装
2. 支持systemd服务模式
3. 提供命令行接口（CLI）
4. 支持Linux系统代理设置集成
5. 添加桌面通知支持
