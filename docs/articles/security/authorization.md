---
title: 授权
description: 授权：AuthorityFilter 角色授权、RequireRoleFlag 多角色逻辑、AllowAnonymousFlag 豁免
---
# 授权

TKWF 通过全局注册的泛型过滤器 `AuthorityFilterAttribute<TUserInfo>` 配合 `[RequireRoleFlag(...)]` 提供声明式方法级角色授权，角色组合逻辑支持 `Any`（任一）与 `All`（全部）。

---

## AuthorityFilter

`AuthorityFilterAttribute<TUserInfo>` 是泛型过滤器，须在领域初始化器中全局注册一次：

```csharp
// 领域初始化器（DomainHostInitializerBase<AppUserInfo> 派生类）
AddGlobalFilter(new AuthorityFilterAttribute<AppUserInfo>());
```

### 基本用法

角色要求用 `[RequireRoleFlag(...)]` 标记方法或接口：

```csharp
[RequireRoleFlag("Admin")]
public async Task<Report> GenerateReportAsync() { ... }
```

当用户不包含 `Admin` 角色时，调用被拒绝（未认证 → 401，已认证但无角色 → 禁止）。

### 多角色（OR 逻辑）

`params object[]` 构造默认 `RoleLogic.Any`——满足任一角色即可：

```csharp
[RequireRoleFlag("Admin", "Manager")]                        // 默认 Any
// 等价于
// [RequireRoleFlag(RoleLogic.Any, "Admin", "Manager")]
public async Task ApproveAsync(long id) { ... }
```

### 多角色（AND 逻辑）

`RoleLogic.All` 要求同时满足全部角色：

```csharp
[RequireRoleFlag(RoleLogic.All, "Admin", "Manager")]
public async Task CloseOrderAsync(long orderId) { ... }
```

## 角色逻辑与组合

`RequireRoleFlagAttribute` 提供两个构造，检查结果保存在属性 `Logic` / `Roles` 上：

| 构造 | 语义 |
|:--|:--|
| `RequireRoleFlagAttribute(params object[] roles)` | 默认 `RoleLogic.Any`，满足任一角色即可 |
| `RequireRoleFlagAttribute(RoleLogic logic, params object[] roles)` | 显式指定 `Any` / `All` |

`RoleLogic` 枚举只有 `Any`（OR）与 `All`（AND）两个值。特性标记支持 `AllowMultiple`——可叠加多组角色标记（任一组满足即通过）；角色参数可传字符串或枚举，内部统一为 `string[]`（空值/重复项自动过滤）。

多个方法共享同一角色组合时，用常量集中声明角色名：

```csharp
public static class AppRoles
{
    public const string Admin = "Admin";
    public const string Manager = "Manager";
}

[RequireRoleFlag(RoleLogic.All, AppRoles.Admin, AppRoles.Manager)]
public async Task ApproveOrderAsync(long orderId) { ... }

// 多组标记叠加（满足任一组即可）
[RequireRoleFlag(AppRoles.Admin)]
[RequireRoleFlag(RoleLogic.All, "Finance", "Audit")]
public async Task ExportReportAsync() { ... }
```

## 在 Controller 中使用

```csharp
// 路径 A：契约先行
public class AuthController<TUserInfo> : ControllerBase<TUserInfo>
    where TUserInfo : IUserInfo
{
    [RequireRoleFlag("Admin")]
    public async Task<DashboardData> GetDashboardAsync()
    {
        // 只有 Admin 可以访问
    }
}

// 路径 B：标注驱动
[GenerateController]
public class AdminService(DomainUser<AppUserInfo> user)
    : DomainServiceBase<AppUserInfo>(user)
{
    [RequireRoleFlag("Admin")]
    public async Task<Log> GetSystemLogAsync() { ... }
}
```

## 最佳实践

1. **最小权限原则** — 默认不加 `[RequireRoleFlag]`，只在需要权限的方法上加
2. **角色命名规范** — 统一使用 `Admin`、`Manager`、`User`、`Guest` 等标准角色名，并集中为常量
3. **组合复用** — 多个方法共享相同角色组合时，用 `RoleLogic` + 角色常量，而非重复散写角色名
4. **测试覆盖** — 为每种角色组合（`Any` / `All`）编写单元测试

## 参考

- [认证](authentication.md)
- [AOP 管线](../core-concepts/aop-pipeline.md)
- [最佳实践](../advanced/best-practices.md)