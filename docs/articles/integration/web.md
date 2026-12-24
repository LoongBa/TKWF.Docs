---
title: Web 集成
description: Web 集成：ContextExtractionMiddleware 两阶段管线、SetExcludedPathPrefixes 生命线防护、UseHostContextExtraction 上下文提取
---

# Web 集成

`TKWF.Domain.Web` 提供中间件管线、HttpContext 适配等 Web 环境集成。

---

## 安装

```shell
dotnet add package TKWF.Domain.Web
```

## 基础配置

```csharp
// Program.cs
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>()
    .UseWebSession()
    .UseApiService(opt => opt.UseGraphQL("/graphql"))  // 或 opt.UseRest("/api")
    .Build();
```

## 中间件管线

`ContextExtractionMiddleware` 采用**两阶段架构**解决上下文提取与会话解析的时序耦合。整体 Web 管道为**四阶段**：

```
HTTP Request
    ↓
① CorrelationIdMiddleware（最前，端到端关联 ID 传播）
    ↓
② ContextExtractionMiddleware（两阶段）
    ├── 阶段 1：上下文提取
    │     ├── 提取请求上下文（路径/查询参数/Header）
    │     ├── 写入 IAmbientContext（Scoped，实时读写）
    │     └── 每个提取器（IContextExtractor）独立处理
    └── 阶段 2：会话解析（可选，同一中间件内顺序执行）
          ├── 从 IAmbientContext 读取 SessionKey（提取器产出）
          ├── 回退请求解析（Header > Cookie > Query > Form）
          ├── 验证 Token → 绑定 DomainUser
          └── 注入 HttpContext.Items
    ↓
③ [BeforeAuthentication 桶]（ContextExtraction 之后、HttpAuthentication 之前）
    └── JwtAuthentication 等扩展中间件（IWebExtension.MiddlewareAnchor 挂载点）
    ↓
④ HttpAuthenticationMiddleware（排除路径快速放过）→ WebExceptionMiddleware（ProblemDetails）
    ↓
AOP 边界 → Controller / Service 执行
    ↓
HTTP Response
```

**HttpAuthentication 锚点（ADR108）**：`HttpAuthenticationMiddleware` 挂在 **`UseRouting` 之后、`UseEndpoints` 之前**——仅 `UseAspNetCoreRouting` 路径排空该桶；`UseCustomRouting` 宿主不挂载。扩展端点经 `IAllowAnonymous` 元数据声明匿名即放行（消费方零配置）。

**DevPage 自动注册（ADR111）**：`UseWebExceptionMiddleware` 且 `Development` 环境下，框架在管道头（CORS 之后、WebExceptionMiddleware 之前）**自动挂载** `UseDeveloperExceptionPage()`——消费方**不要**手动挂（双实例会截走 DomainException 破坏契约映射）。未知异常分流由 `DomainWebOptions.DevRethrowUnknownExceptions`（默认 `true`）控制：Development 下记录日志后 rethrow，交 DevPage 展示。

### 当前管线形态

| 关注点 | 现行行为 |
|:-------|:---------|
| 会话解析 | 功能并入 `ContextExtractionMiddleware` 阶段 2 |
| 上下文提取注册 | 初始化器钩子 `GetHostContextExtractors()` 统一注册 |
| 提取/会话时序 | 单中间件两阶段顺序执行 |
| 非 Web 宿主 | `NullAmbientContext` 单例兜底 |

## 上下文提取（Context Extraction）

### 声明提取器

在初始化器中覆写 `GetHostContextExtractors()` 返回提取器类型：

```csharp
public class AppDomainInitializer : DomainHostInitializerBase<AppUserInfo>
{
    protected override IReadOnlyList<Type> GetHostContextExtractors()
        => [typeof(MerchantIdExtractor), typeof(TenantHeaderExtractor)];
}
```

基类自动将提取器注册为 `IContextExtractor` 服务。

### 接线中间件

在表现层 `Program.cs` 调用 `UseHostContextExtraction<T>()`：

