---
title: FreeSql ORM 适配
description: FreeSql ORM 适配：数据层配置与使用
---
# FreeSql ORM 适配

`TKWF.Domain.FreeSql` 提供 FreeSql 作为 TKWF 框架的数据层实现。

---

## 安装

```shell
dotnet add package TKWF.Domain.FreeSql
```

## 配置

```csharp
// Program.cs
builder.ConfigWebAppDomain<AppUserInfo, AppDomainInitializer>(cfg =>
{
    // 有效重载仅 (connectionStringTemplate) 或 (FreeSql.DataType, connectionStringTemplate)
    cfg.UseFreeSqlEntityDAC(
        FreeSql.DataType.SqlServer,
        "Data Source=localhost;Database=tkf;...");
});

// 表结构同步由 DomainOptions.AutoMigrateDatabase / 启动期 SyncTables 门控，不是本重载的参数。
```

## 支持的数据库

| 数据库 | `FreeSql.DataType` |
|:-------|:------------------|
| SQL Server | `FreeSql.DataType.SqlServer` |
| PostgreSQL | `FreeSql.DataType.PostgreSQL` |
| MySQL | `FreeSql.DataType.MySql` |
| SQLite | `FreeSql.DataType.Sqlite` |
| Oracle | `FreeSql.DataType.Oracle` |

## 仓储模式

```csharp
[GenerateController]
public class TodoService(DomainUser<AppUserInfo> user)
    : DomainServiceBase<AppUserInfo>(user)
{
    // 框架无 Repository 构件——数据访问统一经 SG 生成的 DataService（User.Use<T>()）
    public async Task<List<Todo>> GetTodosAsync()
    {
        return await User.Use<TodoDataService>().SelectAsync(
            t => t.UserId == User.UserId,
            orderBy: q => q.OrderByDescending(t => t.CreatedAt));
    }
}
```

## 事务支持

配合 `[Transactional]` 实现自动事务管理：

```csharp
[Transactional]
public async Task TransferAsync(long fromId, long toId, decimal amount)
{
    // 任一失败自动回滚；框架无 Repository 构件——经 SG 生成的 DataService 公开 API 读写
    var accounts = User.Use<AccountDataService>();
    var fromBalance = (await accounts.SelectAsync(a => a.Id == fromId)).First().Balance;
    var toBalance = (await accounts.SelectAsync(a => a.Id == toId)).First().Balance;
    await accounts.UpdateAsync(fromId, new AccountUpdateDto { Balance = fromBalance - amount });
    await accounts.UpdateAsync(toId, new AccountUpdateDto { Balance = toBalance + amount });
}
```

## 参考

- [AOP 管线](../core-concepts/aop-pipeline.md)
- [Web 集成](web.md)
- [配置参考](../advanced/configuration.md)