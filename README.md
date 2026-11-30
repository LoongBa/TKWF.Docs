# TKWF Framework Documentation

> TKWF 领域自治框架的官方文档站点 —— 为 **Agentic Engineering** 时代设计。

[![Build and Deploy Docs](https://github.com/LoongBa/TKWF.Docs/actions/workflows/docfx.yml/badge.svg)](https://github.com/LoongBa/TKWF.Docs/actions/workflows/docfx.yml)

**当前同步版本：V4.10.156**（文档与框架 [LoongBa/TKW.Framework](https://github.com/LoongBa/TKW.Framework) 保持同步）

---

## 最近版本动态

| 版本 | 日期 | 核心内容 |
|:-----|:-----|:---------|
| **4.10.137** | 2026-11-20 | AE-Kit 对外载荷随版本产出——skills 内容变更配套 bump（tkwf-test/service/extension/solution/design-principles 版本递增，AC-Kit→AE-Kit 换代收尾） |
| **4.10.136** | 2026-11-20 | AC-Kit → AE-Kit 路径残留全量收口（D-26/D-27 闭环）——`create-new-solution.ps1` 知识根失效修复（部署包 `docs/` 仅 AE-Kit）、部署脚本/verify-skills 门禁同步 |
| **4.10.135** | 2026-11-20 | D18A 诊断码计数校正（123=53E/60W/10I/去重114）+ `DocCounts_HeaderAndGroupRows_MatchGuard` CI 门禁 + 源码 `UseApi<T>()` 注释清理 + xCodeGen 活态文档三缺陷修复 |
| **4.10.134** | 2026-11-20 | 设计原则复审 122–133 + 跨程序集门面缺口显式化——新增 `TKWF_SG1b_CTRL009`（扩展 REST 门面契约在 `*.Abstractions` → 宿主启动 fail-closed），G17A §7.8 红线 |
| **4.10.133** | 2026-11-20 | 消费方三条反馈 + N2/N3 闭环——WARN004 抑制通道勘误（`.editorconfig` 无效 → `.globalconfig`）、初始化异常 503/500 映射、客户端 403/400 业务码保真 |
| **4.10.132** | 2026-11-20 | `DomainException.HttpStatus` 业务异常可声明 REST 状态（加性字段）——优先级 类型映射 > HttpStatus > 400，协议耦合类型忽略声明并告警，仅 REST 消费 |
| **4.10.121** | 2026-11-17 | `GroupByAsync` 整键排序（`orderBy: g => g.Key`）复合键 NRE 修复——匿名复合键按 keySelector 成员书写顺序展开为逐列 ORDER BY（FreeSql ORDER BY 不翻译 MemberInit/ValueTuple → 硬失败可操作异常） |
| **4.10.119** | 2026-11-14 | SG2a 收集面 expose 承诺门控——全关方法不再收集 DTO（WARN009 噪音消除）+ 覆盖率自检分母同步 |
| **4.10.118** | 2026-11-11 | 类型化守卫异常 `DomainGuardException`——消除字符串匹配判异常（DMP 转达 F1 闭环）；ADR111 文档残留清理 |
| **4.10.116** | 2026-11-07 | AOP 过滤器异常语义单源（ADR130）——限流 429 单源（`EnforceAsync` 直抛 `RateLimitedException`，四通道统一 429）+ 配置缺失 fail-fast（503）+ 幂等重复 409（`IdempotencyConflictException`）+ Inbox 跨租户复合键（`(MessageId, TenantId)`） |
| **4.10.113** | 2026-11-07 | SG1b 扩展 DataService fallback 过滤链单源修复（ADR129）——ExcludeMethods/IncludeMethods 在非泛型 DataService fallback 路径生效 |
| **4.10.112** | 2026-11-06 | VEntity 根字段与服务 resolver 同名静默合并根治（ADR128）+ 字段消歧诊断（WARN012/013/ERR005）+ skill 版本同步 |
| **4.10.111** | 2026-11-06 | CTRB001/PAGE001 判据修正退役——贡献者「无归属扩展声明」告警退役 |
| **4.10.110** | 2026-11-06 | 遗留问题清理批次——ADR115 后果兑现 + 宿主 EventLog 闭环 + 构建基建 |
| **4.10.109** | 2026-11-06 | ApiMetadata 结构化演进（ADR127：枚举真实数值 `EnumValueNumbers` + 嵌套元素可空）+ 部署脚本 local-feed 双包 |
| **4.10.108** | 2026-11-06 | SG3 C# 客户端可空真实化（ADR125 P3）+ GraphQL Schema 可空性真实化（ADR125 P2）+ `UpdateWhereAsync` SET 时间精度（ADR124）+ 域用户获取边界（ADR126） |
| **4.10.107** | 2026-11-05 | CS0592 枚举桩编译断路根治（v4.10.103 regression 修复） |
| **4.10.106** | 2026-11-05 | Tier1.5 测试间歇竞态根修（xUnit 集合定义须同程序集）+ xCodeGen DtoEmpty 模板重复 using 修复 |
| **4.10.105** | 2026-11-05 | SG2 DTO 未物化显式诊断（P7 静默失效清理）+ 跨实体基表回溯裸 `[Table]` 漏检修复 |
| **4.10.104** | 2026-11-05 | 全仓编译警告清零（132+ → 0）+ `SymmetricKeyProviderKeys.WeChatChannels` 键并入主框架 |
| **4.10.103** | 2026-11-05 | SG3 枚举桩完整成员与枚举参数序列化契约（含 v4.10.101 SG3 递归 DTO 选择集展开 + v4.10.102 Wasm UI 扩展装配机制 `IWasmUIExtension`） |
| **4.10.100** | 2026-11-01 | TABLE002 对裸 `[Table]` 实体误报修复（`GetTableName` 返回 null → 补 ClassName 兜底） |
| **4.10.99** | 2026-10-30 | 控制台宿主移除 EventLog 默认注册（非管理员崩溃根治） |
| **4.10.97** | 2026-10-28 | 扩展无手写门面三件套闭包与 SG3 桩命名空间修复（ADR121/122） |
| **4.10.96** | 2026-10-28 | 门面排除集缺陷与端点静默缺失修复（ADR120） |
| **4.10.95** | 2026-10-28 | 能力清单假名与级联 TUSER001 修复（ADR119） |
| **4.10.94** | 2026-10-28 | 扩展门面装饰器契约方法名不匹配 CS0535 修复（ADR118 链路） |
| **4.10.93** | 2026-10-28 | ControllerGenerator 数组特性参数 CS8785 崩溃修复（ADR118 链路） |
| **4.10.92** | 2026-10-28 | 扩展端点暴露机制根治（ADR118）——扩展产契约接口 + 消费方产控制器 + TUser 宿主声明单一权威 |
| **4.10.91** | 2026-10-28 | SG1b 能力清单 InterfaceNames 契约口径修正（ADR117）——扩展门面符号回填真名 + SG2 解析失败显式诊断 |
| **4.10.90** | 2026-10-28 | GeneratedJsonContext 编译阻塞修复（ADR116 设计修订）——RestTypeInfoRegistry 编译期闭集注册表 |
| **4.10.89** | 2026-10-28 | SG2 让路守卫精细化（ADR114）+ REST 路由元数据契约（ADR115）+ SG3 REST 传输分支（ADR116） |
| **4.10.88** | 2026-10-27 | SG2 让路守卫精细化：REST 挂载 / GraphQL resolver / ApiMetadata 三关注点分离（ADR114） |
| **4.10.87** | 2026-10-27 | SG2 ApiMetadata 暴露面口径修正（ADR113）——`IsExposed` 联动 Expose 标记（可映射 && 至少一条通道开启，与 SG2 端点发射条件逐项对齐）→ **SG3 不再为未暴露方法生成客户端代理**（升级后代理方法可能减少，编译期可见、无运行期风险） |
| **4.10.86** | 2026-10-27 | Web 异常边界（ADR111）——DevPage 框架头注册（Development + `UseWebExceptionMiddleware` 自动挂载，消费方移除手挂）+ `DevRethrowUnknownExceptions` 未知异常环境分流（默认 `true`）+ 脚手架移除手挂配方 |
| **4.10.85** | 2026-10-25 | 扩展端点装配前缀显式空串语义——`ResolveBasePath`/`ResolveModulePrefix` 三态判定（缺省/脏值回退，显式 `""` 跳过第一级/清除模块前缀）+ 8 前缀用例 + skill V2.1 |
| **4.10.84** | 2026-10-25 | 端点注册表门控按共享框架程序集**精确名单**判定（`Microsoft.AspNetCore`/`Http`/`Routing`/`Builder`）——替代 `StartsWith` 前缀启发式（非 Web 扩展 CI CS0234 根治） |
| **4.10.83** | 2026-10-24 | 端点注册表收紧为"仅 Web 扩展生成"（SG 空壳拆除：扩展程序集结构性不含 `GeneratedControllerRegistrations`） |
| **4.10.82** | 2026-10-24 | 扩展端点自注册底座（**F13 破坏性迁移**）——`IWebExtension.ConfigureEndpoints(builder)` → `DeclareEndpoints(IExtensionEndpointRegistry)`（不留 Obsolete）；`MapGenerated<TFacade>()`/`MapInfrastructure(EndpointKind)` 闭枚举 + `[ExtensionModule]` 组前缀 + Oracle C+E 协议适配通道（`IProtocolEndpointBuilder`）；ADR112 |
| **4.10.81** | 2026-10-18 | SG1 生成文件自包含修复（GeneratedContributors 缺 using → CS0246）——生成器补 using，不依赖宿主 ImplicitUsings |
| **4.10.80** | 2026-10-17 | 稳健性修复批次（契约边界 / 并发竞态 / 启动自检 / D3 决策关闭） |
| **4.10.79** | 2026-10-17 | 票据多次消费有界配额（ADR110 Phase 1）——MaxRedeems 上限 + 消费计数落库 |
| **4.10.78** | 2026-10-17 | 票据 CAS 标准 compare-and-swap + xCodeGen 模板 using 补漏（重打 tag） |
| **4.10.77** | 2026-10-16 | D3 Phase 2 票据契约演进（TicketRedeemContext / ADR109）——赎回上下文 + 扩展侧 AuthCenter 适配 |
| **4.10.76** | 2026-10-15 | HttpAuth 匿名端点排除机制（ADR108）——扩展声明匿名端点即放行（消费方零配置）+ HttpAuthentication 锚点移至 UseRouting 之后 |
| **4.10.74** | 2026-10-14 | 外部身份联邦与会话绑定守卫（ADR107，D1-D5）——外部身份联邦框架机制（Federation E1-E3 配套，AuthCenter/TrustCenter 适配） |
| **4.10.73** | 2026-10-14 | 表现层页面装配（ADR106）——PageAssembly 门面投影 + Blazor 脚手架 + AuthFlow 参数化；新增 **D23/G19** 文档 + `TKWF_SG1b_PAGE001-004` 门控族 |
| **4.10.72** | 2026-10-11 | 微服务前瞻收尾（ADR105）——服务间认证形态基线（mTLS 与 TokenExchange 归层）+ 独立服务范式样例 + Outbox 跨进程验证 + DockerDaemonGuard 泛化 |
| **4.10.71** | 2026-10-11 | OAuth 资源服务器中间件 + JWKS ES256（Iter-6 框架侧交付）——ADR102 生效（跨服务身份传递基线）+ 扩展组统一适配通知（AuthCenter aud 契约/Federation ES256 验签路径等） |
| **4.10.70** | 2026-10-10 | `SymmetricKeyProviderKeys` 并入 **TrustCenter** 键（v4.10.70，ADR96 边界兑现——C11 第 5 扩展） |
| **4.10.69** | 2026-10-10 | `SymmetricKeyProviderKeys` 并入 **AuthSurface** 键（v4.10.69，ADR96 边界兑现——C11 第 4 扩展）+ 发布纪律新增（tag 后本地部署优先） |
| **4.10.68** | 2026-10-07 | 密钥强度调整（转告回复闭环）——组件指南 §7 安全基线 + 适配通知 |
| **4.10.67** | 2026-10-07 | `IRateLimitCheck` 点检查限流原语 R1（ADR104，Utility 收纳边界）——响应扩展组转达（AuthCenter 身份域频控） |
| **4.10.66** | 2026-10-07 | 表名别名机制一等公民化（ADR100）——统一表名解析权威 + TABLE 门控族 4 码（`TKWF_SG1a_TABLE001-004`）+ 框架表前缀统一（52 实体 `TKWF_` 前缀） |
| **4.10.65** | 2026-10-06 | V5/Iter-4 M3 扩展依赖版本门控——`[TKWFExtensionDependency]` + SemVerUtil 比较器 + SG 编译期校验（ADR50 兑现） |
| **4.10.64** | 2026-10-06 | V5/Iter-1 请求级 UoW 上下文（ADR97 实施修正 C1-C3）+ D18A 诊断码登记 |
| **4.10.63** | 2026-10-06 | OAuthClient 引擎 OIDC 增强（ADR103）——边界扩展与 client_credentials 新功能决策 + 跨服务身份传递基线（ADR102） |
| **4.10.62** | 2026-10-06 | `IDacQuerySurface` 数据访问表面判定接口 + V5.0 前瞻立项 Iter-0 交付（ADR97-102 固化台账）+ nuget-unlist workflow 参数化 |
| **4.10.61** | 2026-10-06 | E4 密钥管理抽象上提主框架（ADR96）——5 项 API（`ISymmetricKeyProvider`/`DevKeyCache` 等）+ keyed DI 首次引入 |
| **4.10.60** | 2026-10-06 | OAuth 2.0/OIDC 协议引擎 `TKWF.Utility.OAuthClient`（Oracle 双 PASS）+ V5 清单 #21 已实施 |
| **4.10.59** | 2026-10-05 | 领域自治整改文档同步 + D/G 系列对齐 v4.10.36-58（会话 JSON/周期调度/能力探测/UpdateWhereAsync） |
| **4.10.58** | 2026-10-05 | 消费方反馈根治（ADR95）——REST 动词规范化 + SG2 编译期能力探测择一（GraphQL/REST-only）+ 运行时 GraphQL fail-fast；`TKWF_SG2_*` 诊断 | 
| **4.10.57** | 2026-10-04 | SG2 权威注册选择契约化（ADR94，问题单 G20）——权限注册选择契约化 + 扩展空壳同名歧义消除；D18A 登记 ERR004/WARN006 |
| **4.10.56** | 2026-10-04 | SG3 属性类型分类元数据完备化（ADR93，问题单 G19）——`ClassifyType` 权威推导 + Category 纯消费 + `TKWF_SG3_GUARD_006` 守卫 |
| **4.10.55** | 2026-10-04 | 多实现集合守卫工厂（ADR92）——`TryAddEnumerableConstructible` + Authentication 登录编排门面 + 4 扩展守卫迁移 |
| **4.10.54** | 2026-10-04 | 转达兑现——后台作业周期调度 `IRecurringBackgroundJobManager`（ADR91）+ 测试辅助 `BindTestScope`/`AssertConstructible` |
| **4.10.53** | 2026-10-03 | 领域自治根治（ADR90）——Store 概念废弃 + `AddConstructibleService` 门面注册 + 批次整改（DI004/DI005 归零） |
| **4.10.52** | 2026-10-03 | IEntityDAC 条件原子更新原语（ADR89）——`UpdateWhereAsync` 单语句条件原子更新 |
| **4.10.51** | 2026-10-03 | 构造注入门控（ADR88）——`DI004` 禁止构造注入域服务 + `DI005` 契约缺口 + 运行期可诊断 |
| **4.10.50** | 2026-10-02 | SG.Tests 运行时隔离测试跨平台路径修复（CI Linux）+ 扩展 DataService 聚合失效根治 |
| **4.10.48** | 2026-10-02 | GraphQLClient 读 `extensions.code` 恒 null 修复（业务码映射全失效，BUG007）+ G18 修复 |
| **4.10.47** | 2026-10-02 | 会话 JSON `$type` 读路径取消反射回退（R3 决策逆向）——未注册一律硬失败 |
| **4.10.46** | 2026-10-02 | 内置控制器 GraphQL 契约字段名对齐 HC 运行时 Async 裁剪（G17/BUG005） |
| **4.10.45** | 2026-10-01 | Web 装配钩子（ADR87，V5前收尾 #47）——`IWebExtension` 机制（ConfigureServices/ConfigureMiddleware/ConfigureEndpoints + `MiddlewareAnchor` 分桶）+ `UseWebExtensions` 装配；新增 D22/G18 文档 + `TKWF_SG1b_WEBEXT_001` 诊断 |
| **4.10.44** | 2026-10-01 | 会话 JSON 注册表 SG 生成（ADR86 偏离注记）——`[SessionUserType]` 标记 + `SessionUserTypeGenerator`（SG1a）自动注册 + `TKWF_SG1a_SESS001-004` 诊断 |
| **4.10.43** | 2026-10-01 | 会话 JSON 注册表 API（ADR86）——`SessionJsonTypeRegistry` 编译期闭集替换反射兜底 + `DomainUserJsonConverter.Read` 零反射命中路径 + StrictMode 硬失败 |
| **4.10.42** | 2026-10-01 | D19 AOT 三件套复查补丁——LoggerMessage 补迁 12 文件 30 调用点（含 6 热路径 AOP 过滤器）+ `DomainUserJsonConverter.Write` 标注 + D19A 分类修正 |
| **4.10.41** | 2026-10-01 | D19 AOT 三件套（ADR84 落地）——JIT 为主 + 诚实标注策略 + TrimAnalyzer 基线产出（D19A）；新增 D19A 清单文档 |
| **4.10.40** | 2026-10-01 | SG1a 空骨架早退点生成空壳 ProjectMetaContext（ADR85，消除 CS0103）+ 部署包 local-feed 机制（扩展侧方案 B） |
| **4.10.39** | 2026-10-01 | 分组聚合 API（F7，V5 候选转正）——`GroupByAsync`/`GroupCountAsync`/`GroupByAsync` 三方法（GROUP BY + ORDER BY + LIMIT 全下推，ADR15 决策 3 落地） |
| **4.10.38** | 2026-09-30 | `EntityUpdateBatchAsync` 游离实体批量更新失败修复（ADR83，XiaoShuTong G15）——DAC `UpdateBatchAsync` 改 SetSource 裸 IUpdate 路径（对齐 `UpdateColumnsBatchAsync`，公共 API 签名零变化） |
| **4.10.37** | 2026-09-29 | Core 解耦 Localization 编译期强依赖（ADR82）——`EnumDisplayNameAttribute(key)` 语言中性键契约替代 `[Display(ResourceType)]` + `FallbackFrameworkLocalizer.Get(key, culture)` + Core 零运行时依赖（Minor breaking：框架枚举外部反射 `[Display]` 不命中） |
| **4.10.36** | 2026-09-28 | SG3 GraphQL 字段名跟随 SG2 消歧（ADR81，XiaoShuTong G11）——`ApiMethodInfo` 契约加 `GraphQLField` 字段 + 消歧算法共享（无冲突项目零行为变化） |
| **4.10.35** | 2026-09-26 | GraphQL 通道登录会话激活失败修复（ADR80）——`WebSessionManager` 泛型门面缓存类型标签统一（`T=SessionInfo` 与读取路径一致，修复 HybridCache 类型敏感检查 miss） |
| **4.10.34** | 2026-09-22 | i18n 国际化 Phase 2 前端 TS 消费与贡献者（ADR79 采纳）——构建时发射器 `Localization.Gen`（resx→JSON + `keys.ts` + `FrameworkMessageKeys.g.cs`）+ `JsonFileLocalizationContributor` 热更新 + `I18nKeyDriftGateTests` 漂移守卫（`TKWF_I18N_001`） |
| **4.10.33** | 2026-09-19 | i18n 国际化 Phase 1（ADR31 采纳）——Localization 项目 + `IFrameworkLocalizer` 三接口 + `DomainException` MessageKey/MessageArgs + 错误码唯一事实权威收拢 + 枚举/校验双语化（breaking：text-matcher） |
| **4.10.32** | 2026-09-18 | 贡献者机制 A+ 阶段 4（V5 破坏性清理）——删旧特性/旧桥 + `CreateContributorInstances` 编译期实例化 + CTRB001-003 诊断码（A+ 4 阶段闭环） |
| **4.10.31** | 2026-09-18 | 贡献者机制 A+ 阶段 3——Permission/Feature 迁移接口判定（PERM001 锁步） |
| **4.10.30** | 2026-09-18 | 贡献者机制 A+ 阶段 2——旧桥转发 + SG 删 Menu override + ADR39 修订 |
| **4.10.29** | 2026-09-18 | 贡献者机制 A+ 阶段 1——`ContributorDescriptor` 四元组 + `Contributors` 单桥 + SG 接口判定骨架 + xCodeGen ContributorRegistry |
| **4.10.28** | 2026-09-17 | SignalNewJob flaky 根治残留——SignalProveStartedCeiling 3s→5s + CI 测试串行逐项目 |
| **4.10.27** | 2026-09-16 | D20 分析服务 Stage 1 框架侧落地——`TKW.Framework.Utility.Analytics` 核心 + `TKWF.Ext.Analytics` 集成层 + flint 模板注册表快照 |
| **4.10.26** | 2026-09-16 | SignalNewJob 测试 flaky 根治（信号证明与终态等待分离）+ D08 NuGet Trusted Publishing 迁移（OIDC） |
| **4.10.25** | 2026-09-15 | V5 破坏性变更收尾 F1-F5（ADR78 `InitializeAsync(IServiceProvider)` 断代升级）+ xCodeGen 中枢化完成 + dotnet tool 发布就绪（ADR77 商业许可）+ VEntity-Sql 静态产出 |
| **4.10.24** | 2026-09-15 | xCodeGen 活态文档生成缺陷修复 G9/G10——DOMAIN_MAP 收录 VEntity + 实体描述去占位（XiaoShuTong 问题单，Oracle PASS） |
| **4.10.23** | 2026-09-14 | xCodeGen 生成期可插拔校验阶段（ADR76 U3b）——`IValidationChecker` 快/重两档 + `ValidationRunner`，默认关闭零行为变化 |
| **4.10.22** | 2026-09-14 | DI001 扫描面信号驱动化（ADR74）+ DI003 扩展聚合遗漏诊断（ADR75）——编译期 DI 校验三件套闭环 |
| **4.10.21** | 2026-09-13 | DI 契约豁免 `[DiContractIgnore]`（ADR71）+ 方法级 ExposeRest 门控完成（ADR72） |
| **4.10.20** | 2026-09-13 | 方法级 ExposeGraphQL 接线——`[ApiExpose(ExposeGraphQL=false)]` 方法级生效（ADR70） |
| **4.10.4** | 2026-09-11 | SG 嵌套类型兼容修复（Roslyn `FullyQualifiedFormat` `+` 分隔误判）+ Oracle P1-1 CS1737 编译风险吸收（V5 前收尾清单 §二 #12） |
| **4.10.3** | 2026-09-11 | 跨命名空间同名 Controller resolver hintName 相撞修复（`SanitizeIdentifier(FullTypeName)` 全类型名消歧，V5 前收尾清单 §一 #11） |
| **4.10.2** | 2026-09-11 | DataService 纯实体 IQueryable 路径迁移方案 1（阶段②）——GraphQL SQL 级列裁剪对齐实体连接路径（ADR58 + D071 §二） |
| **4.9.92** | 2026-09-03 | 表结构同步调用面统一（ADR49）：SG 编译期 `EntityAssemblies` 清单 + EF Core 模型层修复，框架内置/扩展实体建表责任收敛到 `SyncTables` 单一门控 |
| **4.9.91** | 2026-09-03 | `TKWF.Tools` → `TKWF.Utility` 更名（ADR52）+ `TKWF.Cryptography` 并包 + Tag 算法回归 `TKW.Framework.Utility.Tags`（`TKWF.Ext.Tagging` 瘦身为存储扩展 V0.2.0） |
| **4.9.90** | 2026-09-02 | 配置字典回退 `Dictionary<string,string>`（ADR51）——撤销 V4.7.3 `List<ConfigEntry>` 连带改动 |
| **4.9.89** | 2026-09-01 | 事务特性查找正确性回归修复 + AOT 标注补齐（`[RequiresUnreferencedCode]`） |
| **4.9.88** | 2026-09-01 | 反射消除与 SG 化（三层原则落地）：SG 内零反射 + 事件热路径缓存 + AOT 标注 + 热路径反射缓存 |
| **4.9.87** | 2026-09-01 | 门控诊断文档更新：新增 `D18A` 诊断码总表 + ADR47/50 诊断码表 + 清理会话/门控调试刷屏 |
| **4.9.86** | 2026-09-01 | 会话持久化反序列化接口崩溃修复（`IDomainUser` 自定义 JsonConverter） |
| **4.9.85** | 2026-09-01 | 权威注册源上提（ADR47）+ 扩展机制编译期化（ADR48）+ 三层门控（ADR50）——领域自治 + 源头门控 |
| **4.9.84** | 2026-09-01 | 扩展模块引入门控（ADR46）：`TKWFEnabledExtension` 白名单 + `TKWF0020` 诊断 |
| **4.9.83** | 2026-08-31 | 会话上下文非泛型化收尾（ADR45）+ 泛型会话事件契约修复 + 两处回归缺陷修复 |
| **4.9.82** | 2026-08-31 | Obsolete 清理 + G06 事务章节按 ADR26 重写 + ADR 状态回填 |
| **4.9.79** | 2026-08-29 | Tagging 扩展包迁移（D17 模式 3）：标签服务迁出为 `TKWF.Ext.Tagging` |
| **4.9.78** | 2026-08-29 | 查询暴露开关统一（ADR40）+ 控制器接口命名统一（ADR41）+ VEntity 生成物收尾 |

> V4.9.76/77（扩展机制 Phase 3 配置结构验证 + 有状态扩展单例 + 系列收尾）为 v4.9.78 之前另一组扩展机制迭代，CHANGELOG 并入 v4.9.78 记录。

> 完整变更历史见 [TKWF CHANGELOG](https://github.com/LoongBa/TKW.Framework/blob/master/docs/CHANGELOG.md)。

## 关于 TKWF

**TKWF.Domain** 是一个面向 Agentic Engineering 的 .NET 10 领域驱动设计框架：

- **领域自治** — DomainUser 自持实例化，不依赖 DI 容器，杜绝串号
- **编译期 AOP** — Source Generator 编译期生成装饰器，零运行时反射
- **代码生成** — `[GenerateController]` → SG 自动生成控制器/接口/Resolver
- **多协议** — 一份 Service → GraphQL + REST + RPC 三端自动暴露
- **框架级 CQRS** — Entity 写模型 / VEntity 读模型类型级分离，EQR 统一查询入口，AutoQuery 消除 80% 查询 Service
- **REST 投影** — `?fields=User.Name` 嵌套属性选择，返回树形原结构（V4.9.12+）
- **安全体系** — AuthorityFilter + Role-based + Challenge-Response 登录
- **系统角色** — SystemActor 体系 + `scope.System` 系统作用域 API（V4.9.9+）
- **Agentic Skills** — 15 个框架级 Skills（设计→实体→业务→测试→前端→UI→发布），Agent 按 skill 分步完成开发
- **前后端一致** — ts-client（TS SDK）+ ts-client-mock（两级 Mock），C# 与 TS API 形态完全镜像

## V5.0 路线图

> V4.9.x 聚焦 Agentic Engineering 基础设施完善。V5.0 将在以下方向增强：

| 方向 | 状态 | 说明 |
|:--|:--|:--|
| 领域事件 + 扩展/插件机制 | 🔬 设计中 | 适配 .NET 10+ 及成熟项目经验，含动态加载。当前版本有 Tools 扩展概念但未框架级支持，将升级为完整机制 |
| 分布式 / 微服务 | 💬 讨论中 | 老版本基于自有架构，V5.0 将基于成熟项目重新设计实现 |
| Agent UI 组件库 | 📋 规划中 | MVC / Blazor WASM / HTML 三端 UI 组件，方便 Agent 提高 UI 开发效率 |

## 文档站点

在线文档：**[https://tkwf.loongba.cn](https://tkwf.loongba.cn)**（自定义域，经 Cloudflare；旧地址 loongba.github.io/TKWF.Docs 自动重定向）

### 文档章节

| 章节 | 说明 |
|:----|:------|
| [🚀 入门指南](docs/articles/getting-started.md) | 5 分钟创建第一个领域服务 |
| [🏗️ 框架概览](docs/articles/intro.md) | 核心概念与架构设计 |
| [🧩 DomainUser 详解](docs/articles/core-concepts/domain-user.md) | 领域自治核心机制 |
| [🪄 AOP 管线](docs/articles/core-concepts/aop-pipeline.md) | AOP 静态拦截与自定义 Filter |
| [⚙️ 代码生成](docs/articles/core-concepts/code-generation.md) | SG#1~#4 管线详解 |
| [🔐 认证与授权](docs/articles/security/authentication.md) | Challenge-Response 登录 + AuthorityFilter |
| [🌐 GraphQL 传输](docs/articles/transport/graphql.md) | HotChocolate 16 集成 |
| [🔗 REST 传输](docs/articles/transport/rest-minimal-api.md) | Minimal API 集成 |
| [📡 RPC 远程调用](docs/articles/transport/rpc.md) | ApiClient 远程过程调用 |
| [🔌 集成指南](docs/articles/integration/web.md) | Web / Blazor / MAUI / FreeSql |
| [📦 客户端 SDK](docs/articles/client/api-client.md) | 强类型 RPC 客户端 |
| [⚙️ 配置参考](docs/articles/advanced/configuration.md) | 完整配置选项 |
| [✨ 最佳实践](docs/articles/advanced/best-practices.md) | 架构建议与反模式 |
| [📚 API 参考](https://tkwf.loongba.cn/api/) | 自动从 XML 注释生成（构建时 DocFX metadata 产出，不入库） |

## 本地构建

```shell
# 1. 获取源码（需要 PAT 或从本地复制）
git clone https://github.com/LoongBa/TKW.Framework.git src/TKW.Framework
dotnet build src/TKW.Framework/TKW.Framework.sln

# 2. 安装 DocFX
dotnet tool install -g docfx

# 3. 构建文档
docfx docs/docfx.json

# 4. 预览
docfx docs/docfx.json --serve
```

## 部署

GitHub Actions 自动部署到 `gh-pages` 分支。每次推送 `main` 时自动构建并发布到 GitHub Pages。

## 贡献

文档内容位于 `docs/articles/` 目录，欢迎提交 PR 改进文档质量。

## 许可证

**文档内容**采用 [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)（署名-非商业性使用 4.0 国际）——允许免费学习、引用、翻译、做衍生，但须署名，且禁止商业性使用。

**代码示例**（`docs/articles/` 中的 C#/TS 代码片段）为 TKWF 框架使用演示，框架本身遵循 TKW.Framework 仓库的许可条款。

© LoongBa / TKWF 团队
---

## 快速开始（消费方）

> 只需一条命令：下载部署包 → 解压 → 设置环境变量 → 验证。

```powershell
irm https://tkwf.loongba.cn/install.ps1 | iex
```

离线安装（已下载 zip）：

```powershell
.\install.ps1 -FromZip F:\downloads\TKWF-v4.10.122.zip
```

指定目录/版本：

```powershell
.\install.ps1 -Version v4.10.122 -Destination D:\Tools\TKWF
```

安装脚本会：
1. 检查 .NET SDK 10+（缺失提示下载页）
2. 解压部署包到 `%LOCALAPPDATA%\TKWF\<版本>`（可指定）
3. 写入 **User 级** `TKWFDeployPath`（无需管理员，新终端生效）
4. 校验四大件（refs / props+targets / xCodeGen / scaffolding）
5. 打印 new-solution 下一步命令

安装完成后新建项目：

```powershell
& "$env:TKWFDeployPath\xCodeGen\xCodeGen.Cli.exe" new-solution -n MyApp -m WebApi -t InMemory -r Dll
```

> **架构说明**：项目只依赖 `TKWFDeployPath`，**不需要**框架源码仓。`Directory.Build.props` 的
> `TKWFSourceRoot` 优先取 `$(TKWFDeployPath)`，仅当未设置时才回退同级 `_TKWF`（框架开发者形态）。