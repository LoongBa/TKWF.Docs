---
title: 源文档映射表
description: TKWF 源文档 D/G/AC/AE-Kit 系列与公开文章的完整映射表
---
# 源文档映射表

> 本文档建立 TKWF 源文档（`_TKWF/docs/`）与公开文档站文章的对应关系，
> 便于 Agent 与贡献者定位权威来源。
> 源文档体系以 **tag v4.10.194 内** `_TKWF/docs/00-文档体系说明.md` 为准（**v4.41**：D 系列已登记 D07 最佳实践基线 / D07D / D07E / D26A–D / D07M 等，G 系列已登记 G07F / G07G，子目录含 `Arkts/` 与 `Dart/`；`D07-三层SG` 与 `D07-多端基线` 共用前缀已在体系表注记），D 系列全量一致性审核收官（v4.10.114，50 份）+ G 系列全量一致性审核收官（v4.10.117，26 份）。注：v4.41 头部诊断码计数（135/126）为 post-182 时点值，现行计数以 D18A 与 `Guard.cs` 实测为准（138/129，见下表 D18A 行）。
> 扩展独立仓库（V4.9.80 起）：扩展代码/指南在公开仓库 [`TKWF.Extensions`](https://github.com/LoongBa/TKWF.Extensions)，扩展模块文档（开发方案/ADR/总览）留在主框架 `03_扩展模块/`（私有）。

---

## 介绍与现状（Introduce 系列）

> 定位：回答「这个框架现在有什么、能用吗、验证过吗」——与 D 系列（怎么设计）、G 系列（怎么用）互补，面向新会话 Agent 与消费方选型。

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `Introduce01-TKWF框架能力现状基线-Capability-Baseline.md` | — | 框架能力现状基线（v4.10.115，2026-11-07）：17 能力域矩阵（实施状态 ✅生产可用/⚠️部分/🚧未落地/❌设计有实施无 × 测试验证 × 消费方可达性 × 已知边界）+ 22 测试项目覆盖矩阵（含已知零覆盖）+ 实施状态判定标准（代码存在+测试覆盖+消费方可达三件套）+ 已知边界与设计取舍 + 维护规则（v4.10.116 快照刷新） |

## 核心概念

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D00-TKWF.Domain-领域自治框架-V4-白皮书.md` | [框架概览](../intro.md) | 领域自治核心设计、六大工程原则（含 SystemActor 系统角色） |
| `D00-TKWF.Domain-领域自治框架-V4-设计方案.md` | [框架概览](../intro.md) | 架构决策（Autofac 弃用、装饰器模式、AsyncLocal、宿主适配器） |
| `D01-Domain运行时上下文.md` | [DomainUser 详解](../core-concepts/domain-user.md) | 初始化生命周期 + DomainUser + 会话管理 + 客户端认证架构（合并 D01/D02-核心/D03）。v2.4（2026-10）补会话 JSON 序列化与 `$type` 多态：`SessionJsonTypeRegistry` 注册表（v4.10.43/44）+ `[SessionUserType]` SG 生成 + 取消反射回退硬失败（v4.10.47）+ FrameworkJsonContext 混合解析器 |
| `D03-AOP拦截与事务与验证.md` | [AOP 管线详解](../core-concepts/aop-pipeline.md) · [全局过滤器体系](../core-concepts/filters.md) | AOP 静态拦截 + 事务横切关注 + 参数验证机制。V2.1 补充短接机制、Bag 通信、过滤器组合策略；V4.9.31 新增 ValidateParametersFilter 分层设计 |
| `D03A-缓存框架-设计方案.md` | — | 缓存策略：ContentCacheFilter AOP 方法级缓存（ICacheProvider 抽象、短接集成、缓存键设计）、HybridCache 会话后端缓存 |
| `D04-领域初始化器设计-模板方法体系与内置能力.md` | [Web 集成](../integration/web.md) | 初始化器钩子体系（V4.9.21+）。V4.9.61 ADR30：SyncTables 门控分层（固定流程 + AutoMigrateDatabase 生产放行开关） |
| `D05-宿主集成与配置V2-Web-Blazor-MAUI-Testing.md` | [配置参考](../advanced/configuration.md) | 宿主集成与 cfg 强契约 |
| `D06-领域数据服务与数据存取设计.md` | [数据层架构](../explanation/data-layer-architecture.md) | DataService 数据存取、IEntityDAC 抽象、ITransactionManager 事务管理（V4.9.52 ADR26）、多 ORM 兼容策略（BCL 标准属性 + EF Core 适配层，V4.9.54 ADR27）、简化双标注策略（V4.9.58 ADR28/29）、DatabaseProvider 方言检查（V4.9.59）；**v1.10（v4.10.187 ADR164）**：聚合扩展族迁移 ORM 中性 `TKW.Framework.Domain.Query`（`Aggregate*Async`，FreeSql/EF Core 双适配器），`FreeSqlQueryableExtensions` 类删除；EF Core 10 正式支持（主源注册修复 / SG2 生成 resolver 去 FreeSql 化 / 多 DAC 矩阵 / Npgsql env-gated） |
| `D06B-条件表达式构建器设计.md` | [条件构建器](../advanced/conditions-builder.md) | PredicateBuilderBase、Entity.Conditions 静态类、xCodeGen + SG1 双重生成 |
| `D06C-Entity映射与DB Schema-设计方案.md` | [VEntity 读写分离（CQRS）](../explanation/cqrs-read-write.md) · [VEntity 统计与聚合](../explanation/ventity-aggregate.md) | Entity 映射策略：ORM 特性体系（Table/Column/Index/Navigate）、接口标记 vs 基类继承、查询条件生成管线（三阶段 SearchGroup 提取） |
| `D06D-命名谓词预设-设计方案.md` | — | 第四层（命名成品层）：命名谓词预设 `Entity.Predicates`——`Conditions` 原子谓词之上的常用过滤组合固化；时间相关谓词须用静态方法（防 `DateTime.Today` 冻结 bug）；增强版 `PredicatePreset<TEntity>` Phase 2 延迟（V4.9.92 后新增，v4.27） |
| `D07-三层SG-原则和设计方案.md` | [代码生成管线](../core-concepts/code-generation.md) | 三层 SG 管线：SG1 元数据提取 → SG2 服务端生成 → SG3 客户端生成；ProjectMetaContext 唯一元数据源。V4.9.32 IsExposed 暴露过滤；V4.9.34 EntityFieldList 字段白名单；V4.9.35 Phase-C 实体连接 resolver（`IsGraphQLQueryable` 三侧过滤，V4.9.102 起统一为 `ExposeGraphqlQuery`）。**V4.10.87（ADR113）**：`ApiMetadata.IsExposed` 联动 Expose 标记（可映射 && 至少一条通道开启，与 SG2 端点发射条件逐项对齐）→ SG3 不再生成未暴露方法的客户端代理；**V4.10.189（ADR166）**：`ExposeGraphqlQuery`/`ExposeRestQuery` 统一默认 `false`（Entity 与 VEntity 同规则，显式 `= true` 才暴露，「可映射」判定随之为 opt-in）；**V4.10.188（ADR165）**：GET + 请求体参数编译期 `TKWF_SG2a_REST002` 阻断 |
| `D19-TKWF反射使用与AOT跟踪.md` | [SG 管线解剖](../explanation/sg-pipeline-anatomy.md) | TKWF 反射使用全景 + AOT 兼容跟踪（V4.9.88+）：反射消除与 SG 化三层原则（"SG 化 → 消灭 → 缓存兜底"）、[RequiresDynamicCode]/[RequiresUnreferencedCode] 标注清单、无法消灭的反射（JsonConverter $type 多态 / EventTypeResolver 跨程序集）。V4.10.41-44 AOT 三件套（ADR84）：JIT 为主 + 诚实标注策略 + 会话 JSON 注册表编译期闭集（ADR86，v4.10.43/44 `SessionJsonTypeRegistry` + `[SessionUserType]` SG 生成） |
| `D19A-TrimAnalyzer基线清单.md` | — | 全仓 `<EnableTrimAnalyzer>true` Release 基线产物（AOT 补充文档，V4.10.41 ADR84 落地）：IL202x/IL30xx 警告清单 + 分类处置 + 复跑流程（已产出基线 2026-10-01） |
| `D08-框架CI-CD与脚本架构.md` | — | 三仓库 CI/CD 管线、三引用模式（NuGet/DLL/Project）、MSBuild 基础设施、§九 Schema 导出管线（buildSchema.ps1） |

## 传输与客户端

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D02-多形态客户端认证架构.md` | [认证与授权](../security/authentication.md) | 客户端认证架构总览（V4.9.26 起拆分 D02A-D02D） |
| `D02A-多形态客户端认证-进程内(Console-CLI-后台-测试).md` | — | ① 进程内认证：Console/CLI/后台任务/单元测试、LoginAsUserAsync 重载、LocalSessionManager/TestSessionManager |
| `D02B-多形态客户端认证-进程内WebServer(BlazorServer-MAUI).md` | — | ② 进程内+RPC：Blazor Server/MAUI 混合、双通道认证（HTTP + 非 HTTP） |
| `D02C-多形态客户端认证-进程外Wasm(BlazorWasm).md` | — | ③ 进程外+RPC（C#）：Blazor WASM 认证组件（WasmAuthenticationStateProvider/AuthRoutes/UseWasmAuth） |
| `D02D-多形态客户端认证-进程外ts-client(React-Vue-小程序).md` | — | ③ 进程外+RPC（TS）：@tkwf/tsclient DomainHostClient（init/GetUser/GetGuest/loginSecure/registerSecure） |
| `D07A-RPC-远程过程调用-设计方案V2.md` | [RPC 传输](../transport/rpc.md) | RPC 主文档：SG 管线、IAopContract、A/B 控制器路径、DataService 方法提取规则、ExcludeMethods。V4.9.35 Phase-C 双轨并行；V4.9.40 查询架构简化（EQR 统一 + IGlobalQueryFilter） |
| `D07B-C#客户端SDK架构-设计方案.md` | [客户端 SDK](../client/api-client.md) | C# 客户端 SDK：DomainClientUser 架构、IApiClient 双协议传输层、表达式树→GraphQL 查询管线、Wasm 管道。V4.9.28 起 Use<T>() 客户端服务端统一命名 |
| `D07-多端客户端SDK最佳实践-对齐基线.md` | [客户端 SDK](../client/api-client.md) | 四端（Wasm · ts-client · Flutter/Dart · ArkTS）**最佳实践对齐基线** **v0.9**（2026-12-24）：BP-01~BP-12 落地性（应用级门面单例 + 会话恢复时机、认证默认安全/显式降级、用例调用只调生成强类型契约、事件与错误语义、重试/CallOptions、租户三态、存储安全）；G1~G32 能力状态与 P2 边界；v4.10.179 枚举过滤字面量、v4.10.180 Decimal 标量单源（四端统一 string 线形态）/AuthCrypto 能力检查、**v4.10.188 REST 全链路收口（wrapper 四端 / GET+Body 编译期阻断 / Dart·ArkTS REST 运行期 / uploadFile 统一 / 前缀漂移诊断）**后回写——四端 REST 运行期均已落地；不写 API 手册，是「应该怎么写/为什么/反例」的基线。⚠️ 与 `D07-三层SG-原则和设计方案.md` 共用 D07 前缀，`00-文档体系说明` v4.41 已注记同号 |
| `D07C-TS客户端SDK架构-设计方案.md` | — | TS 客户端 SDK（@tkwf/tsclient）：两层架构（SDK 层 vs 消费端集成层）、Tkwf 门面工厂、Transport 抽象、ServiceProxy JS Proxy 引擎、ChainablePromise。v4.10.169 起共享 IR 抽取器（`extract` → `contract.ir.json` → `emit-ts`/`emit-doc`，`--check` 逐字节漂移门禁）；v4.10.172 fixture v2；v4.10.173 统一 `TkwfCallOptions`；v4.10.174 REST IR 权威消费；v4.10.179 枚举 `EnumFieldOperators`；v4.10.180 IR `scalarWires` + `operatorFamily:"decimal"`（`Decimal→string`、fixture v5）；**v4.10.181 v2.7：TS 1.7.0 — DTO 接口 Decimal 字段（含列表）前发射 `/** @tkwf/decimal */` 精确元数据（Args 不发）、新增 `./decimal-pattern` 子路径导出 `GRAPHQL_DECIMAL_LITERAL_PATTERN`（mock zod 单源复用）、mock 消费为 `kind:"decimal"` 且删除字段名启发式**；**v4.10.185 v2.8：1.9.0 宿主便捷方法统一尾参 `TkwfCallOptions` + 错误码 17 码（含 INVALID_ARGUMENT）**；**v4.10.188 v2.9：1.10.0 — REST `IsBodyWrapper` 包装 body、`uploadFile` 对象签名（破坏性）、`rawResult` 平铺响应、前缀漂移诊断（默认 warn）** |
| `D07D-RPC-Dart客户端SDK架构-设计方案.md` | — | Dart（Flutter）客户端 SDK 架构（参照 @tkwf/tsclient）v0.17：独立仓 `tkwf-dart-client`（`packages/tkwf_dart_client` 运行时 + `packages/tkwf_dart_flutter` 适配）；GraphQL 最小切片 + **REST 运行期完整落地（v4.10.188）**（`TkwfHost`/`bootstrap`/`DomainClientUser`/`QueryBuilderBase`/生成契约）；codegen 生成强类型服务类 + `use<T>()`（无 Proxy/无反射）；v4.10.180 包 0.5.0 Decimal `double→String`；v4.10.185 包 0.6.0 宿主便捷方法 `cancel:`→`options: TkwfCallOptions`；v4.10.188 包 **0.7.0** REST 完整运行期 + `uploadFile(..., options:)` + 前缀诊断（326 测试） |
| `D07E-RPC-ArkTS客户端SDK架构-设计方案.md` | — | ArkTS（HarmonyOS）客户端 SDK 架构（参照 ts-client / D07D）v0.14：P1 已由 v4.10.170 正式化落地（`tkwf-tsclient/src/codegen/emit-arkts.ts` 9 文件 + `--check`；独立仓 `tkwf-arkts-client`，`tkwf_sdk` HAR **0.5.0** + 生成契约示例 + 7 套件）；显式 `TkwfCallOptions`（无 Zone/AsyncLocal 隐式上下文）、资产存储（Asset Store Kit）、租户三态；v4.10.180 Decimal 严格字符串 + `DecimalFieldOperators` + `AuthCrypto.canIUse`；v4.10.181 `readDecimal/encodeDecimal` 去 trim、首尾空白拒绝；v4.10.185 0.4.0 宿主便捷方法统一 `TkwfCallOptions`（登录族取消真实生效）；v4.10.188 0.5.0 REST 运行期（`TkwfTransportType.Rest` + REST 配置 / 导出 160 / Hypium 234）；真机项残留 C-30 |
| `D07M-RPC-前端客户端-ts-client-mock-设计方案.md` | — | TS 前端 mock 运行时：MockTransport 注入、内存数据库、策略化工厂、录制回放、HTTP mock server。v1.4.3：gen-seed CLI + session handlers；v1.5.0 统一 CallOptions 重声明面；v4.10.181 消费 `/** @tkwf/decimal */` 为 `MockFieldSchema.kind:"decimal"`、字段名启发式删除；**v4.10.183（mock 1.8.0 / skill 0.4.3）**：`MockDataSpec.kind` 跨语言 `"decimal"` 已发布 + `computed` + decimal 组合（C-37）；D07M 正文 v1.7.1（2026-12-23） |
| `G07A-RPC-远程过程调用-WebApi服务端使用指南.md` | — | C# 服务端：[GenerateController] 标注 Service，SG 自动生成 WebApi 端点 + V2 管道配置 |
| `G07B-RPC-远程过程调用-Wasm客户端使用指南.md` | — | Blazor Wasm 客户端：ConfigWasmClient 管道、User.Query<T> 实体查询、User.Use<IController> 调用、认证与会话管理 |
| `G07B-RPC-远程过程调用-Wasm客户端增强查询-QueryBuilder-使用指南.md` | [查询指南](../advanced/query-guide.md) | Wasm 客户端增强查询：User.Query<T> 统一查询入口（合并原 QueryApi/QueryGraphQL）。V4.9.34 EntityFieldList 默认字段；V4.9.35 Phase-C 端到端可用 + Connection 类型；V4.9.36 重命名 QueryBuilder；V4.9.40 EQR 统一（删除 InternalQueryGraphQL/OnGraphQLFiltering） |
| `G07C-RPC-远程过程调用-TS前端-ts-client-使用指南.md` | — | TS 前端 @tkwf/tsclient 客户端（独立仓库 tkwf-tsclient，V1.0.5：Tkwf 门面工厂入口，transport 注入点，移除 Call()/ChainableBuilder） |
| `G07C-RPC-远程过程调用-TS前端增强查询-QueryBuilder-使用指南.md` | — | TS 前端增强查询：QueryBuilder 链式查询（where/orderBy/select/page/toPageAsync）；v4.10.179 枚举字段 `EnumFieldOperators`（无引号枚举字面量）、v4.10.180 Decimal 字段 `DecimalFieldOperators`（十进制字符串入参、构造期校验、无引号数字字面量），操作符按 `scalarWires` 分族 |
| `G07C-ts-client-优势分析.md` | — | ts-client 优势分析：为何选择 @tkwf/tsclient 而非传统 fetch/axios/graphql-codegen |
| `G07D-RPC-远程过程调用-TS前端测试-ts-client-mock-使用指南.md` | [ts-client-mock 前端 Mock 测试](../client/ts-client-mock.md) · [如何编写 Mock 数据](../client/mock-data-authoring.md) | TS 前端 Mock 测试：@tkwf/tsclient-mock（MockTransport 注入、createMockDb、场景切换、策略化数据生成、录制回放、HTTP server、gen-seed CLI）；FilterInput 操作符以统一表 `OPERATOR_EVALUATORS` 为准（24 项，`mode`/`and`/`or` 为修饰符/组合子不计入）；**v4.10.181 起 Decimal 由生成物 `/** @tkwf/decimal */` 元数据精确识别（`kind:"decimal"`），字段名启发式已删除**；**v4.10.183（mock 1.8.0）起 `MockDataSpec` 跨语言 `kind:"decimal"` 与 `computed`+decimal 组合为现行能力**（Guide 正文仍标「基于 v1.7.1」，npm 已发 1.8.0；口径以 ADR163 + `tkwf-tsclient-mock` skill 0.4.3 + D07C v2.9 为准） |
| `G07E-RPC-远程过程调用-错误处理指南.md` | [异常处理](../advanced/error-handling.md) | 异常映射表、Middleware、Problem Details；v4.10.169/170 补 TS/Dart/ArkTS 401 与字段口径 |
| `G07F-RPC-远程过程调用-DartFlutter客户端-使用指南.md` | [Dart/Flutter 客户端最佳实践](../client/dart-client.md) | Dart/Flutter 客户端使用指南（v4.10.169 落地，最小切片 GraphQL-only；SDK 在独立仓 `tkwf-dart-client`）：页面只做「取 user → 调用例 → 用结果/处理错误」三件事，HTTP/GraphQL/JSON/模型全部来自 `lib/contract/*.g.dart`；v4.10.173 统一 `TkwfCallOptions`、v4.10.174 包 0.4.0（manifest 输出 `restOperations`）、v4.10.180 包 0.5.0（Decimal `double→String`，严格十进制字符串）、v4.10.185 包 0.6.0（宿主便捷方法 `options:`）、v4.10.188 包 **0.7.0**（REST 运行期完整落地 + `uploadFile(..., options:)` + 前缀诊断） |
| `G07G-RPC-远程过程调用-ArkTS客户端-使用指南.md` | [ArkTS/HarmonyOS 客户端最佳实践](../client/arkts-client.md) | ArkTS/HarmonyOS 客户端使用指南（v4.10.170 正式化，**v4.10.188 REST 运行期完整落地**；独立仓 `tkwf-arkts-client`，运行时 `tkwf_sdk` HAR **0.5.0**）：`TkwfHost` 由 EntryAbility 创建/持有/销毁 + `bootstrap()` 恢复本地会话一次，页面从生成契约 barrel 取显式聚合根 `Api`；调用生成服务/QueryBuilder，业务代码不拼 GraphQL/JSON；v4.10.179 枚举字面量、v4.10.180 Decimal string 线形态 + `AuthCrypto` 能力检查、v4.10.181 `readDecimal/encodeDecimal` 去 trim 且首尾空白拒绝、v4.10.185 0.4.0 宿主便捷方法统一 `TkwfCallOptions`、v4.10.188 0.5.0 REST 运行期（导出 160；无 upload API 边界） |

## 安全、限流与多租户

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D10-TKWF框架异常处理机制-设计方案.md` | [异常处理](../advanced/error-handling.md) | 全栈异常处理：`DomainException.ErrorCodes` 17 码统一（v4.10.185 增 `INVALID_ARGUMENT`）、IErrorFilter（GraphQL）/ ProblemDetails RFC 9457（REST）、5 平台处理矩阵 |
| `D10A-Wasm客户端异常处理机制-设计方案.md` | — | （D10 子方案）Blazor Wasm 客户端三层错误处理模型、DomainClientUser 事件、SendWithAuthGuardAsync |
| `D10B-ts-client异常处理机制-设计方案.md` | — | （D10 子方案）TS 前端异常处理：@tkwf/tsclient 错误映射、静态事件、重试策略 |
| `D10C-Web服务端错误处理机制-设计方案.md` | — | （D10 子方案）ASP.NET Core 服务端错误输出：DomainErrorFilter、WebExceptionMiddleware、IErrorScope |
| `D10D-限流架构-设计方案.md` | [全局过滤器体系](../core-concepts/filters.md) | 限流架构：基于官方 `System.Threading.RateLimiting`——PartitionedRateLimiter 分区限流、EnforceAsync 扩展方法、AOP 集成、429 错误码映射 |
| `D11-系统角色-SystemActor-设计方案.md` | [SystemActor 体系](../explanation/system-actor-explained.md) | 系统角色：BeginSystemScopeAsync、scope.System/scope.IsSystem、IEntityActorAuditable、[DenySystemActor]、StandaloneDomainUserAccessor（ADR 14/15/16） |
| `D13-多租户：加字段与分库双模式设计方案.md` | [多租户](../explanation/multi-tenancy.md) · [门控机制](../explanation/gates.md) | 多租户架构（v2.2）：加字段（共享库行级隔离）与分库（Database-per-Tenant）双模式、租户识别与授权（ITenantContext/ITenantAuthorization）、身份租户（A）与目标租户（B）双场景、跨租户作用域（ExecuteInTenantAsync）、运行时门控 |
| `D18-TKWF门控机制-设计方案.md` | [门控机制](../explanation/gates.md) | 门控机制设计：三级门控（1 编译时 / 2 混合 / 3 运行时热路径）、优先级原则（尽量 1、2 不得已才用 3）、GateRules 数据驱动规则集、RuntimeGateOptions 严重级别、SG1 特征门控生成、12 缺口全景、与扩展机制门控衔接。V4.10.41 缺口 #2 已实现（OutboxSenderRegistered 规则）+ #5/#9/#11 触发式候选 |
| `D18A-TKWF诊断码总表.md` | — | TKWF 诊断码总表（以 Guard.cs 实测为准：**截至 v4.10.194：138 属性** = 64E/62W/12I，SG 去重 **129** 子 ID；计数由 `DocCounts_HeaderAndGroupRows_MatchGuard` 门禁强绑定 Guard.cs 实测）：D18/ADR47/50 各诊断码汇总（`VIEW003`/`DI001`/`DI002`/`DI003`/`TKWF0034` 双级别）+ CTRB001-003 贡献者诊断（V4.10.32 已实施）+ v4.10.33 错误码收拢刷新（`TKWF_SG1a_ERR_002`/`TKWF_SG2a_MULTI_DS`）+ Guard.cs 双向漂移门禁 + v4.10.34 登记 `TKWF_I18N_001`（i18n 键集一致性门禁）+ v4.10.44 登记 `TKWF_SG1a_SESS001-004`（会话 JSON 注册表 SG 生成诊断）+ v4.10.45 新增 `TKWF_SG1b_WEBEXT_001`（Web 装配钩子领域自治边界门控）+ v4.10.66 新增 TABLE 门控族 `TKWF_SG1a_TABLE001-004`（表名别名机制 ADR100）+ v4.10.73 新增 PAGE 门控族 `TKWF_SG1b_PAGE001-004`（表现层页面装配 ADR106：页面贡献者归属/可实例化/路由冲突/资源声明）+ **v4.10.111 CTRB001/PAGE001 判据修正退役**（贡献者「无归属扩展声明」必误报，删除检查分支，Guard.cs 补退役注记）+ **v4.10.111-113 退役/无触发点注记**（GEN013 补 v4.10.92 无触发点标注，TKWF0020 退役实证——ADR47 门控上提后生成器零调用点）+ v4.10.116 登记 ADR130 相关码（`TKWCTRL007` fallback 扩展 DataService 过滤链诊断可见性 + 限流 429 单源）+ **v4.10.120 诊断码查重**（8 处内联工厂收拢至 Guard 属性、`CLI_ERR` 并入 `GUARD_005`、`ERR003` 并入 `ERR002`，123→121 码）+ v4.10.122 新增 `TKWF_SG3_PROXY_SKIP`（→122）/ v4.10.134 新增 `TKWF_SG1b_CTRL009` 跨程序集门面诊断（→表体 123，头部一度滞后）+ **v4.10.135 计数校正**（表头/分组行回填 123=53E/60W/10I/去重114，新增 CI 门禁强绑定 Guard.cs 实测）+ v4.10.153 新增 `TKWF_SG1b_ATTR001`（→130/去重120）+ v4.10.154 新增 `TKWF_SG1b_PAGE005`（→131=61E/60W/10I/去重121）+ v4.10.157-160 新增 `TKWF_SG2a_REST001`/`TKWF_SG1a_NULL001-003`/`TKWF_SG1b_EXTMODULE001`/`TKWF_SG2a_DTOID001`/`TKWF_SG3_GUARD_008`（并退役 `TKWF_SG1b_CTRL005`）+ v4.10.161 新增 `TKWF_SG2a_CONSTRUCT_FALLBACK`/`TKWF_SG1b_EQR_NS_FALLBACK`（Info，确定性回退可观测）+ v4.10.182 新增 `TKWF_SG3_GUARD_011`（Decimal 集合 Warning）+ v4.10.188 新增 `TKWF_SG2a_REST002`（GET 带请求体 Error）/`TKWF_SG1b_CTRL010`（扩展端点多个请求体 Error）+ v4.10.190 新增 `TKWF_SG1a_DI006`（构造注入 ORM/UoW 基础设施 Error；原 DI004 的 `IFreeSql` 变体并入退役，一码一因）→ **138 = 64E/62W/12I，去重 129** |
| `G13-多租户使用指南.md` | [多租户](../explanation/multi-tenancy.md) | 多租户消费方实操手册：双模式选型决策树、加字段/分库/混合快速开始、跨租户操作、安全要点、测试要点 |

## 数据与查询

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D071-SQL级投影与列裁剪支持矩阵.md` | — | 查询管线 SQL 级投影/列裁剪能力跟踪活文档（v4.10.1 附文档）：分场景结论（GraphQL 连接方案1 已解决 / DataService IQueryable 纯实体已解决（V4.10.2，v4.30 状态同步）/ 进程内全属性 DTO 库级回退）+ 关联 ADR58/15/14 + 新 ORM 接入检查点 8 项 + FreeSql/HC 升级观察点 + DataService 路径遗留迭代登记（v4.28-30） |
| `G07-查询管线总览.md` | — | 查询管线全链路入口：三种运行环境（进程内/Wasm/TS）× 两种查询模式（Query/Use）执行路径 + 管线分层与 ORM 接入矩阵 + VEntity 查询管线现状（v2.0，2026-09-11） |
| `G06-领域数据服务与数据存取使用指南.md` | [DataService](../core-concepts/data-services.md) | 数据服务使用 |
| `G06B-条件表达式构建器使用指南.md` | [条件构建器](../advanced/conditions-builder.md) | Conditions 条件工厂 API、Expression 两阶段构建、并发隔离 |
| `G06C-Entity映射与查询条件配置指南.md` | [VEntity 读写分离（CQRS）](../explanation/cqrs-read-write.md) · [VEntity 统计与聚合](../explanation/ventity-aggregate.md) | 数据库映射（Table/Column/Index）+ Conditions 生成配置（DtoField/SearchGroup/Index 派生） |
| `D20-TKWF-分析服务设计方案.md` | — | 通用分析服务（v4.10.27 Stage 1 已落地）：三段式流水线（tkwf-analytics-view 意图分解 → tkwf-service 取数 → 消费端 flint-chart 渲染；tkwf-entity 复用既有链路）；语义/视觉解耦（semantic_types 固定 + chart_spec 可切换，直接采用 flint 原生格式，单一真相归 flint）；AnalysisSpec 产物规范（DDL + 数据契约 + semantic_types + chart_spec + manifest，docs/analytics-specs/ 文件级落地）；服务端返回 spec/Excel artifact 不做像素渲染；一数多图由 flint pivot 承接。v1.1（2026-09-04）经 Oracle 评审修订（对齐 D20B）；**v4.10.27 Stage 1 落地（Utility.Analytics 核心 + TKWF.Ext.Analytics 集成层）** |
| `D20B-分析服务开源对标与语义层定位.md` | — | D20 对标文档：ABP 分析能力矩阵（无 Reporting/Analytics/BI 模块——D20 落地即差异化）+ 开源方案分层全景 + 语义层三裁定（SMB 不引运行期语义服务/单一真相归 flint/Ossie 预留不实现）+ flint schema 实况比对（semantic_types=flat map/模板注册表名/原生 overflow+pivot）+ D20 简化建议 P0-P3（V4.9.92 后新增，v4.27） |
| `D21-TKWF指标引擎-MetricsEngine-设计记录.md` | — | 指标引擎（MetricsEngine）设计记录：`TKWF.Ext.Metrics` 扩展模块——纯计算内核、计算器非泛型 + MetricRow 委托访问、v0.1.0 静态注册表零反射（v0.2.0 SG 可选）、内置计算器仅复合业务指标（flint+LINQ 已覆盖简单聚合）、MetricsOptions + 规格校验（V4.9.92 后新增，v4.27） |

## 测试基础设施

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D09-测试基础设施-设计方案.md` | — | 三层测试模型（Domain 单元/集成/RPC 端到端）、DomainXunitTestBase 模板方法设计、TestSessionManager AsyncLocal 隔离、SG 生成器内存编译测试、DesignComplianceTests |

## 分发与生态

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D12-TKWF分发架构-设计方案.md` | — | 分发架构：双轨消费（Dev ProjectRef + 分发 NuGet）、三通道分发（NuGet + dotnet tool + tkwf-skills）、TKWFRole 角色模型、CI 硬门禁、§十三 NuGet 包体系（合并自原 D10-NuGet） |
| `D12-TKWFRole-项目分发配置参考表.md` | — | （D12 附表）TKWFRole 角色注入清单、DLL 模式自动注入依赖链、各角色项目配置参考 |
| `D14-Agent开发生态-设计方案.md` | — | Agent 开发生态：tkwf-skills 体系（design/entity/service/test/business）、ADR 架构决策系统、迭代开发工作流、提交与 Tag 纪律 |
| `G10-消费者基础设施接入指南.md` | [Web 集成](../integration/web.md) | 消费者统一基础设施入口：一条环境变量 + MSBuild 导入 + 按需引用模式 |

## 事件与消息基础设施

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D15-事件总线与消息基础设施-设计方案.md` | [事件总线与消息基础设施](../explanation/event-bus.md) · [后台作业](../explanation/background-jobs.md) · [事件的表现层消费](../explanation/event-consumption.md) | 事件总线与消息基础设施：领域事件（AddLocalEvent）、本地/分布式事件总线、后台作业管理器、Outbox/Inbox 事务性消息、EntityHistory 属性级 Diff。对标 ABP 事件/消息体系 11 维功能。与 ADR21-25 互补（ADR 讲 HOW，D15 讲 WHY+WHAT）。V4.9.52 ADR26 已实施；V4.10.54 ADR91 后台作业周期调度 `IRecurringBackgroundJobManager`（Unix 5-field cron） |
| `D15-事件机制-架构复盘总结.md` | [事件总线与消息基础设施](../explanation/event-bus.md) | V4.9.64 事件机制完整架构复盘总结：W2 本地事件总线 + W4 SG 静态派发表 + W5 EntityHistory + W7 后台作业 |
| `G15-事件机制-使用指南.md` | [事件总线与消息基础设施](../explanation/event-bus.md) | 事件机制消费方实操手册（v1.0）：三种派发模式（阻塞post-commit/异步Outbox/fire-and-forget）+ API参考 + 8个场景示例 + 反模式 + FAQ + 选型决策树 |
| `D17-TKWF扩展机制与业务模块全景-设计方案.md` | [扩展机制：如何使用](../explanation/extensions/usage.md) · [扩展机制：如何开发扩展](../explanation/extensions/development.md) · [扩展子系列](../explanation/extensions/index.md) | TKWF V5 扩展机制架构：三层模型（核心/内置扩展/业务扩展）、编译期发现（vs ABP 运行时 DI）、SG1 增量扫描、ADR35 统一门控 + 编译期验证三件套。V4.9.70 基座 + V4.9.71 三钩子接线 + V4.9.72 Permissions + V4.9.74 Navigation 已落地。业务模块全景见 `03_扩展模块/总览和跟踪.md`（私有），本文档聚焦扩展机制。**v5（2026-09）**：新增 §4.5A Abstractions 决策框架（ADR48 D7 依赖倒置指南）。**V4.10.45**：P0 扩展模块 11/11 全部落地（PrintTemplates V0.2.0 最后一项）+ Web 装配钩子（ADR87）正交注记（Domain 三钩子与 `IWebExtension` 分工：领域自治 vs Web 宿主面） |
| `G17A-设计扩展模块-使用指南.md` | [扩展机制：如何开发扩展](../explanation/extensions/development.md) | 扩展模块设计实操手册（作者视角）：扩展项目结构、SG1 声明式实体、三钩子、Abstractions 决策框架、测试、README 技术规范（D17 v5 §4.4/§4.5A + ADR47/48/50）。**§7.8（v4.10.178/ADR161）**：跨程序集门面 `MapGenerated<TFacade>(registrationAssembly)` 自注册一等支持（零参等价 `typeof(TFacade).Assembly`；缺特性/缺 Map 保持 fail-closed，`TKWF_SG1b_CTRL009` 调用点诊断） |
| `G17B-使用扩展模块-使用指南.md` | [扩展机制：如何使用](../explanation/extensions/usage.md) | 扩展模块接入实操手册（消费方视角）：发现与启用（`[TKWFEnabledExtension]` 白名单）、消费方接线、宿主初始化器、多扩展组合、`.Abstractions` 依赖（D17 v5 + V4.9.85 三层门控 + **V4.10.31 贡献者机制 A+ 阶段 3：贡献者声明改 SG1 接口判定，不再用 `[PermissionContributor]` 等特性**）。**§14.3（v4.10.178）**：跨程序集门面显式注册程序集与模块前缀行为 |
| `D17A-扩展间数据关联策略-模块数据边界与跨模块查询.md` | — | 扩展间数据关联架构立场：首选"主键 + 模块服务查询 + 内存拼装 + 业务逻辑缓存"（领域业务逻辑思维）；DB 层兜底用 VEntity 视图实体（同库内只读聚合，优于 ABP Dapper——编译期列名校验/自动 DTO/只读守卫）；禁止跨模块实体引用与面向数据库编程（V4.9.92 新增，v4.24） |
| `D17B-ABP与TKWF扩展设计机制对比.md` | — | ABP 模块系统 vs TKWF 扩展机制逐项对比：根本差异 = 编译期确定性（SG 编译期发现 + 编译期验证三件套 + 白名单启用 + 门控硬约束 + VEntity）vs 运行时灵活性（ABP 运行时扫描 + Dapper 自由 SQL）；ABP 缺陷与 TKWF 短板 + V5 借鉴方向（V4.9.92 新增，v4.24） |
| `D22-TKWF Web装配钩子-设计方案.md` | — | Web 层生命周期装配钩子（`IWebExtension`，v4.10.82+，ADR87/ADR108/ADR112，V5前收尾 #47）：五成员（ConfigureServices[宿主注册] / MiddlewareAnchor[分桶，默认 BeforeAuthentication、AfterRouting] / ConfigureMiddleware / **DeclareEndpoints**[F13 端点声明通道] / **DeclareProtocolEndpoints**[C+E 厚协议]）+ 消费方 `UseWebExtensions` 显式装配；Domain 扩展机制（D17 三钩子）正交零改动（领域自治边界 `TKWF_SG1b_WEBEXT_001` 门控） |
| `G18-Web扩展装配-使用指南.md` | — | Web 扩展装配钩子实操（v4.10.82+，`TKWF.Domain.Web`）：消费方 `UseWebExtensions(e => e.Add<T>(...))` 装配 + 扩展作者 `IWebExtension` 实现规范（五成员/锚点/领域自治边界/**F13 端点声明**——`DeclareEndpoints`+`DeclareProtocolEndpoints`）+ 既有 Web 扩展的现行装配形态说明（关联 D22/ADR87） |
| `D23-表现层页面装配-设计方案.md` | — | 表现层页面装配（契约级页面装配，v4.10.73 ADR106）：PageDescriptor/IPageContributor 归层（Controller 模式三层）、SG1b 页面注册生成（`GeneratedPageCatalog`/`GeneratedPageRegistrations`，当前 pipe 清单两阶段形态）、PAGE 门控族（`TKWF_SG1b_PAGE001-004`）、.NET 通道（`PageAssemblyService`/`PageAssemblyWebExtension`[AfterRouting]/`PageReachabilityMiddleware`）、AuthFlow 参数化（`DomainWebOptions.LoginPath`/`ReturnUrlParameter`）、调用形态 `Tkwf.Page.load/navigate/visible`；⚠️ IPageContributor 接口本体（外部表现层 Abstractions 包）+ TS codegen 待实现（关联 D22 执行复用 + D17 页面贡献走 A+ 贡献者机制） |
| `G19-表现层页面装配-使用指南.md` | — | 表现层页面装配消费方装配、扩展作者实现、TS 消费端接入规范（V4.10.73，关联 D23/ADR106）：✅ .NET 通道基础设施（PageAssemblyService/PageReachabilityMiddleware/DomainWebOptions.LoginPath/AuthRoutes 参数化/骨架页）+ SG1b 页面注册生成已落地；⚠️ IPageContributor 本体 + TS codegen + @tkwf/reference-components 待实现 |

> **具体扩展指南**（Permissions/Navigation/Identity 等）在扩展仓库 [`TKWF.Extensions/docs/`](https://github.com/LoongBa/TKWF.Extensions/tree/main/docs)，每扩展一份独立使用指南（如 `docs/Permissions/权限扩展-使用指南.md`）。本表 G17A/G17B 为**通用扩展机制指南**，非具体扩展。

## 国际化（i18n）

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `D16-TKWF国际化支持-设计方案.md` | — | TKWF 全栈国际化：服务端 + 客户端 + TS SDK 三端架构，英文默认/中文卫星程序集（ADR31 已采纳，**v4.10.33 Phase 1 落地——Localization 基础设施 + 错误边界键化 + 枚举/校验双语化**；**v4.10.34 Phase 2 落地（ADR79）——构建时发射器 `Localization.Gen` 生成 TS JSON + `JsonFileLocalizationContributor` 运行时热更新 + `TKWF_I18N_001` 键集漂移门禁**；**v4.10.194（ADR168）——Blazor 文化隔离与切换：Server per-Circuit 隔离（`CircuitCultureState`/`CircuitCultureHandler`）+ Wasm `WasmFrameworkCulture` 切换；测试基类默认 `InvariantCulture`（v4.10.185/186）**） |

## Agentic 专用

| 源文档 | 公开文章 | 说明 |
|:-------|:---------|:-----|
| `AC-Docs/AC01-Domain业务领域开发简明指南.md` | [AI 快速上手](../agentic/quick-start-for-ai.md) | Entity 骨架 + 查询条件生成 + Conditions 链式 + DataService/Service 骨架 + 红线（对应 D06/D07/G06C/G06B） |
| `AC-Docs/AC02-WebApi服务端开发简明指南.md` | [AI 快速上手](../agentic/quick-start-for-ai.md) | [GenerateController] 参数速查 + 方法命名规则 + 编译错误速查（对应 G07A） |
| `AC-Docs/AC03-Wasm客户端开发简明指南.md` | — | 页面模板 + User.Query/Use 调用模式 + AntDesign 组件陷阱（对应 G07B-Wasm/G07B-Query） |
| `AC-Docs/AC04-TS前端开发简明指南.md` | — | Tkwf 门面初始化 + Use/QueryBuilder 调用 + 认证 + 错误处理（对应 G07C/G07C-Query） |
| `AC-Docs/AC05-条件表达式构建器简明指南.md` | — | （Agent 版）条件表达式构建器速查清单（对应 G06B） |
| `AC-Docs/AC06-Entity映射与查询条件配置简明指南.md` | — | （Agent 版）Entity 映射与查询条件配置速查清单（对应 G06C） |
| `AE-Kit/README.md` | — | **AE-Kit（Agentic Engineering Kit）**：v4.10.156 起版本与框架 tag 一致（npm `@tkwf/ae-kit` = 框架版本去 v）——对外知识层（2026-11 定版，AC-Kit 已归档于 `docs/_Archive/AC-Kit/`），设计目的/使用流程/安装部署；旧 AC-Kit 整体归档 `docs/_Archive/AC-Kit/` |
| `AE-Kit/使用指南.md` | — | AE-Kit 使用指南 |
| `AE-Kit/skills/README.md` | — | Skill 索引与路由：技能总表（触发/参数/交付物/实测状态）+ 典型链路 + 选择规则。实际发布 **16 个 skill**（目录与 README 总表均含 `tkwf-ext-design-principles`） |
| `AE-Kit/skills/tkwf-solution/SKILL.md` | — | 解决方案 skill（v1.8.0+）：新建/修改/增补 solution、csproj 引用模式、环境前置检查（env-check.ps1）、CLI 参数核验 |
| `AE-Kit/skills/tkwf-specs/SKILL.md` | — | 设计编译与执行编排 skill（替代原 tkwf-design）：需求 IR → 切片 → 交接；Section/Stage 编排 |
| `AE-Kit/skills/tkwf-entity/SKILL.md` | — | Entity/VEntity skill（含 VEntity 设计 Step A，原 tkwf-ventity-design 并入）；references/ 自包含速查（VEntity开发速查/Dto最小化-字段裁剪速查/领域开发-常见问题速查） |
| `AE-Kit/skills/tkwf-service/SKILL.md` | — | Service/DataService/Conditions skill；references/ 补 API 契约速查（错误码权威源/DTO 可见性/端点面） |
| `AE-Kit/skills/tkwf-extension/SKILL.md` | — | 扩展模块开发 skill（恰路线：扩展=业务领域开发）；经验版本流水见 D26B |
| `AE-Kit/skills/tkwf-use-extension/SKILL.md` | — | 扩展消费方接入 skill（白名单 → Web 装配 → `User.Use<T>()` → 装配扩展页面）；经验版本流水见 D26C |
| `AE-Kit/skills/tkwf-test/SKILL.md` | — | 测试编写 skill（Contract + 生产路径 + 框架测试辅助） |
| `AE-Kit/skills/tkwf-tsclient/SKILL.md` | — | @tkwf/tsclient 前端 RPC skill；references/ 长文下沉（external-idp-jwt-session / query-builder） |
| `AE-Kit/skills/tkwf-tsclient-mock/SKILL.md` | — | mock 数据与场景 skill（MOCK_SPEC 模板 + schema） |
| `AE-Kit/skills/tkwf-analytics-view/SKILL.md` | — | 分析/图表意图 → 视图定义 skill（data-contract / chart_spec / manifest） |
| `AE-Kit/skills/tkwf-business/SKILL.md` | — | 业务规则物化 skill（`.TKWF/{Domain}/Business.md` + 编号双模式 IR registry） |
| `AE-Kit/skills/tkwf-design-principles/SKILL.md` | — | 框架自身设计原则 skill（元原则 + P1-P15 + 错误模式清单）；references/ 内联全部 guides（ADR编写/Agent 行为守则/契约比对测试/SG架构规则/生成代码防绕过/设计原则手册+分篇/迭代与发布纪律/浏览器走查/服务组合与禁止构造注入/文档操作/预存问题修复）— 2026-11 引导-自包含-收尾；版本流水见 D26D |
| `AE-Kit/skills/tkwf-ext-design-principles/SKILL.md` | — | 扩展模块设计/评审原则 skill（扩展仓：阶段确认先行 + P1-P13 判据导航 + 评审协议，判据唯一权威为扩展仓《扩展模块机制-设计原理与审核经验》）；仅导航+协议，不复制判据定义 |
| `AE-Kit/skills/tkwf-extension-ui/SKILL.md` | — | 扩展 UI 装配面设计 skill（RCL 包/页面贡献/PageDescriptor/路由前缀/权限键；UI 包零持久化零配置） |
| `AE-Kit/skills/tkwf-use-extension-ui/SKILL.md` | — | 消费方扩展 UI 装配 skill（引用 UI RCL 包 + PageAssemblyWebExtension 两行装配；WASM/Server 双宿主） |
| `AE-Kit/skills/tkwf-ui-split-back/SKILL.md` | — | 消费方 UI 拆回扩展仓的回收评审 runbook（六标准 + 契约冻结 + Oracle 方案评审） |
| `D26A-规则与Skill优化方法论.md` | — | 方法论（非设计原则）：如何优化规则类文档（`guides/*.md`、`skills/*/SKILL.md`）——三层结构、判据化、冷启动防线、反馈闭环、载体门禁（由 v4.10.116~117「设计原则 v2 优化」实践提炼） |
| `D26B-tkwf-extension-设计与经验.md` | — | tkwf-extension skill 唯一版本流水与踩坑记录：V2.6（v4.10.113 ADR129 fallback 过滤链生效）V2.5（v4.10.112 ADR128 三码）V2.3（v4.10.92 ADR118 TUser 单一权威）等；方法论见 D26A |
| `D26C-tkwf-use-extension-设计与经验.md` | — | tkwf-use-extension skill 唯一版本流水与踩坑记录：V1.8（v4.10.112 ADR128）V1.7（ADR118/TUSER001）V1.6（v4.10.73 页面装配）等；方法论见 D26A |
| `D26D-tkwf-design-principles-设计与经验.md` | — | tkwf-design-principles skill 唯一版本流水与经验单源（框架内部文档）：2.0.13~2.0.21 版本表 + ADR 例外回写、DriftGate 明细约束、i18n 门禁等经验条目；方法论见 D26A |

---

> 对齐 TKWF：V4.10.194 · 2026-12-25