```csharp
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>(cfg =>
{
    cfg.UseHostContextExtraction<WebContextExtractorMiddleware>();
});
```

> **门控机制**：配置阶段自动校验——检测到提取器但宿主未接线中间件时，在 `AddDomain` 末抛 `DomainException` 引导接线。仅 Web 宿主校验，Console/Test 不参与。

### IAmbientContext

`IAmbientContext` 提供请求级别的上下文存取：

```csharp
// 写入（提取器内）
context.Set("TenantId", "tenant_abc");

// 读取（Service/DataService 内）
var tenantId = ambient.Get<string>("TenantId");
```

- **Web 宿主**：`ScopedHttpContextAmbientContext` 惰性包装器，每次读写实时重读 `HttpContext.Items`。中间件之前被解析也能看到中间件后续写入。
- **非 Web 宿主**：`NullAmbientContext` 单例，所有操作无副作用。

## 排除路径前缀（SetExcludedPathPrefixes）

`SetExcludedPathPrefixes` 控制哪些路径跳过 HTTP 层快速认证：

```csharp
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>(cfg =>
{
    cfg.HttpAuth.SetExcludedPathPrefixes("/scalar", "/public");
    // 最终排除集：/scalar, /public + 5 个框架生命线前缀（强制追加）
    // /api/auth/login, /api/auth/logout, /health, /healthz, /Setup
});
```

框架生命线前缀**强制追加**，不可被 `SetExcludedPathPrefixes` 删除，防止 `/Setup` 初始化死锁。GraphQL 路由由 `UseApiService()` 阶段自动追加。

> **双层防御**：排除路径只跳过 HTTP 层快速认证。到达 Controller 的请求仍由 AOP 层 `AuthorityFilterAttribute` 在 `HttpAuthCheckPerformed=false` 时重新检查。

## 多租户连接串解析

在初始化器中覆写 `OnResolveTenantConnectionString` 钩子实现多租户支持：

```csharp
protected override string OnResolveTenantConnectionString(
    string template, IAmbientContext context)
{
    var tenantId = context.Get<string>("TenantId");
    var builder = new NpgsqlConnectionStringBuilder(template)
    {
        Database = $"db_{tenantId}"
    };
    return builder.ConnectionString;
}
```

配合 `UseFreeSqlEntityDAC` 使用：

```csharp
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>(cfg =>
{
    cfg.UseFreeSqlEntityDAC(
        FreeSql.DataType.PostgreSQL,
        "Host=localhost;Port=5432;Database={0};Username=postgres");
});
```

连接串模板 + 逐请求解析 → `IFreeSqlCache` 按解析后连接串缓存。未注册解析委托时回退模板原样（单租户默认行为）。

## 配置选项

