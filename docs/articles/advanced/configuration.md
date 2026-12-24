---
title: 配置参考
description: 配置参考：ConfigWebAppDomain 配置项完整说明，cfg 强契约、上下文提取、多租户连接串
---

# 配置参考

TKWF 通过 `ConfigWebAppDomain` 方法提供统一的配置入口。

---

## 快速配置

```csharp
// 最简配置
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>()
    .UseWebSession()
    .UseApiService(opt => opt.UseGraphQL("/graphql"))
    .Build();
```

## 完整配置选项

> **配置面说明**：`cfg` 为 `DomainWebOptions`（继承 `DomainOptions`），真实属性只有 `IsDevelopment` / `ConnectionString` / `ConfigDictionary` / `Auth` / `AutoMigrateDatabase` / `WebSession` / `HttpAuth` / `UseWebExceptionMiddleware` / `DevRethrowUnknownExceptions` 等。旧文档中的 Session / Authentication / Authorization / AOP / GraphQL / REST / Web 独立选项类**均不存在**——这些概念分别由 `WebSession` / `HttpAuth` / 初始化器钩子 / `UseApiService` 承载。会话策略经 `UseWebSession(o => ...)`，GraphQL/REST 经 `UseApiService(opt => ...)`，全局过滤器经初始化器 `ConfigureGlobalFilters`，CORS 经 `RegisterServices` 闭包内的 `services.AddCors(...)`（见 [G05](https://github.com/LoongBa/TKW.Framework/blob/master/docs/G05-宿主集成与配置V2指南.md) §2.1/§7.3）。

```csharp
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>(cfg =>
{
    // ── Host / Web 强契约属性 ──
    cfg.HttpAuth.SetExcludedPathPrefixes("/scalar", "/public");
    // 框架生命线前缀（/api/auth/login, /logout, /health, /healthz, /Setup）强制追加

    cfg.UseHostContextExtraction<WebContextExtractorMiddleware>();

    // ── 会话（cfg.WebSession：WebSessionOptions）──
    cfg.WebSession.SessionKeyName = "MyAppSession";
    cfg.WebSession.ExpiredTimeSpan = TimeSpan.FromHours(8);
    cfg.WebSession.MaxAge = TimeSpan.FromHours(1);
    cfg.WebSession.HttpOnly = true;
    cfg.WebSession.AllowQuerySessionKey = false;

    // ── HTTP 认证（cfg.HttpAuth：HttpAuthenticationOptions）──
    cfg.HttpAuth.Enabled = true;

    // ── 异常处理 / 数据层 ──
    cfg.UseWebExceptionMiddleware = true;
    cfg.DevRethrowUnknownExceptions = true;
    cfg.UseFreeSqlEntityDAC(
        FreeSql.DataType.PostgreSQL,
        "Host=localhost;Port=5432;Database=mydb;Username=postgres");
})
.RegisterServices((services, cfg) =>
{
    services.AddCors(o => o.AddPolicy("ProductionPolicy", p => p
        .WithOrigins("https://app.example.com")
        .AllowAnyHeader().AllowAnyMethod().AllowCredentials()));
})
.UseWebSession()
.UseApiService(opt =>
{
    opt.UseGraphQL("/graphql");
    opt.UseRest("/api/v1");
})
.Build();
```

## cfg 强契约

Entity DAC 配置统一为 `Use*` 前缀的强契约方法：

| 方法 | 说明 |
|:-----|:-----|
| `UseEntityDAC` | 通用 Entity DAC 注册 |
| `UseNoEntityDAC` | 无 Entity DAC（纯逻辑项目） |
| `UseFreeSqlEntityDAC` | FreeSql + 连接串模板 |
| `UseMockDbEntityDAC` | 测试环境内存 Entity DAC（唯一内存 DAC） |

### UseFreeSqlEntityDAC

```csharp
// 有效重载：仅 (connectionStringTemplate) 或 (DataType, connectionStringTemplate)
// isDevelopment 不在此方法签名内——经 DomainOptions.IsDevelopment / 环境配置提供
cfg.UseFreeSqlEntityDAC(
    FreeSql.DataType.PostgreSQL,
    connectionStringTemplate: "Host={0};Port=5432;Database=db_{1};Username=postgres");
```

- **连接串模板**：配合 `OnResolveTenantConnectionString` 钩子实现多租户逐请求解析
- **`IFreeSqlCache` 缓存**：按解析后连接串缓存，多租户场景高效复用连接
- **未注册解析委托**：回退模板原样（单租户默认行为）

## 上下文提取配置

### UseHostContextExtraction

```csharp
cfg.UseHostContextExtraction<WebContextExtractorMiddleware>();
```

在表现层接线上下文提取中间件（`TMiddleware` 为中间件类型，非用户信息类型）。配合初始化器钩子 `GetHostContextExtractors()` 返回提取器类型集合。

> **门控校验**：检测到 `GetHostContextExtractors()` 返回非空但 `UseHostContextExtraction` 未调用时，
> 配置阶段抛 `DomainException` 引导接线。

### SetExcludedPathPrefixes

```csharp
cfg.HttpAuth.SetExcludedPathPrefixes("/scalar", "/public");
// 最终排除集: /scalar, /public + 5 个强制生命线前缀
// /api/auth/login, /api/auth/logout, /health, /healthz, /Setup
```

控制哪些路径跳过 HTTP 层快速认证：

- 整体替换语义：先清空默认集，再添加业务前缀
- 框架生命线前缀强制追加（不可删除）
- GraphQL 路由由 `UseApiService()` 阶段自动追加

## 配置项速查表

| 配置节点 | 属性 / 方法 | 说明 |
|:---------|:------------|:-----|
| **DomainOptions** | `IsDevelopment` | 开发环境（DEBUG 编译配置或配置绑定） |
| | `ConnectionString` / `ConfigDictionary` | 连接串 / 配置字典 |
| | `Auth` | 认证选项 |
| | `AutoMigrateDatabase` | 表结构同步门控：生产放行开关，默认 `false`（表结构由 DBA/CI 管理）；`true` 时仅 ORM 适配包声明生产安全的策略（如 EF Core Migrations）才执行 |
| **WebSession** | `SessionKeyName` | 会话键名 / Cookie 名，默认 `TKW_SessionKey` |
| | `ExpiredTimeSpan` / `MaxAge` | 会话有效期 / Cookie 有效期 |
| | `HeaderName` / `QueryName` / `FormName` | 会话键来源参数名 |
| | `AllowQuerySessionKey` / `AllowFormSessionKey` | Query/Form 来源开关，默认 `false` |
| **HttpAuth** | `SetExcludedPathPrefixes(...)` | 整体替换排除路径前缀（框架生命线前缀强制追加） |
| | `Enabled` / `ExcludedPathPrefixes` | 是否启用 HTTP 层认证 / 当前排除前缀集 |
| **DomainWebOptions** | `UseHostContextExtraction<TMiddleware>()` | 上下文提取中间件（传中间件类型） |
| | `UseWebExceptionMiddleware` / `DevRethrowUnknownExceptions` | 异常边界 / 开发期未知异常分流 |
| **链上（UseApiService）** | `opt.UseGraphQL("/graphql")` / `opt.UseRest("/api")` | GraphQL / REST 端点与路由前缀 |
| **链上（UseWebSession）** | `o.SessionKeyName` / `o.ExpiredTimeSpan` 等 | 会话策略（亦可经 `cfg.WebSession` 设置） |
| **Data** | `UseFreeSqlEntityDAC(dataType, template)` | FreeSql + 连接串模板（仅两个重载） |
| | `ConnectionStringTemplate` | 连接串模板（含 `{0}` 占位，分库模式租户替换） |

## 环境配置

支持通过 `appsettings.json` 的 `DomainOptions` 节配置（`ConfigWebAppDomain<...>("DomainOptions", cfg => ...)` 绑定）：

```json
{
  "DomainOptions": {
    "IsDevelopment": true,
    "ConnectionString": "Host=localhost;Port=5432;Database=mydb;Username=postgres",
    "AutoMigrateDatabase": false,
    "WebSession": {
      "SessionKeyName": "MyAppSession",
      "ExpiredTimeSpan": "08:00:00",
      "AllowQuerySessionKey": false
    },
    "HttpAuth": {
      "Enabled": true
    }
  }
}
```

## 参考

- [Web 集成](../integration/web.md)
- [AOP 管线](../core-concepts/aop-pipeline.md)
- [数据层架构](../explanation/data-layer-architecture.md)
- [最佳实践](best-practices.md)