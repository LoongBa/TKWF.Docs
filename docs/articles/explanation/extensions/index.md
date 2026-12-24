---
title: 扩展子系列：有哪些扩展
description: TKWF 扩展机制子系列索引：扩展模块一览（V4.9.80 起独立仓库 TKWF.Extensions，独立版本演进）
---
# 扩展子系列：有哪些扩展

> TKWF 扩展机制子系列（每扩展一篇）。扩展在公开仓库 [`TKWF.Extensions`](https://github.com/LoongBa/TKWF.Extensions)，独立版本（v0.1.0+）。
> 设计依据：D17 扩展机制（业务模块全景见扩展仓库总览）
> 各扩展独立版本演进；**事实来源：扩展仓库 `git tag --list` 已发布 tag**（版本列一律按"已发布 tag"口径，不含功能线领先值）。本表按扩展仓库机器可读目录 **catalog v1**（`catalog/v1/index.json`，快照 2026-12-25.1）逐条对齐——目录含 64 个独立包（37 主包 + 15 Abstractions + 11 平台网关库 + 1 工具包）；4 个 preview 包尚未打 tag。⚠️ WEB 概览 README 一览表**常滞后于实际 tag**（曾实测 18 行落后）——表中版本以本仓库与扩展仓 tag 交叉核对为准，README 仅作入口。

| 扩展 | 版本 | 说明 | 指南（扩展仓库） |
|:-----|:-----|:-----|:-----|
| **Permissions**（权限） | V0.9.10 | 细粒度权限定义 / fail-closed 检查 / 编译期权限名校验（PERM001）/ 多用户批量权限检查（`IPermissionBatchChecker`）/ 领域自治整改（v4.10.53：Store 概念废弃 + 守卫工厂）+ **暴露面收敛（V0.9.8/0.9.9：GEN007/WARN007 根治 + ADR129 回退纯 ExcludeMethods——SG1b fallback 过滤链单源修复）** | [本地文章](./permissions.md) · [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Permissions/权限扩展-使用指南.md) |
| **Permissions.Abstractions** | V0.2.2 | 权限契约抽象（`IPermissionChecker`/`RequirePermission`/`IRoleProvider`；**V0.2.2 补标 `IDomainService`**——对齐 `User.Use<T>()` 解析 + `AddConstructibleService` 注册形态） | —（并入 Permissions） |
| **Permissions.Validation** | V0.8.0（规则集）／0.1.1（包线） | 扩展侧 PERM001 DiagnosticAnalyzer（从内核移除耦合）；`IsPackable=false` 从不发布独立包（源码 ProjectReference 接线），V0.8.0 为规则集功能线版本 | —（并入 Permissions） |
| **Identity**（身份） | V0.7.0 | 用户 / 角色 / 用户角色分配 + PasswordHasher 凭据验证；`GetRolesAsync` VEntity 跨表 JOIN + **REST 直接暴露（`UserRoleViewQueryService`）** + 领域自治整改 + 表名前缀批次（`TKWF_` 前缀，v4.10.66） | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Identity/身份管理扩展-使用指南.md) |
| **Account**（账户） | V0.6.0 | 账户锁定 + 密码重置 + 登录历史与异常检测 + 依赖倒置（SecurityLog 契约改引 Abstractions）+ 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Account/账户管理扩展-使用指南.md) |
| **Account.Abstractions** | V0.1.2 | 账户契约抽象（`IAccountPasswordManager` 等——ADR48 D7 依赖倒置，零框架引用纯 BCL） | —（并入 Account） |
| **AuthCenter**（认证中心） | V0.21.0 | 认证中心——令牌体系（手写 RS256 JWT + kid 轮换 + 黑名单落库 + Refresh rotation + TokenVersion）/ 认证矩阵 Provider（短信 + 微信 + **密码**）/ 登录保护 / 票据换令牌（PKCE）/ 身份适配层 / 跨系统映射 / 平台凭证（AES-GCM）+ **内建标准对内端点（V0.6.0）+ E4 密钥管理（V0.7.0）+ 认证 API 补全与票据绑定（V0.8.0）+ 身份域重构与密码能力（V0.9.0）+ 外部 IdP 桥接（V0.9.2/0.9.3）+ 外部身份联邦 Phase1 适配（V0.9.4，ADR107）+ 外部 IdP 票据 SPA 兑现（V0.10.0/0.10.1）+ 端点契约化 B3a/B3b（V0.12.0：`MapGenerated` 生成化 + `ErrorResponse`→RFC 9457 `ProblemDetails` + 9 门面契约下沉 + 11 端点 `[ApiExpose]` + `DeclareEndpoints`）+ 业务兑票端点（V0.14.0：`/login/ticket/redeem` 纯兑票返 payload，不建会话不发 token + F1 类型化守卫闭环）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/AuthCenter/认证中心-使用指南.md) |
| **AuthCenter.Abstractions** | V0.5.0 | 认证中心契约抽象包（wire DTO + 12 端点契约切片 + 外部 IdP 桥接/会话契约；主包零 `[ApiExpose]`，逐端点门控） | —（并入 AuthCenter） |
| **AuthSurface**（授权面） | V0.5.0 | 授权面（AuthCenter 集成闭环，2026-10-07 立项）——跨扩展授权组合面（视图表名对齐 `TKWF_AuthGrant`，双扩展测试白名单）+ **档案面能力承接（V0.2.0：UserCenter DTO 归 AuthSurface 主包）**+ **软禁用（V0.2.1）**+ **批次管理端与码侧契约（V0.3.0：T-0~T-8——管理端批次查询 + 码侧契约对齐）**；与档案面划界（**不实现两 Source 契约**，前置裁定 2026-10-07） | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/授权面/授权面扩展-使用指南.md) |
| **TrustCenter**（信任中心） | V0.4.0 | 认证体系**三层架构**的**应用间信任中枢**（纯信任内核）——应用注册（`SsoClientEntity` origin 白名单 + scope + AES-GCM credential + per-channel HMAC）/ **token2 手写 ES256 独立密钥域 + kid 轮换 + JWKS**（与 AuthCenter RS256 完全独立）/ accesscode（120s 原子 CAS + SHA256 + PKCE + **安全数据投递增强**——Payload AES-GCM 密文落库）；契约在 `TrustCenter.Abstractions`；v4.10.70 `SymmetricKeyProviderKeys.TrustCenter` 框架适配 + **外部身份联邦 Phase1 E1-E3 适配（V0.2.1，框架 v4.10.74 ADR107 配套）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/TrustCenter/信任中心-使用指南.md) |
| **Federation**（联邦互联） | V0.19.0 | 认证体系**三层架构**的**对外连接层壳**——平台 IdP 连接 + 编排 + `/feberation/*` 路由 + **渠道关注关系域（V0.11.0：`IFollowStateService` + `FollowEventEntity`/`FollowStateEntity` + 免登入口）**：`ISsoChannel` 集合编排（`ISsoLogin`/`ISsoChannelFactory`，契约在 TrustCenter.Abstractions）/ **`FederationWebExtension`**（含 B 守卫——`{prefix}/login` 的 before-authentication 保护）/ 多通道设施（`IChannelRegistry` 系列 + `SsoChannelRegistryEntity`）+ **外部 IdP 桥接（借道 Federation——AuthCenter 微信双源 Provider/ApiClient 提供）+ 外部身份联邦 Phase1 E1-E3 适配（V0.7.1，框架 v4.10.74 ADR107）+ oauth 装配层修复（V0.19.0）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Federation/联邦互联-使用指南.md) |
| **TrustCenter.Abstractions** | V0.4.0 | 信任中心契约包（`ISsoChannel`/`ISsoLogin`/`ISsoChannelFactory` 等——认证体系三层架构契约，Federation 消费，ADR48 D7 依赖倒置） | —（并入 TrustCenter） |
| **Federation.Oidc** | V0.1.0-0.3.1 | 通用 OIDC 通道基座（M1）——OIDC authorization_code 流封装 + 发现文档/密钥集处理 + ChannelAlias 对外别名双键 | —（并入 Federation） |
| **Federation.Google / Federation.Microsoft** | V0.1.0-0.3.1 | Google / Microsoft 平台网关（M2）——OAuth/OIDC 认证通道 + 平台 API 封装 | —（并入 Federation） |
| **Federation.DingTalk / Federation.WeCom** | V0.1.0-0.4.2 | 钉钉 / 企业微信平台网关（M3/M4）——`DingTalkApiClient` / `WeComApiClient` 出站链 + OauthChannel + **I2-2 契约跟进（V0.4.2）** | —（并入 Federation） |
| **Federation.WeChat** | V0.1.0-0.19.2 | 微信公众平台连接器（平台网关库——纯库无装配无持久化，方向对外接微信 IdP）：`WeChatApiClient` 出站 + 双通道（`WeChatOauthChannel`/`WeChatEventChannel`）；**验签纵深防御（V0.3.1）** + 外部身份联邦 Phase1 适配（0.16.x）+ **sub_button 双形状修复（V0.17.1：`WeChatSubButtonListConverter` Read 双形状归一）+ RawXml 逃逸口（V0.4.2）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Federation.WeChat/微信公众平台连接器-使用指南.md) |
| **Federation.QQ** | V0.1.0-0.4.1 | QQ 互联连接器（平台网关库——出站-only 精简形态，N3 落地）：`QqApiClient` 出站链 + redirect_uri 一致性 + 用户级 token 不缓存 | —（并入 Federation） |
| **Federation.Alipay** | V0.1.0-0.3.1 | 支付宝开放平台连接器（平台网关库——**出站-only + RSA2 双向签名**，N4 落地）：`AlipayApiClient` 出站（`alipay.system.oauth.token` + `alipay.user.info.share` + refresh 续期 + `BuildAuthorizeUri`） | —（并入 Federation） |
| **Federation.Abstractions** | V0.7.0 | 联邦通道编排**契约抽象包**（V0.1.0 首发，2026-10-18 裁定从 Federation 主包收口）——`IChannelRegistry`/`IChannelSource`/`ChannelConfig`/`IEventReplyHandler`/`IEventOrchestrator`；**V0.2.0：`ISsoChannel` 与关注域契约**；namespace 保持 `TKWF.Ext.Federation`；零实体零 SG1 零 Initializer | —（并入 Federation） |
| **Federation.WeChat.MessageGateway** | V0.1.1 | 微信公众号消息网关**核心判定运行库**（纯逻辑零实体零持久化零 DI——`WeChatMessageRouteRuleMatcher` 路由判定 / `WeChatMessageIdempotencyKeyBuilder` 幂等键 / `WeChatMessageForwardDecider` 转发决策与降级链 / `WeChatCircuitBreaker` 熔断状态机）；被 `WeChatOperations` 消费 | —（并入 WeChatOperations） |
| **WeChatOperations**（公众号运营） | V0.12.0 | 微信公众号运营扩展（实体型）——渠道配置（凭证 AES-GCM 密文）/ 素材库 / 全消息类型回复规则 / 菜单快照与版本发布链 / 订阅统计 / 交互与发布日志 + 6 门面 + `WeChatOperationsReplyHandler` 二级分发 + DB/Options 两源并存 + 消息网关集成（V0.2.0）+ **端点生成化（V0.4.0：8 门面 public + `[GenerateController]` 锁 `/api/wechat-ops/*`）** + 订阅统计派生改造（V0.5.0：实体 12→11，委托关注域 `IFollowStateService`）+ 网关 REST 端点补全（V0.7.0+：`/gateway/*` 9 端点 + FeatureManagement 总开关 DB 化）+ **WARN009 契约形状纠正（V0.10.0）+ 反向治理 3 方法补 REST（V0.10.1：DMP AdminUI CS1061 裁决落地，端点总表 22→25）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/WeChatOperations/微信公众号运营扩展-使用指南.md) |
| **WeChatChannels**（微信通道底座） | V0.1.2 | 微信公众号**通道底座扩展**（2026-11-05 拆分下沉——平台模式装配，零运营依赖）：通道配置实体（`TKWF_WeChatChannelConfig`，凭证 AES-GCM 密文 + 四唯一键）/ `IChannelConfigService` 门面 / DB 凭证解析两源并存 / 非可 Web 扩展形态（REST `/api/wechat-channels/channels`，SG2 按 ADR47 生成控制器）/ DB-per-tenant 永久边界 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/WeChatChannels/微信通道底座-使用指南.md) |
| **WeChatChannels.Abstractions** | V0.1.2 | 微信通道底座**契约抽象包**（`IChannelConfigService : IDomainService` + `SaveChannelRequest`/`SaveChannelResponse` wire DTO + `WeChatChannelConfigDto`）；零实体零 SG1 零 Initializer；`WeChatOperations` 经本包消费通道（L2 只引契约） | —（并入 WeChatChannels） |
| **MFA**（多因素认证） | V0.4.3 | 第二因素验证服务——TOTP（RFC 6238 自研零第三方）+ SMS 双方法 + 挑战票据（一次性 TTL + 单次消费防重放）+ 尝试频控 + 恢复码；**独立扩展零依赖**；secret AES-GCM 密文落库 + **E4 密钥管理抽象（V0.2.0，keyed DI ADR96）+ `IRateLimitCheck` 注入（V0.2.1）+ 安全加固（V0.3.0）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/MFA/MFA多因素认证-使用指南.md) |
| **SmsCode**（短信验证码） | V0.1.0 | 短信验证码引擎（实体型，2026-11 立项 M1-M4 闭环）——**手机号持有权验证**原语（发送/校验/频控/落库/单次消费/失败作废）：`ISmsCodeService` 门面 + `VerificationCodeEngine`（CSPRNG 码生成 / SHA256 散列 / FixedTimeEquals 比对 / 滑动窗口频控 / 单次消费 CAS）/ 场景注册表（v1 闭集 `login`）/ `ISmsSender` SPI + `ISmsCodeScopeResolver`；**不含登录编排**（归消费方）；Captcha 门禁内联（可空依赖 L2）；频控键独立前缀 `smscode:`（严禁复用 AuthCenter `sms-ip:` 桶） | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/SmsCode/SMS%E9%AA%8C%E8%AF%81%E7%A0%81%E6%89%A9%E5%B1%95-%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md) |
| **Sms.Abstractions / Sms.TencentCloud / Sms.Aliyun** | 未发布（preview） | 短信投递契约 + 腾讯云/阿里云提供方（`ISmsTransport`，零第三方 SDK 纯 HttpClient；`TKWF.Sms.*` 为平台库非扩展） | —（并入 AuthCenter 指南） |
| **SmsCode.Abstractions** | 未发布（preview） | 短信验证码契约包 | —（并入 SmsCode） |
| **Captcha**（人机验证） | V0.1.0 | 人机验证模块（纯内存型，零实体零持久化，2026-11 立项 M4 完成）——`ICaptchaProvider` SPI + 本地图形 `ImageCaptchaProvider`（随机 4-6 位无歧义码 → SHA256 散列 → **SVG 载荷零第三方依赖**）+ `ICaptchaService` 门面（Issue IP 频控 + 全局开关 **fail-closed**）+ in-memory 挑战态（TTL 5min/答错上限 3/成功即消费/per-challengeId 自锁）；**场景无关**（哪些场景要门禁归消费方注册表）；扩展零端点（wire 契约归消费方端点层） | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/SmsCode/SMS%E9%AA%8C%E8%AF%81%E7%A0%81%E6%89%A9%E5%B1%95-%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md) |
| **Captcha.Abstractions** | V0.1.0 | 人机验证契约包（`ICaptchaProvider` SPI 与挑战态契约） | —（并入 Captcha） |
| **Navigation**（导航/菜单） | V0.1.2 | 菜单数据模型 / 贡献机制 / 权限过滤 | [本地文章](./navigation.md) · [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Navigation/导航扩展-使用指南.md) |
| **Navigation.Abstractions** | V0.1.0 | 导航契约抽象（`IMenuContributor`/`MenuItemDefinition` 等——ADR48 D7） | —（并入 Navigation） |
| **UI.Abstractions** | V0.1.1 | 表现层页面装配契约包（`IPageContributor`/`PageDescriptor`——纯元数据函数，SG1b 收集 → 领域白名单聚合） | —（并入 UI 技能） |
| **AuditLogging**（审计） | V0.10.0 | 审计日志 FreeSql 存储 + SG1 实体 + 查询 API + 统计聚合 + 保留天数清理 + 管理 API + 聚合 SQL 下推 + 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/AuditLogging/审计日志扩展-使用指南.md) |
| **AuditLogging.Abstractions** | V0.2.2 | 审计契约包（`IAuditLogQueryService`/`IAuditLogAnalyticsService`/`IBusinessAuditWriter`/`AuditActor`/`AuditTarget`） | —（并入 AuditLogging） |
| **AuditLogging.Web** | V0.1.0 | 审计业务读面 Web 端点（业务审计受控 REST——列表安全 DTO + 受控详情；opt-in，仅引 AuditLogging.Abstractions） | —（并入 AuditLogging） |
| **Settings**（设置） | V0.3.1 | 全局/用户级配置持久化 + 分层读取 + **领域自治整改（V0.3.0：删伪 Store + SettingManager 继承 DomainServiceBase + AddConstructibleService）+ 配置分层倒查删死字段（V0.3.1）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Settings/设置管理扩展-使用指南.md) |
| **BlobStoring**（二进制存储） | V0.3.1 | 本地文件系统存储 + FreeSql 记录 + FileStream 流式下载 + **路径穿越修复（V0.3.1）** + 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/BlobStoring/二进制存储扩展-使用指南.md) |
| **BlobStoring.Abstractions** | V0.1.1 | Blob 存储契约（`IBlobStorageService`/`BlobInfo`/`BlobStoringOptions`，ADR50 依赖倒置） | —（并入 BlobStoring） |
| **Emailing**（邮件） | V0.3.0 | SMTP/MailKit 发送 + FreeSql 发送记录 + 指数退避重试 + 领域自治整改（域作用域警示）；契约抽取至 `.Abstractions` | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Emailing/邮件发送扩展-使用指南.md) |
| **Emailing.Abstractions** | V0.1.1 | 邮件发送契约（`IEmailSender`/`EmailMessage`，ADR48 D7 依赖倒置） | —（并入 Emailing） |
| **DataDictionary**（数据字典） | V0.3.0 | 数据字典集中管理（定义 + 项 + 按编码查询）+ VEntity 读模型联邦（`vw_DictionaryItemView`）+ 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/DataDictionary/数据字典扩展-使用指南.md) |
| **Tagging**（标签存储） | V0.4.6 | 标签存储扩展（算法回归 `TKW.Framework.Utility.Tags`；AC 自动机 `DictMatch` 批量匹配）+ 聚合 SQL 下推 + 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Tagging/标签服务扩展-使用指南.md) |
| **PrintTemplates**（打印模板） | V0.3.0 | 打印模板引擎与版本化（Scriban 沙箱渲染 + Draft/Active/Archived 生命周期）+ VEntity 化 + 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/PrintTemplates/打印模板扩展-使用指南.md) |
| **Metrics**（指标引擎） | V0.3.0 | 业务指标计算引擎（规格文档驱动复合指标；核心计算在 `TKW.Framework.Utility.Metrics`）+ 指标结果持久化 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Metrics/指标扩展-使用指南.md) |
| **Analytics**（分析服务） | V0.1.1 | 业务分析服务（spec 文件驱动 + flint 单一真相 JsonDocument——D20 Stage 1 骨架，v4.10.27 框架核心 + 本包集成层）+ **DI003 豁免（V0.1.1：`AnalyticsQueryService` 标 `[DiContractIgnore]`——纯运行时扩展无 SG1 实体聚合通道，消费方编译 DI003 Warning 误报闭环）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Analytics/Analytics分析服务-使用指南.md) |
| **Dashboard**（仪表盘） | V0.1.3 | 仪表盘数据服务（Metrics 展示层——JSON 描述符 + Widget 数据查询） | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Dashboard/仪表盘扩展-使用指南.md) |
| **DataPort**（导入导出） | V0.2.0 | 数据导入导出（核心运行库 + MiniExcel Provider + SG1 持久化；FileHash 幂等）+ **幂等与锁死治理（V0.1.5）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/DataPort/数据导入导出扩展-使用指南.md) |
| **Notifications**（通知中心） | V0.8.0 | 站内通知收件箱 + 订阅 + 事件驱动通知 + 多通道路由（UseChannels/Email）+ 用户偏好路由 + 逐用户权限门控 + SignalR 实时推送通道 + **通知本地化（V0.5.0）+ REST 直接暴露（V0.5.0：`UserNotificationViewQueryService`）+ 领域自治整改（V0.6.x）+ 表名前缀批次（V0.6.2）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Notifications/通知中心扩展-使用指南.md) |
| **Notifications.SignalR** | V0.2.0 | 通知中心 SignalR 实时推送通道（独立包——Hub 类型锚 + best-effort 推送 + 端点映射；`FrameworkReference` 共享框架零 NuGet；服务端非 UI） | —（并入 Notifications） |
| **BackgroundJobs**（后台任务持久化） | V0.4.1 | 执行历史 `JobExecution` + 业务结果 `JobResult` 追踪 + 历史清理 + **周期调度接口 `IRecurringBackgroundJobManager`（v4.10.54 ADR91）** + 领域自治整改（`JobExecutionRecorder` 泛型化） | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/BackgroundJobs/后台任务持久化扩展-使用指南.md) |
| **BackgroundJobs.Quartz** | V0.1.1 | Quartz AdoJobStore 一键封装（`UseTkfwAdoJobStore` 12 表自动建表/集群配置） | —（并入 BackgroundJobs） |
| **HealthCheck**（健康检查） | V0.3.0 | 系统健康探测（net10 HealthChecks + `/health` 端点 + 内置 DB 探针 `AddDatabaseHealthCheck<T>`）+ 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/HealthCheck/健康检查扩展-使用指南.md) |
| **RateLimiting**（限流） | V0.3.1 | Web 层限流接线（AddRateLimiter + IP/用户分区 + 429/Retry-After；与 Domain `[RateLimit]` 双层防护）+ 领域自治整改 + **点检查原语 DB Provider（V0.3.0：`SqlCountRateLimitCheck`——`TKWF_RateLimitCounter` 计数表 + ADR89 CAS 原子递增，消费方显式注册）** | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/RateLimiting/限流扩展-使用指南.md) |
| **SecurityLog**（安全日志） | V0.5.2 | 安全事件日志（登录/登出/改密/重置/锁定/注册/挑战 + IP/UA + 异常检测聚合 + 保留天数清理）+ 契约拆包（Abstractions）+ 聚合 SQL 下推 + 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/SecurityLog/安全日志扩展-使用指南.md) |
| **SecurityLog.Abstractions** | V0.1.1 | 安全日志契约抽象（`ISecurityLogStore`/`ISecurityLogQueryService`/`ISecurityLogAnalyticsService` + DTO/Options） | —（并入 SecurityLog） |
| **Approval**（审批流） | V0.4.0 | 轻量审批引擎（流程定义/实例/任务三实体 + 状态机 + 或签/会签 + 委派/加签/抄送/超时自动处理 + 完成事件回调）+ 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Approval/审批流扩展-使用指南.md) |
| **OrganizationUnit**（组织单元） | V0.5.0 | 树形部门/团队/分组（物化路径 Level/Path + 循环防护/删除保护 + 用户关联 + 事务包裹）+ VEntity 化/下推 + 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/OrganizationUnit/组织单元扩展-使用指南.md) |
| **Calendar**（日历排程） | V0.4.0 | 日历/事件 CRUD + 重复规则子集（DAILY/WEEKLY/MONTHLY/YEARLY + 月末钳制）+ occurrence 查询 + UTC 契约 + 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/Calendar/日历排程扩展-使用指南.md) |
| **FileManagement**（文件管理） | V0.4.1 | 目录树 + 文件元数据 SHA256/去重 + 文件版本化/配额 + 用户级配额 + 并发上传竞态加固 + 上传 10 步安全链 + 依赖倒置 BlobStoring.Abstractions + 领域自治整改 + 表名前缀批次（V0.4.1） | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/FileManagement/文件管理扩展-使用指南.md) |
| **FeatureManagement**（功能管理） | V0.5.0 | 特性开关（接口判定编译期定义 + Provider 链分层值 + IFeatureChecker + 复杂 ValueType 类型化读写 + 变更事件分布式广播 + 管理 API）+ 领域自治整改 | [指南](https://github.com/LoongBa/TKWF.Extensions/blob/main/docs/FeatureManagement/功能管理扩展-使用指南.md) |
| 扩展机制总览 | ✅ 已发布 | [扩展机制：如何使用](./usage.md) · [如何开发扩展](./development.md) | 三层分离、扩展契约、三钩子、Abstractions 依赖倒置 |

> **门控体系（现行）**：扩展模块以 `[TKWFEnabledExtension]` 白名单启用（ADR46）+ 权威注册源上提（ADR47）+ 编译期实例化（ADR48 D4 + D7 Abstractions 依赖倒置）+ 三层门控（ADR50 `TKWF0030-33`）；扩展禁用时跳过 Warning 级门控（`SourceExtension`），DI 依赖由 `TKWF_DI001` 编译期校验。详见 [门控机制](../gates.md)。
>
> **依赖声明（现行）**：扩展间依赖以编译期 `ProjectReference` 表达；框架不提供运行时能力发现（ADR37 决策 5）。
>
> **Tagging 定位（现行）**：标签算法（分词/匹配/流水线 + `ITagService`/`TagService`）在 `TKWF.Utility`（`TKW.Framework.Utility.Tags`）；`TKWF.Ext.Tagging` 只做标签存储。
>
> **贡献者机制（现行）**：Permission/Menu/Feature 三套贡献者以**实现接口**声明（`IPermissionDefinitionContributor`/`IMenuContributor`/`IFeatureDefinitionContributor`，SG1 接口判定），实例化经 `CreateContributorInstances(targetKind)` 编译期完成。详见 [权限扩展](./permissions.md) / [导航扩展](./navigation.md)。
>
> **领域自治（现行）**：构造注入门控 `DI004`（禁止构造注入域服务）+ `DI005`（契约缺口）；域服务经 `AddConstructibleService` 门面注册，禁止 Store 伪 DataService；守卫工厂用 `TryAddEnumerableConstructible`（ADR92）。
>
> **周期调度与测试辅助（现行）**：后台作业周期调度 `IRecurringBackgroundJobManager`（Unix 5-field cron，ADR91）+ 框架测试辅助 `BindTestScope`/`AssertConstructible`。
>
> **认证体系三层架构（现行）**：**AuthCenter（身份）→ TrustCenter（信任）→ Federation（连接）**——**AuthCenter**（认证中心：令牌/认证矩阵 Provider/身份适配/内建端点/E4 密钥管理/密码策略/外部 IdP 桥接/外部身份联邦 Phase1 适配）/ **TrustCenter**（纯信任内核：应用注册 + token2 ES256 + accesscode + 安全数据投递）/ **Federation**（对外连接层壳：平台 IdP 连接 + `/feberation/*` 路由 + 多通道设施）/ Federation.{平台}（Oidc/Google/Microsoft/DingTalk/WeCom/WeChat/QQ/Alipay 平台网关库）/ Utility.OAuthClient（OIDC 原语引擎）；**AuthSurface**（授权面，承接档案面能力）；外部身份联邦 Phase1 与会话绑定守卫 D1-D5（ADR107）；框架实体表统一 `TKWF_` 前缀。

> 引用源文档：D17 扩展机制 · G17A（设计扩展模块）/ G17B（使用扩展模块）· 各扩展指南在 [`TKWF.Extensions`](https://github.com/LoongBa/TKWF.Extensions)（V4.9.80 起）· 扩展模块版本一览以扩展仓库 README 为准