不存在 `WebOptions` 类型，也没有 `cfg.Web` / `CorsOrigins` / `RoutePrefix` 属性。真实配置面：`cfg.HttpAuth`（认证排除路径）、`cfg.UseHostContextExtraction<TMiddleware>()`（上下文提取）、`UseApiService(opt => ...)`（GraphQL/REST 路由与前缀）；CORS 在 `.RegisterServices(...)` 闭包内经 `services.AddCors(...)` 配置（见 [G05](https://github.com/LoongBa/TKW.Framework/blob/master/docs/G05-宿主集成与配置V2指南.md) §2.1）。

```csharp
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>(cfg =>
{
    cfg.HttpAuth.SetExcludedPathPrefixes("/scalar", "/public");
    cfg.UseHostContextExtraction<WebContextExtractorMiddleware>();
    cfg.UseFreeSqlEntityDAC(FreeSql.DataType.PostgreSQL, "...");
});

builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>()
    .UseWebSession()
    .UseApiService(opt =>
    {
        opt.UseGraphQL("/graphql");
        opt.UseRest("/api/v1");   // REST 路由前缀在此指定
    })
    .Build();
```

## 初始化器钩子速查

> **历史口径（V4.9.21）**：当时将初始化器钩子收敛为 **9 个**（见下表）。当前版本已演进为 **≥18 个**，权威清单见 [D04 — 领域初始化器设计：模板方法体系与内置能力](https://github.com/LoongBa/TKW.Framework/blob/master/docs/D04-领域初始化器设计-模板方法体系与内置能力.md) §2（含 `ConfigureGlobalFilters`、`OnValidateRuntimeGatesAsync`、`ConfigureExtensions`、`InitializeExtensionsAsync`、`OnAfterBootstrapAsync` 等后续新增钩子）。

**V4.9.21 历史 9 钩子表**：

| 钩子 | 用途 |
|:-----|:------|
| `OnPreInitialize` | 最早执行，配置阶段 |
| `OnRegisterInfrastructureServices` | 注册基础设施服务（抽象） |
| `OnRegisterDomainServices` | 注册领域服务（抽象） |
| `OnResolveTenantConnectionString` | **新增**：多租户连接串解析 |
| `GetHostContextExtractors` | **新增**：返回上下文提取器类型集合 |
| `OnEnsureSystemReadyAsync` | 签名升级：`(sp, syncedTables, syncedViews)` |
| `ConfigRateLimiting` | 限流配置 |
| `GetGlobalFilters` | 全局 Filter 返回 |
| `OnServiceProviderBuilt` | 容器构建完成，最后执行 |

### 表结构同步门控（V4.9.61+，ADR30）

> **这是什么？** 框架启动时自动创建/更新数据库表结构（FreeSql `SyncStructure` / EF Core `MigrateAsync`），确保表与实体定义一致。V4.9.61 重构了这个流程的触发逻辑和门控策略。

V4.9.61 将 `SyncTables` 从 `protected` opt-in（派生类需显式调用）改为**固定流程**——由基类在 `ServiceProviderBuiltCallbackAsync` 中自动调用（`OnServiceProviderBuilt → SyncTables → SyncViewsAsync`，保证表先于视图创建）。门控分层：

| 环境 | 行为 |
|:-----|:-----|
| **开发** | 总放行（表结构自动同步，开发者无需手动建表） |
| **生产** | 仅 `AutoMigrateDatabase=true` 放行；否则表结构由 DBA/CI 管理 |
| 未注册 `ITableStructureSynchronizer` | `LogWarning` 而非静默跳过（防配置遗漏） |

> **`AutoMigrateDatabase` 语义（V4.9.61 转正）**：此前此配置项是"僵尸"（写了但无效果）。V4.9.61 正式转正为**生产环境放行开关**。开发期无视此开关（总是放行）；生产期默认 `false`（推荐——表结构应由 DBA/CI 管理），设 `true` 时仅 ORM 适配包声明生产安全的策略（如 EF Core Migrations）才执行。

## 错误处理

Web 集成内置全局异常处理中间件，自动将领域异常映射为 HTTP 状态码：

| 异常/错误码 | HTTP 状态码 |
|:---------|:------------|
| `InvalidCredentials` | 401 Unauthorized |
| `UnauthorizedAccessException`（GraphQL 侧） | 403 Forbidden |
| `EntityNotFound` | 404 Not Found |
| `EntityDuplicated` | 409 Conflict |
| `RateLimited` | 429 Too Many Requests |
| `UpstreamService` | 502 Bad Gateway |
| `ServiceNotConfigured` | 503 Service Unavailable |
| 其他 `DomainException` | 400 Bad Request（REST）/ `DOMAIN_ERROR` |

> **注**：`ForbiddenAccessException`/`ValidationException`/`BusinessException`/`ConcurrencyException` 等类型**不存在**于框架——异常统一继承 `DomainException` 并按 `ErrorCode` 映射（错误码全集见 `DomainException.ErrorCodes`，传输层映射唯一事实源；响应形状为 RFC 9457 ProblemDetails，详见 [异常处理](../advanced/error-handling.md)）。

## 参考

- [Session 管理](../security/session.md)
- [GraphQL 传输](../transport/graphql.md)
- [REST 传输](../transport/rest-minimal-api.md)
- [配置参考](../advanced/configuration.md)
- [数据层架构](../explanation/data-layer-architecture.md)