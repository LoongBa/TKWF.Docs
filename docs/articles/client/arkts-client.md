---
title: ArkTS / HarmonyOS 客户端最佳实践
description: tkwf-arkts-client 最佳实践：TkwfHost 生命周期、登录与会话、生成契约调用、QueryBuilder 分页、错误处理、TkwfCallOptions 与事件侧信道——以代码为主
---
# ArkTS / HarmonyOS 客户端最佳实践

> 适用：HarmonyOS 应用接入 `tkwf-arkts-client`（HAR `tkwf_sdk`），GraphQL 与 REST 运行期均已落地（v4.10.188 / `tkwf_sdk` 0.5.0）。
> 源文档：[G07G](https://github.com/LoongBa/TKWF.Framework/blob/master/docs/G07G-RPC-%E8%BF%9C%E7%A8%8B%E8%BF%87%E7%A8%8B%E8%B0%83%E7%94%A8-ArkTS%E5%AE%A2%E6%88%B7%E7%AB%AF-%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md) · [D07E](https://github.com/LoongBa/TKWF.Framework/blob/master/docs/D07E-RPC-ArkTS%E5%AE%A2%E6%88%B7%E7%AB%AFSDK%E6%9E%B6%E6%9E%84-%E8%AE%BE%E8%AE%A1%E6%96%B9%E6%A1%88.md) · D07（多端最佳实践基线）· 仓库 [`tkwf-arkts-client`](https://github.com/LoongBa/tkwf-arkts-client)
> 对齐版本：TKWF V4.10.194 · `tkwf_sdk` 0.5.0（导出 160 / REST 运行期 / Hypium 234 用例）

---

## 一、心智模型：页面只做三件事

```ts
import { TkwfHost, TkwfOptions } from 'tkwf_sdk';
import { MerchantApi } from '../contract/Index';

const host = new TkwfHost('merchant.device', options);   // 1. 应用启动时创建（EntryAbility，详见 §二）
await host.bootstrap();
const api = MerchantApi.fromHost(host);                  //    生成契约的显式聚合根

const response = await api.storeInfo.listStores({ page: 1, pageSize: 20 });
```

**不写**：HTTP 请求、GraphQL 字符串、JSON 序列化、header、错误码字面量、手写模型类——全部来自 `tkwf_sdk` 运行时与 `contract/` 9 个生成文件（只读，禁止手改）。

生成契约固定 9 文件：`enums.ets` / `models.ets` / `inputs.ets` / `operations.ets` / `services.ets` / `query_builders.ets` / `api.ets` / `manifest.ets` / `Index.ets`（唯一公共 barrel）。

---

## 二、Host 生命周期：EntryAbility 持有，页面只订阅

```ts
// 应用级（EntryAbility.onCreate 内创建并 await；或模块单例）
import { TkwfHost, TkwfOptions } from 'tkwf_sdk';
import { MerchantApi } from '../contract/Index';

const options = new TkwfOptions('https://example.test/graphql');
options.storage = new AssetSessionStorage('tkwf.sample.');
const host: TkwfHost = new TkwfHost('session', options);
await host.bootstrap();                          // 冷启动恢复一次（幂等/单飞）
const api: MerchantApi = MerchantApi.fromHost(host);
// Ability 销毁时：await host.dispose()（幂等；停心跳、关闭自建 transport）
```

> 片段为结构示意：`await` 必须位于 `EntryAbility.onCreate()` 等异步方法内（ArkTS 模块顶层不执行 await）；应用级 `host` 以 Ability 成员/模块单例暴露给页面。

```ts
// @Entry 页面：只订阅 / 只退订
import { TkwfAuthState } from 'tkwf_sdk';
import { host } from '../common/AppHost';

private unsubscribeAuth: (() => void) | null = null;

aboutToAppear(): void {
  this.unsubscribeAuth = host.onAuthStateChanged((state: TkwfAuthState) => {
    // 更新 @State 用户显示
  });
}

aboutToDisappear(): void {
  const unsubscribe = this.unsubscribeAuth;
  this.unsubscribeAuth = null;
  if (unsubscribe !== null) unsubscribe();
  // 禁止 host.dispose()：@Entry 导航即触发 aboutToDisappear，会销毁应用级 Host
}
```

- `bootstrap()` 冷启动恢复一次（幂等/单飞/可重试），只读存储、不联网 ping。
- 页面**禁止**在 `aboutToDisappear` 调 `host.dispose()`——会销毁应用级 Host 导致心跳/监听/transport 全部失效。

---

## 三、登录与会话

```ts
// 默认安全登录（useSecureLogin 默认 true）
await host.guest.loginAs('13800138000', 'secret');

// 后端未实现 requestChallenge/loginByContext 时，必须显式关闭（SDK 不静默降级）
options.useSecureLogin = false;

// 登出：远端注销 best-effort → 清本地存储 → 通知
await host.user.logout();
```

- 会话存储：生产用 `AssetSessionStorage`（Asset Store Kit，SECRET ≤1024 字节，超限 fail-loud）；`PreferencesStorage` 非加密，仅非敏感场景；`InMemoryStorage` 仅测试。
- `onAuthRequired`（`AUTH_REQUIRED`）与 `onAuthFailed`（登录失败/`INVALID_CREDENTIALS`）分离，不混同会话过期。

---

## 四、服务调用与显式调用上下文

生成服务方法签名（末参为 `TkwfCallOptions | null`）：

```ts
listStores(args: ListStoresArgs, options: TkwfCallOptions | null = null): Promise<StoreListResponseDto>
createStore(args: CreateStoreArgs, options: TkwfCallOptions | null = null): Promise<StoreInfoDto>
```

```ts
import { TkwfCancelToken } from 'tkwf_sdk';
import { CreateStoreArgs } from '../contract/Index';

const cancel = new TkwfCancelToken();
const args: CreateStoreArgs = { name: 'A', salesAmount: '10.00' };

const created = await api.storeInfo.createStore(args, {
  tenantId: 't1',                          // undefined 继承；null/空白抑制；字符串去空白发送
  cancelToken: cancel,
  timeoutMs: 15000,                        // 非正/非有限 → INVALID_ARGUMENT
  idempotencyKey: 'create-store-A-1',      // 仅客户端重试资格，不上 wire
});
```

- Args 是显式 interface：必填属性非可选，可空属性 `?: T | null`；`undefined` 省略变量，`null` 发送 JSON `null`。
- 租户三态（替代 Zone）：调用级 `tenantId` > `tenantIdProvider` > `TkwfOptions.tenantId`。
- `timeoutMs` 为单次预算（含签名/发送/重试/退避），到期 `TIMEOUT` 且永不重试。\n- 宿主便捷方法（`loginAs`/`loginByPassword`/`loginByContext`/`loginSecure`/`registerSecure`/`logout`/`ping`）自 0.4.0 起统一尾参 `TkwfCallOptions`，登录/登出/心跳的取消真实生效。

---

## 五、QueryBuilder（可查询实体 / 视图）

```ts
import { StoreRankingViewFields, StoreRankingViewSelectFields } from '../contract/Index';

const builder = api.storeRankingViewQuery()
  .where((fields: StoreRankingViewFields) => fields.id.gt(BigInt('9007199254740992')))
  .where((fields: StoreRankingViewFields) => fields.salesAmount.gte('1000.00')) // Decimal → 无引号字面量
  .orderBy((fields: StoreRankingViewFields) => fields.orderCount.desc())
  .select((fields: StoreRankingViewSelectFields) => [fields.id, fields.salesAmount])
  .page(1, 10);

const page = await builder.toPage({ tenantId: null });
```

- 字段操作符按精确类型：`Long → bigint`、`Decimal → string`、枚举 → `EnumFieldOperators`（自动 `toWire`，输出无引号标识符）。
- 游标分页：`page(n>1)` 必须有前序页游标，否则 fail-loud `INVALID_ARGUMENT`；顺序翻页用 `nextPage()` / `prevPage()`。
- 注入不支持 raw GraphQL 的 transport 即 fail-loud，不静默降级；REST 走 `TkwfTransportType.Rest`（`runtime/rest_transport.ets`，消费 manifest 的 `restOperations`，前缀漂移默认 `warn` 可配）。

---

## 六、错误处理

```ts
import { DomainClientError } from 'tkwf_sdk';

try {
  const created = await api.storeInfo.createStore(args);
} catch (e) {
  const err = e as DomainClientError;      // ArkTS：catch 内显式窄化
  switch (err.code) {
    case 'VALIDATION_ERROR':
      break;                               // 展示 err.message 或 translationKey
    case 'FORBIDDEN':
      break;                               // 隐藏入口/提示无权限
    default:
      break;                               // 按 err.code 分发，不按 message
  }
}
```

| 场景 | `code` | 建议处置 |
|:--|:--|:--|
| 会话过期/未登录 | `AUTH_REQUIRED` | SDK 清会话并通知 → 跳登录 |
| 401 会话失效 | `AUTH_EXPIRED` | JWT 会话：刷新或重新登录 |
| 凭据错误 | `INVALID_CREDENTIALS` | 提示用户，不当作过期 |
| 校验失败 | `VALIDATION_ERROR` | 展示 `message`（或 `translationKey`） |
| 限流 | `RATE_LIMITED` | `retryAfterSeconds` 倒计时；不自动重试 |

> 入参/解码失败统一为 `DomainClientError(INVALID_ARGUMENT)`（`Invalid "<field>" arguments:` / `response:`），开发期用 `err.traceId` 关联服务端日志。

---

## 七、RPC 事件侧信道（best-effort）

```ts
const unsubscribe = host.onEvent('order.updated', (event) => {
  // event.name / event.type / event.data / event.timestamp / event.triggeredBy / event.correlationId
});
// 页面销毁时
unsubscribe();
```

事件随真实响应携带（GraphQL `extensions.tkwf.events`）；`data` 缺失/null 归一为空对象 `{}`，单条畸形跳过，handler 异常被隔离（静默）。关键业务仍以查询为准。

---

## 八、红线（Do & Don't）

| ✅ 应该 | ❌ 不要 |
|:--|:--|
| `TkwfHost` 由 EntryAbility/模块单例创建、持有、销毁 | 页面私有 Host / 全局静态表 |
| 页面 `aboutToAppear` 订阅、`aboutToDisappear` 退订 | 页面 `aboutToDisappear` 调 `host.dispose()` |
| 错误按 `err.code` 分发 | 按 `err.message` 字符串判断 |
| 从 `contract/Index` 导入生成契约 | 手改生成物 / 手写模型、GraphQL、JSON |
| 对象字面量匹配生成的 `XxxArgs` / `XxxInput` interface | 用 `any` / 索引签名 / 反射拼参数 |
| 复杂流程拆 Ability/页面层薄壳 | 页面里堆业务规则 |

---

## 九、契约生成（开发者 / CI）

```shell
# tkwf-tsclient 构建后使用 tkwf-contract CLI
node ../tkwf-tsclient/dist/cli/tkwf-contract.js extract \
  --schema contracts/merchant/schema.graphql \
  --api-contract contracts/merchant/api-contract.json \
  --error-codes contracts/error-codes.json \
  --config contracts/merchant/tkwf-codegen.json --domain merchant \
  --out fixtures/merchant-contract.ir.json

node ../tkwf-tsclient/dist/cli/tkwf-contract.js emit-arkts \
  --ir fixtures/merchant-contract.ir.json \
  --out examples/merchant_app/entry/src/main/ets/contract

# 漂移门禁（逐字节）
node ../tkwf-tsclient/dist/cli/tkwf-contract.js emit-arkts \
  --ir fixtures/merchant-contract.ir.json \
  --out examples/merchant_app/entry/src/main/ets/contract --check
```

- `emit-arkts` / `emit-arkts-error-codes` 不接受 `--config`（配置已由 `extract` 写入 IR）。
- 生成物含 `GENERATED — DO NOT EDIT` 头；`--check` 拒绝缺失、字节漂移、多余 `.ets`。

---

## 十、已知边界

- **REST 已落地（v4.10.188 / 0.5.0）**：`RestTransport` 消费结构化 `restOperations`（Route 占位符 / Query 声明序 / wrapper / 模块前缀 / subDomain / urlMap；无 meta 与 GET+Body fail-loud）；**文件上传 API 尚未提供**（无 upload 边界）、外部 IdP 部分能力属 P2。
- **Decimal / Long**：`readDecimal` 仅接受合法字符串（number/bigint fail-loud，首尾空白拒绝）；`Long → bigint`；`Any/JSON` 不接受超大整数（服务端应改用字符串）。
- **真机未验证项（C-30）**：`AssetSessionStorage` 真实读写、网络错误码、PBKDF2/HMAC 真机耗时、`onDeviceTest`——本地 Previewer 单测使用 automock，绿色不等于真机通过。

---

## 延伸阅读

- [G07G ArkTS/HarmonyOS 使用指南](https://github.com/LoongBa/TKWF.Framework/blob/master/docs/G07G-RPC-%E8%BF%9C%E7%A8%8B%E8%BF%87%E7%A8%8B%E8%B0%83%E7%94%A8-ArkTS%E5%AE%A2%E6%88%B7%E7%AB%AF-%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md) — 完整 API 与边界
- [Dart / Flutter 客户端最佳实践](dart-client.md) — 同一套对齐基线的 Flutter 实现
- [异常处理](../advanced/error-handling.md) · [源文档映射表](../agentic/source-doc-map.md)
