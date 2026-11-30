---
title: 多租户
description: TKWF 多租户架构详解：加字段（共享库行级隔离）与分库（Database-per-Tenant）双模式、租户识别与授权、跨租户作用域
---
# 多租户

TKWF 提供完整的**多租户（Multi-Tenant）SaaS 架构**支持，通过"加字段"与"分库"双模式实现租户间数据隔离，并内置租户识别、授权校验、跨租户作用域等安全机制。

> 本文面向架构与集成。设计方案见源文档 [D13](https://github.com/LoongBa/TKW.Framework/blob/master/docs/D13-%E5%A4%9A%E7%A7%9F%E6%88%B7%EF%BC%9A%E5%8A%A0%E5%AD%97%E6%AE%B5%E4%B8%8E%E5%88%86%E5%BA%93%E5%8F%8C%E6%A8%A1%E5%BC%8F%E8%AE%BE%E8%AE%A1%E6%96%B9%E6%A1%88.md)，实操见 [G13 使用指南](https://github.com/LoongBa/TKW.Framework/blob/master/docs/G13-%E5%A4%9A%E7%A7%9F%E6%88%B7%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md)。

---

## 核心问题

多租户 SaaS 架构需解决三个核心问题：

| 问题 | 影响 | 方案 |
|------|------|------|
| **租户识别** | 系统如何知道当前请求属于哪个租户 | `ITenantContext` + `IContextExtractor` + `IAmbientContext` |
| **数据隔离** | 租户间数据如何隔离 | 双模式：加字段（行级）/ 分库（数据库级） |
| **租户授权** | 已认证用户是否被允许访问该租户 | `ITenantAuthorization` + 框架级授权门 |

## 双模式隔离

| 模式 | 隔离级别 | 适用场景 | 启用方式 |
|------|---------|---------|---------|
| **加字段**（共享库） | 行级（`TenantId` 列） | 租户量大但单租户数据量小、单库运维 | 注册 `TenantGlobalQueryFilter` + 写路径自动赋值 |
| **分库**（Database-per-Tenant） | 数据库级 | 租户数据量大、隔离要求高 | `cfg.UseTenantDatabaseIsolation()` |
| **混合** | 数据库 + 行级 | 平台表（共享库）+ 租户表（租户库） | 两者都启用 |

两种模式都是框架的一等公民，通过"注册行为"选型，且**可正交组合**（`IEntityTenant` 声明"此表按租户行级隔离"，与"表在哪个库"无关）。

### 选型决策树

```
需要租户间数据隔离吗？
├─ 否 → 不配置多租户（默认单库直连）
└─ 是 → 租户数据量大 / 合规要求物理隔离？
         ├─ 是 → 分库模式（§分库模式）
         └─ 否 → 加字段模式（§加字段模式）
                  └─ 还有平台级共享表（租户目录/字典）？
                            ├─ 是 → 混合模式（§混合模式）
                            └─ 否 → 纯加字段即可
```

## 租户识别与授权

### 提取链路

```
HTTP 请求
  → ContextExtractionMiddleware 阶段 1：提取器（TenantIdContextExtractor + 其他）
  → 框架级授权门：含 TenantId 键 → ITenantAuthorization.IsAllowed → 不通过抛异常
  → IAmbientContext.Set(TenantContextKeys.TenantId, tenantId)
  → ContextExtractionMiddleware 阶段 2：会话解析
  → Scoped ITenantContext / IFreeSql / DbContext 按租户解析
```

### `ITenantContext`

```csharp
public interface ITenantContext
{
    long? TenantId { get; }           // 当前请求租户；未识别/无租户（SystemActor/后台）为 null
    bool IsTenantResolved { get; }    // 是否已显式解析（区分"确无租户"与"未配置"）
}
```

### 内置提取器 `TenantIdContextExtractor`

来源优先级（权威降序）：**登录态（`AuthInfo`，最权威不可覆盖）→ 路径段（`{tenantId}`）→ 查询参数 → 请求头 `X-Tenant-Id`（最弱，仅作降级来源）**。

### 授权校验 `ITenantAuthorization`

- 识别回答"请求声称哪个租户"；**授权**回答"该已认证用户是否被允许访问该租户"。
- 默认实现 `AllowAuthenticatedToOwnTenantAuthorization`：从 `AuthInfo` 解析当前登录租户（单租户保守默认），校验提取到的租户 == 登录租户。
- 多租户用户 → 业务替换实现（查询用户-租户关联表）。
- SystemActor：恒返回 true。

> **双层授权门**：内置提取器内校验一次 + `ContextExtractionMiddleware` 框架级门再校验一次，确保自定义提取器也无法绕过。

## 租户确定场景：身份租户（A）与目标租户（B）

> **什么是"租户确定场景"？** 上文讲了"数据如何隔离"（加字段/分库）。本节回答另一个问题："**租户 ID 从哪来**"——每次请求，系统怎么知道当前是哪个租户？
>
> 框架支持两种一等公民场景，区别在于"租户 ID 的来源"：

**场景 A（身份租户）**：用户登录后租户就固定了——"你是哪个公司的员工"在登录时确定，之后所有操作都在你公司名下。典型如企业 SaaS。

**场景 B（目标租户）**：同一个用户可以访问不同租户的数据——"你打开了哪个商户的页面"每次请求都变。典型如平台运营方管理多个商户。

| | **场景 A：身份租户** | **场景 B：目标租户** |
|---|---|---|
|---|---|---|
| **语义** | 登录后租户固定，租户是**用户身份属性** | 租户是**请求目标属性**，每请求可能指向不同租户 |
| **典型例子** | 企业 SaaS：员工登录后归属固定租户 | 前端用户访问不同商户页面，按目标切换 |
| **登录态承载** | 单一租户 ID（`ITenantScopedUser`） | 可访问租户集合（用户-租户关联表） |
| **授权实现** | 默认实现开箱即用 | 必须替换 `ITenantAuthorization`（查关联表） |
| **跨租户操作** | 少用 | 常用（SystemActor `ExecuteInTenantAsync`） |

> **设计不变量**：租户确定之后的下游行为（读过滤 / 写赋值 / 连接串解析 / 更新校验）**不区分 A/B**——两场景仅在"提取来源 + 授权实现"两处分叉。机制层不得感知场景。

### V4.9.68 双场景完善

> V4.9.65 落地了多租户基本架构。V4.9.68 针对生产场景做了 5 项安全强化：

- **授权读写分离**——之前"读和写用同一套授权"。现在拆为 `Read`/`Write` 两维度：成员只读用户可查不可改、读写成员可改。中间件授权门查 **Read**（能否进入）、写路径查 **Write**（能否写入）。
- **null-user 裁决归一**——之前授权门对"未登录用户"先行硬抛异常。现在把裁决权交给授权层——默认实现仍 fail-closed（拒绝），但业务可自定义放行匿名场景（如公开 API）。
- **租户 ID 唯一解析**——新增 `TenantIdentity` 类型，统一四处（提取器/上下文/中间件/初始化器）的租户 ID 解析逻辑，消除 `TenantId==0` 哨兵碰撞与负数注入漏洞。
- **客户端租户传播**——C# 客户端/TS 前端调用远程 API 时，自动在请求头附加 `X-Tenant-Id`（与服务端内置提取器协议闭环）。`RestClient`/`GraphQLClient` 非 null 时自动附加，无需业务手动处理。
- **更新路径租户钳制**——见下方「更新路径租户校验」章节。

## 加字段模式（共享库行级隔离）

### 实体声明

实现 `IEntityTenant` 标记接口 = 声明"此表按租户行级隔离"；不实现 = 平台表（天然不过滤）：

```csharp
public class Order : IDomainEntity, IEntityTenant
{
    public long Id { get; set; }
    public string OrderNo { get; set; } = "";
    public long TenantId { get; set; }   // IEntityTenant
}

public class TenantCatalog : IDomainEntity   // 平台表，不过滤
{
    public long Id { get; set; }
    public string TenantName { get; set; } = "";
}
```

### 注册

```csharp
// 初始化器 —— 启用加字段隔离（opt-in）
protected override IReadOnlyList<Type> GetHostContextExtractors()
    => [typeof(TenantIdContextExtractor)];   // 注册租户提取器（连带注册默认 ITenantAuthorization）

protected override void ConfigureGlobalFilters(FilterBuilder filters)
{
    filters.AddTenantFilter();   // 注册 TenantGlobalQueryFilter
}
```

### 写路径自动赋值

`DataService` 创建时，`IEntityTenant.TenantId` 自动填充当前租户：

- `TenantId == 0`（未赋值）→ 自动填充 `ITenantContext.TenantId`
- `TenantId != 0` → 不覆盖
- `TenantId == null` 且非 SystemActor → 拒绝（`DomainException`）
- `TenantId == null` 且 SystemActor → 需 `ExecuteInTenantAsync` 显式作用域

### 读路径自动过滤

`TenantGlobalQueryFilter` 自动追加 `WHERE TenantId = <当前租户>`，三调用点全覆盖（EQR / `DomainUser.Query<T>` / `QueryForUser`）。未确定租户时 fail-closed（非 SystemActor 抛异常）。

### 更新路径租户隔离

**当前机制（ADR89，v4.10.52）**：写侧租户隔离**不是**靠查询过滤器，而是 `IEntityDAC.UpdateWhereAsync` 自动注入 `TenantId` 谓词——每次条件更新自动追加 `TenantId = <当前租户>`，单语句原子执行，从根上杜绝跨租户更新命中。支持时引擎级单语句；不支持时**抛诊断不降级**。

**历史补充（V4.9.68 租户钳制，仍有效的安全层）**：更新校验后覆写入参 `TenantId` 为当前已验证租户——更新载荷中的 `TenantId` 字段**无效、不再透传**（防止"把订单改挂别的租户"的跨租户转移伪造）。此层防**字段伪造**，ADR89 谓词注入防**越权命中**，两者叠加。

> **为什么这样设计**：之前用户可以在更新载荷中携带任意 `TenantId`——比如"租户 42 的用户把自己订单改挂租户 99"——这是跨租户转移漏洞。钳制 + 谓词注入后，写入的 `TenantId` 由框架强制，消除伪造与越权可能。

**三态作用域（ADR36）**：`TenantScope{Kind: None/Specific/Suppress}` 提供显式三态控制——**无覆盖 / 显式指定 / 显式抑制**三者必须可区分，**不得用 null 双义表达**：

| 状态 | 语义 | 用途 |
|:--|:--|:--|
| `None` | 无覆盖（不声明租户，随环境/缺省解析） | 默认态；未显式指定/抑制时的缺省行为 |
| `Specific` | 显式指定租户 | `ExecuteInTenantAsync(tenantId, ...)`（仅 System 作用域，以某租户身份执行） |
| `Suppress` | 显式抑制租户 | `ExecuteWithoutTenantAsync(...)`（仅 System 作用域，无租户执行——非"None 缺省"，是显式声明"不要租户"） |

`TenantScopeManager.BeginTenantScope(long?)` 是底层入口，`ITenantScopeRestorer` 收敛为薄封装（供 Outbox/Inbox 跨租户事件恢复上下文使用）。

## 分库模式（Database-per-Tenant）

### 一行启用

```csharp
// Program.cs —— cfg lambda 中与 UseFreeSqlEntityDAC 同层
cfg.UseTenantDatabaseIsolation(o =>
{
    o.ConnectionStringTemplate = cfg.DomainConnectionStringTemplate;
});
```

内部接线自动完成：设状态 → Registrar 门控 → `AddDomain` 启动校验模板含 `{0}`（fail-fast）→ 自动注册提取器 + 默认授权。

### 连接串模板

```json
{
  "DomainOptions": {
    "ConnectionStringTemplate": "Host=localhost;Database=AppDb_{0};Username=postgres;Password=***"
  }
}
```

`{0}` 占位符运行时替换为租户标识。可 override `OnResolveTenantConnectionString` 自定义解析。

### 实例管理

`FreeSqlCache` 按**解析后连接串**缓存 `IFreeSql` 实例（`ConcurrentDictionary`），每请求一次解析 + 字典查找，微秒级。EF Core 走对等路径（`ActivatorUtilities` 按解析连接串创建 `DbContext`）。

> **注意**：分库模式当前硬编码 PostgreSQL（`DataType`），异构数据库租户暂不支持。

## 混合模式

平台表在平台库（固定连接串），租户表在租户库（模板解析）+ 行级过滤纵深防御：

```csharp
cfg.UseTenantDatabaseIsolation(o => o.ConnectionStringTemplate = cfg.DomainConnectionStringTemplate);
filters.AddTenantFilter();   // 平台表不过滤；租户表叠加行级过滤
```

## 跨租户作用域

`ExecuteInTenantAsync` / `ExecuteWithoutTenantAsync` **仅限 SystemActor**（普通用户调用抛 `UnauthorizedAccessException`）：

```csharp
// 系统作用域入口在 DomainHost 上（无同步 BeginSystemScope() 重载）
await using var sysScope = await DomainHost<TAppUserInfo>.Root!.BeginSystemScopeAsync();
{
    await user.ExecuteInTenantAsync(tenantIdA, async () =>
    {
        await orderService.CreateAsync("ORDER-001");   // 以租户 A 身份写入
    });
    await user.ExecuteInTenantAsync(tenantIdB, async () =>
    {
        await orderService.CreateAsync("ORDER-002");   // 切换到租户 B
    });
}
```

> **"读可宽、写必窄"**：SystemActor 未作用域化时读放行全租户（管理视图/报表）；**任何写操作必须显式 `ExecuteInTenantAsync` 作用于单租户**。

## 安全要点

| 威胁 | 防御 |
|------|------|
| **Tenant-hopping**（改 `X-Tenant-Id` 头读他租户） | 登录态优先级最高（不可被头覆盖）+ 双层授权校验 |
| **提权**（普通用户调 `ExecuteInTenantAsync`） | 方法首行 `IsSystemActor` 断言 |
| **跨租户更新 IDOR** | 更新路径前置重读 + `TenantId` 断言 |
| **漏标实体**（忘实现 `IEntityTenant`） | 未确定租户 fail-closed + 启动期门控校验 |
| **解析失败** | 告警 + `null` + `IsTenantResolved=false`，写路径因 null 被拒 |

## 启动期门控校验

框架启动期自动执行运行时门控校验（`IProjectMetaContext.ValidateRuntimeGates`）：

| 门控 | 触发条件 | 修复 |
|:---:|---------|------|
| 加字段无实体 | 启用隔离但无 `IEntityTenant` 实体 | 实现 `IEntityTenant` 或移除启用 |
| 实体未隔离 | 有 `IEntityTenant` 实体但未启用任何隔离 | 启用隔离或移除标记 |
| 分库模板缺 {0} | `UseTenantDatabaseIsolation()` 但模板不含 `{0}` | 设置含 `{0}` 的模板 |

## 继续阅读

- [数据层架构](data-layer-architecture.md)
- [SystemActor 体系](system-actor-explained.md)
- [数据服务与数据存取](../core-concepts/data-services.md)
- [配置参考](../advanced/configuration.md)