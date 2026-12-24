---
title: Dart / Flutter 客户端最佳实践
description: tkwf-dart-client 最佳实践：应用级 TkwfHost、会话与登录、生成契约调用、QueryBuilder 分页、错误处理、CallOptions 与事件侧信道——以代码为主
---
# Dart / Flutter 客户端最佳实践

> 适用：Flutter 应用接入 `tkwf-dart-client`（`packages/tkwf_dart_client` + `packages/tkwf_dart_flutter`），GraphQL 与 REST 运行期均已落地（v4.10.188 / `tkwf_dart_client` 0.7.0）。
> 源文档：[G07F](https://github.com/LoongBa/TKWF.Framework/blob/master/docs/G07F-RPC-%E8%BF%9C%E7%A8%8B%E8%BF%87%E7%A8%8B%E8%B0%83%E7%94%A8-DartFlutter%E5%AE%A2%E6%88%B7%E7%AB%AF-%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md) · [D07D](https://github.com/LoongBa/TKWF.Framework/blob/master/docs/D07D-RPC-Dart%E5%AE%A2%E6%88%B7%E7%AB%AFSDK%E6%9E%B6%E6%9E%84-%E8%AE%BE%E8%AE%A1%E6%96%B9%E6%A1%88.md) · D07（多端最佳实践基线）· 仓库 [`tkwf-dart-client`](https://github.com/LoongBa/tkwf-dart-client)
> 对齐版本：TKWF V4.10.194 · `tkwf_dart_client` 0.7.0（共享 REST 向量 v2 / 326 测试）

---

## 一、心智模型：页面只做三件事

```dart
final host = TkwfScope.of(context);                 // 1. 同步取应用级 Host（零 IO）
final user = host.user;                             //    会话已在 bootstrap() 驻留内存
final profile = await user.use<UserInfoService>()   // 2. 调生成用例类（强类型）
    .getMyProfile();
// 3. 结果已是 DTO；失败抛 DomainClientError
```

**不写**：HTTP 请求、GraphQL/REST 字符串、JSON 序列化、header、错误码字面量、手写模型类——全部来自 `lib/contract/*.g.dart`（只读生成物）。

---

## 二、应用级 Host：创建一次，注入组件树

```dart
// main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final host = TkwfHost.init(
    storageKey: 'app_login',                 // 多场景/多后端用不同 key
    contracts: tkwfContracts,                // lib/contract 生成物汇总
    options: TkwfOptions(
      endpoint: 'https://api.example.com/graphql',
      transportType: TkwfTransportType.graphql,
      storage: const SecureSessionStorage(),
      onAuthRequired: () => router.go('/login'),
      onGlobalError: (err) => logger.warn('${err.code}: ${err.message}'),
      retry: const TkwfRetryConfig(),        // 默认仅 query 自动重试
    ),
  );

  await host.bootstrap();                    // 冷启动只恢复一次
  runApp(TkwfScope(host: host, child: const App()));
}
```

- `TkwfHost` 是**应用级实例而非全局单例**：多后端 → 多个 Host（不同 `storageKey`/`endpoint`）。
- `bootstrap()` 只在冷启动 / hot restart / 进程重启时调用；页面切换不重复读存储（`flutter_secure_storage` 是异步平台通道）。

---

## 三、会话存储与路由守卫

```dart
class SecureSessionStorage implements TkwfStorage {
  const SecureSessionStorage();
  static const _s = FlutterSecureStorage();
  @override Future<String?> read(String key) => _s.read(key: key);
  @override Future<void> write(String key, String value) => _s.write(key: key, value: value);
  @override Future<void> delete(String key) => _s.delete(key: key);
}
```

```dart
final router = GoRouter(
  refreshListenable: TkwfAuthNotifier(host),   // host.authChanges → 自动重定向
  redirect: (context, state) {
    final goingLogin = state.matchedLocation == '/login';
    if (!host.isAuthenticated) return goingLogin ? null : '/login';
    if (goingLogin) return '/';
    return null;
  },
  routes: [...],
);
```

---

## 四、登录与登出

```dart
// 默认安全登录：requestChallenge → PBKDF2 → HMAC → loginByContext（后端不收明文）
await host.guest.loginAs(userName: '13800138000', password: 'secret');

// 需要进度/后台 isolate 计算
await host.guest.loginSecure(
  '13800138000', 'secret',
  onProgress: (phase) => debugPrint('登录中: $phase'), // hashing / signing / submitting
);

// 登出：远端注销 best-effort → 清内存 + 删 storage → authChanges 通知
await host.user.logout();
```

- 登录成功后 `host.isAuthenticated == true`，`host.user` 可用；路由守卫经 `authChanges` 自动跳转。
- JWT 会话过期时 SDK 保留 refreshToken，由消费方调用 `host.user.refreshJwt()`；不自动刷新。
- `useSecureLogin: false` 仅在后端未实现 Challenge 时**显式**配置。

---

## 五、页面调用：在回调里 await，不在 build 里

```dart
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfileDto? _profile;

  Future<void> _load() async {
    // ✅ 事件回调 / 控制器里调用异步 Case
    final user = TkwfScope.of(context).user;
    try {
      final profile = await user.use<UserInfoService>().getMyProfile();
      if (!mounted) return;
      setState(() => _profile = profile);
    } on DomainClientError catch (e) {
      if (!mounted) return;
      _showError(e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _load,
      child: Text(_profile?.name ?? '加载资料'),
    );
  }
}
```

```dart
// ❌ 反例：build() 里发请求 / 读存储 / 等待会话
@override
Widget build(BuildContext context) {
  // 不要在这里 await host.user / 读 storage / 触发 RPC
  return FutureBuilder(...);     // 错：build 可能多次调用，重复发请求
}
```

- `user.use<T>()` 每次返回轻量用例对象（不发请求），调用时解析当前会话——登录/登出后旧引用仍正确。
- 跨多个 Case 的编排写到 `lib/usecase/` 薄壳，页面只调薄壳。

---

## 六、列表与分页（QueryBuilder）

```dart
final page = await user.query<PaymentLog>()
    .where((f) => f.amount.gt('100'))                 // Decimal 入参为字符串 → 无引号字面量 gt: 100
    .where((f) => f.paymentTime.gte(DateTime.utc(2026, 1, 1)))
    .orderBy((f) => f.paymentTime.desc())
    .page(1, 20)
    .toPage();                                        // TkwfPagedResponse<PaymentLog>

// page.items / page.totalCount / page.pageInfo?.hasNextPage
final page2 = await user.query<PaymentLog>()
    .where((f) => f.amount.gt('100'))
    .nextPage()
    .toPage();
```

- 顺序翻页用 `nextPage()`/`prevPage()`；`page(n>1)` 无前序游标会 **fail-loud**（不静默回第一页）。
- `.select(...)` 首期仅裁剪 selection，未选中的必填标量解码会报 `INVALID_ARGUMENT`；最小切片建议默认全字段。
- QueryBuilder 是 GraphQL 专属：REST transport 下 `query<T>()` 直接 fail-loud。

---

## 七、表单提交与错误处理

```dart
try {
  final result = await user.use<StoreService>().updateStore(
    id: storeId,
    input: UpdateStoreInput(name: name, status: StoreStatus.enabled),
  );
} on DomainClientError catch (e) {
  switch (e.code) {
    case TkwfErrorCodes.validationError: _snack('请检查输入：${e.message}');
    case TkwfErrorCodes.forbidden:       _snack('无权限');
    case TkwfErrorCodes.rateLimited:     _countdown(e.retryAfterSeconds); // SDK 不自动重试
    default:                             _snack(e.message);
  }
}
```

| 场景 | `code` | 建议处置 |
|:--|:--|:--|
| 会话过期/未登录 | `AUTH_REQUIRED` | SDK 清会话并通知 → 守卫跳登录 |
| 401 会话失效 | `AUTH_EXPIRED` | JWT 会话：`refreshJwt()` 或重新登录 |
| 凭据错误 | `AUTH_FAILED` / `INVALID_CREDENTIALS` | 提示用户；不当作会话过期 |
| 校验失败 | `VALIDATION_ERROR` | 展示 `e.message`（或 `translationKey` + `messageArgs`） |
| 限流 | `RATE_LIMITED` | 用 `e.retryAfterSeconds` 倒计时 |
| 网络/5xx/超时 | `NETWORK_ERROR` / `SERVER_ERROR` / `TIMEOUT` | 仅 query 自动重试；mutation 需幂等键 |

> 一律按 `e.code` 分发，**不要**按 `e.message` 做业务分支。

---

## 八、取消、超时与租户（`TkwfCallOptions`）

```dart
final token = TkwfCancelToken();
final f = user.use<PaymentLogService>().queryLogs(
  page: 1,
  pageSize: 20,
  options: TkwfCallOptions(
    cancelToken: token,
    timeoutMs: 5000,                       // 正整数；非正 → INVALID_ARGUMENT
    tenantId: const TenantSpecific('42'),  // null/继承 → 用 host 默认；Suppress → 抑制
    idempotencyKey: 'k-1',                 // 仅客户端重试资格（不上 wire）
  ),
);
token.cancel();                            // 先取消 → CANCELLED；先超时 → TIMEOUT（均不重试）
```

```dart
// 租户作用域：Zone 内自动附 X-Tenant-Id，退出还原
await TkwfScope.runWithTenant(host, '1001', () async {
  final stores = await host.user.use<StoreService>().listStores();
});
```

优先级：调用级 `tenantId` > Zone > `tenantIdProvider` > `TkwfOptions.tenantId`。

---

## 九、RPC 事件侧信道（best-effort）

```dart
final unsubscribe = host.onEvent('order.updated', (event) {
  // event.name / event.data / event.timestamp / event.correlationId
});
// 页面/控制器销毁
unsubscribe();
```

事件随真实响应携带（GraphQL `extensions.tkwf.events`），不重放缓存；单条畸形跳过、handler 异常被隔离。关键业务仍以查询为准。

---

## 十、红线（Do & Don't）

| ✅ 应该 | ❌ 不要 |
|:--|:--|
| 页面同步取 `host.user` → `user.use<X>().method()` | `build()` 里 `await host.user` / 读 storage / 发请求 |
| 每页 `TkwfScope.of(context)` 取 Host | 每页重新 `bootstrap()` 或新建 Host |
| 错误按 `e.code`（`TkwfErrorCodes.*`）分发 | 按 `e.message` 字符串判断 |
| 生成目录 `lib/contract/` 由 codegen 写入 | 手改 `*.g.dart`、手写模型/序列化/GraphQL |
| 跨 Case 流程放 `lib/usecase/` 薄壳 | UI 里堆业务规则 |
| 后端加方法 → 导出契约 → 抽 IR → 生成 Dart | 页面里 `import 'package:http/http.dart'` |

---

## 十一、契约生成（开发者 / CI）

```shell
# 1. 共享抽取器（产物 contract.ir.json）
npx tkwf-contract extract --schema .TKWF/{域}/schema.graphql \
  --api-contract .TKWF/{域}/api-contract.json \
  --error-codes .TKWF/{域}/error-codes.json \
  --config tkwf-codegen.json --out .TKWF/{域}/contract.ir.json

# 2. Dart emitter（产物 lib/contract/*.g.dart）
dart run tkwf_dart_client:codegen --ir .TKWF/{域}/contract.ir.json --out lib/contract

# 3. 漂移门禁（CI）
dart run tkwf_dart_client:codegen --ir .TKWF/{域}/contract.ir.json --out lib/contract --check
```

新增一个 Case 无需手写客户端代码：后端加 `[GenerateController]` 方法 → 重跑上述流水线 → 页面直接 `user.use<NewService>().newMethod(...)`。

---

## 十二、已知边界

- **REST 已落地（v4.10.188 / 0.7.0）**：`RestTransport` 消费 `restOperations`（Route 占位符 / Query 声明序 / wrapper / 模块前缀 / subDomain / urlMap；无 meta 与 GET+HEAD Body 拒绝）；`TkwfOptions` 增 REST 配置（`restPathPrefix`/`restUrlMap`/`restOperations`/`restModulePrefixes`/`restPrefixDiagnostics`/`restPrefixManifestPath`/`onRestPrefixDrift`，endpoint 须 host 根）；`uploadFile(..., options: TkwfCallOptions?)` 取代旧 `cancel:` 形参。短信/票据族/聚合/OR 分组等属 P2。
- **Decimal**：DTO 字段为 `String`，`tkwfDecodeDecimal` 仅接受合法十进制字符串（number fail-loud）；过滤入参用字符串。
- **真机验证项（C-30）**：`flutter_secure_storage` 与原生通道相关行为需在设备/模拟器实测；本地单测绿色不等于真机通过。

---

## 延伸阅读

- [G07F Dart/Flutter 使用指南](https://github.com/LoongBa/TKWF.Framework/blob/master/docs/G07F-RPC-%E8%BF%9C%E7%A8%8B%E8%BF%87%E7%A8%8B%E8%B0%83%E7%94%A8-DartFlutter%E5%AE%A2%E6%88%B7%E7%AB%AF-%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md) — 完整 API 与边界
- [ArkTS / HarmonyOS 客户端最佳实践](arkts-client.md) — 同一套对齐基线的 ArkTS 实现
- [异常处理](../advanced/error-handling.md) · [源文档映射表](../agentic/source-doc-map.md)
