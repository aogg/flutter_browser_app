# 模块5：VPN状态管理模块测试计划

> 原文链接：[用户需求原文](../../00-用户需求原文.md)  
> 模块说明：[VPN状态管理模块](../README.md)

## 测试目标

验证VPN状态管理的数据模型、持久化和状态通知功能。

## 测试环境

- Flutter测试框架
- Mock SharedPreferences

## 单元测试清单

### 1. 数据模型测试

- [ ] 测试VPNConfig序列化
- [ ] 测试VPNConfig反序列化
- [ ] 测试数据验证
- [ ] 测试默认值

### 2. 配置管理测试

- [ ] 测试添加配置
- [ ] 测试删除配置
- [ ] 测试更新配置
- [ ] 测试查询配置
- [ ] 测试配置列表

### 3. 状态管理测试

- [ ] 测试状态变化通知
- [ ] 测试当前连接状态
- [ ] 测试活动配置管理

### 4. 持久化测试

- [ ] 测试配置保存
- [ ] 测试配置加载
- [ ] 测试数据迁移
- [ ] 测试存储失败处理

## 测试用例示例

### 测试用例1：添加配置

```dart
test('添加VPN配置', () async {
  final model = VPNModel();
  
  final config = VPNConfig(
    id: '1',
    name: '测试VPN',
    host: 'test.com',
    port: 22,
    username: 'user',
    authType: AuthType.password,
    password: 'pass',
    localProxyPort: 1080,
  );
  
  await model.addConfig(config);
  expect(model.configs.length, 1);
  expect(model.configs.first.name, '测试VPN');
});
```

### 测试用例2：配置序列化

```dart
test('配置序列化和反序列化', () {
  final config = VPNConfig(
    id: '1',
    name: '测试VPN',
    host: 'test.com',
    port: 22,
    username: 'user',
    authType: AuthType.password,
    password: 'pass',
    localProxyPort: 1080,
  );
  
  final json = config.toJson();
  final restored = VPNConfig.fromJson(json);
  
  expect(restored.name, config.name);
  expect(restored.host, config.host);
});
```

## 测试执行

```bash
flutter test test/models/vpn_model_test.dart
```

## 测试覆盖率目标

- 代码覆盖率：≥ 90%
- 分支覆盖率：≥ 85%
