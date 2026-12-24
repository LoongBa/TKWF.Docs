---
title: REST 传输
description: REST 传输：基于 Minimal API 的 REST 端点配置与使用，含 ?fields 投影
---
# REST 传输

基于 ASP.NET Minimal API，TKWF 自动为所有 Controller 生成 REST 端点。

---

## 启用 REST

```csharp
// 脚手架四阶段链：REST 经 UseApiService 的 UseRest 节启用（非独立 UseRestApiService）
var app = builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer, DomainWebOptions>(
        "DomainOptions", cfg => { })
    .UseWebSession(o => { })
    .UseApiService(opt =>
    {
        opt.UseGraphQL("/graphql");
        opt.UseRest("/api");          // ← 自动注册 REST 端点（Minimal API）
    })
    .Build(...);
```

## 自动生成的端点

### 标注驱动模式

```csharp
[GenerateController]
public class TodoService(DomainUser<AppUserInfo> user)
    : DomainServiceBase<AppUserInfo>(user)
{
    public async Task<List<Todo>> GetTodosAsync()
    {
        // 经 SG1 生成的 DataService（框架无 Repository 构件）
        return await User.Use<TodoDataService>().SelectAsync(e => true);
    }

    public async Task<Todo> CreateTodoAsync(string title, string content)
    {
        // ...
    }
}
```

自动生成（SG2a 产出 REST 端点）：

```http
GET  /api/todo/getTodos
POST /api/todo/createTodo  {"title": "...", "content": "..."}
```

### 契约先行模式

手写 Controller（A 路径，继承 `DomainControllerBase<TUserInfo>`）同样自动注册：

```csharp
public class TodoController : DomainControllerBase<AppUserInfo>, ITodoController
{
    public TodoController(DomainUser<AppUserInfo> user) : base(user) { }
    public async Task<List<Todo>> GetTodosAsync() { ... }
}
```

## 路由约定

| 方法签名 | HTTP 方法 | 路由 |
|:---------|:----------|:-----|
| `GetTodosAsync()` | GET | `/api/{controller}/getTodos` |
| `CreateTodoAsync(input)` | POST | `/api/{controller}/createTodo` |
| `UpdateTodoAsync(id, input)` | PUT | `/api/{controller}/updateTodo` |
| `DeleteTodoAsync(id)` | DELETE | `/api/{controller}/deleteTodo` |

### 两级路由前缀（用户裁定）

REST 路由前缀分**两级**，各级**显式空串**有独立语义：

| 级别 | 来源 | 空串语义 |
|:--|:--|:--|
| **第一级 base** | `TKWF:Api:RestBasePath`（默认 `/api`）；`ApiServiceOptions.UseRestWithoutBasePath()` 入口 | **显式 `""` → 跳过第一级**（而非回退 `/api`） |
| **第二级 模块** | 扩展 `[ExtensionModule("key", "default-prefix")]` 的 `DefaultPrefix`，可经 `TKWF:Api:Modules:{Key}:Prefix` 覆盖 | **显式 `""` → 清除模块前缀** |

> **注意**：`UseApiService`（默认路径）与 `UseRestWithoutBasePath`（无 base 路径）两条路径需**独立对齐两步**——改动前缀语义时两条路径都要验证。

> **声明式端点（F13）**：扩展 REST 端点经 `IWebExtension.DeclareEndpoints(registry)` + `registry.MapGenerated<TFacade>()` 生成化声明（DTO 首参 body 绑定 + 类型化异常 ErrorCode 映射），不再手写 minimal API；注册表是全仓唯一端点登记通道（详见 [扩展机制使用](../explanation/extensions/usage.md) §Web 扩展装配）。

### 请求体与动词约束（V4.10.188，ADR165）

- **GET 不得携带请求体参数**：REST 动词为 `GET` 且存在复杂参数（单复杂 DTO 或多复杂参数）时，SG2 报编译期 **Error `TKWF_SG2a_REST002`** 并 **fail-closed 跳过该端点的 REST 发射**（GraphQL 照常生成，`ApiMetadata` 不写 `RestMethod`，不向客户端承诺 REST）。处置三选一：改 `[ApiExpose(RestMethod = "POST")]` / 只走 GraphQL（`ExposeRest = false`）/ 把 body 参数移出。客户端运行期另有 GET/HEAD + 非空 body 的统一守卫（四端一致）。
- **多复杂参数 → 包装 DTO 一等**：POST 多复杂参数生成 `{Method}Request` record（属性 `ToPascalCase(param)`，顺序=参数声明序；`CancellationToken`/`IDomainUserAccessor` 不进入 record），元数据 `ParameterBindings` 标 `IsBodyWrapper=true`；C#/TS/Dart/ArkTS 四端按 `{wireName: value}` 生成包装 body（缺省显式 `null`）。
- **扩展端点（SG1b B4）**：GET + 复杂参数同样 `TKWF_SG2a_REST002`；非 GET 多复杂参数报 `TKWF_SG1b_CTRL010`（均 Error + 跳过发射）；单复杂 POST 正常。
- **路由清单与前缀漂移诊断**：服务端提供匿名只读 `GET {host root}/_tk/rest-routing` 路由清单（配置节 `TKWF:Api:RoutingManifest`），`RestApiPathResolver` 为前缀三态单源；各端客户端可据此做前缀漂移诊断（默认 `warn`）。

## 参考

- [GraphQL 传输](graphql.md)
- [RPC 传输](rpc.md)
- [代码生成管线](../core-concepts/code-generation.md)