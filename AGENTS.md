# Sisyphus 工作规则（TKWF.Docs）

> 本文件记录 Sisyphus 在 TKWF.Docs（public 文档站项目）中的持续维护职责与规则。
> 完整版（含私有仓库路径、内部目录结构）见 `_TKWF/docs/TKWF.Docs_设计文档/AGENTS_Docs.md`。

---

## 一、文档站设计方案维护规则

### 1.1 文档位置

| 项 | 值 |
|:---|:---|
| **方案主文档** | `../_TKWF/docs/TKWF.Docs_设计文档/TKW.Framework-文档站设计方案.md`（文件名固定，版本在头部元数据维护） |
| **设计方案变更记录** | `../_TKWF/docs/TKWF.Docs_设计文档/变更记录/V1.x.x-变更记录.md` |
| **内容变更记录** | `docs/变更记录/V4.9.x-内容对齐记录.md` |
| **对齐 TKWF 版本** | 以 `_TKWF/docs/CHANGELOG.md` 为准 |

> `../_TKWF/` 是私有仓库，方案文档存在此处避免公开。

> **扩展模块文档跟踪位置（V4.9.80 起扩展独立仓库）**：
> - 扩展模块事实来源：`../_TKWF.Extensions/README.md`（扩展一览表：版本/状态/README/指南链接）与 `../_TKWF.Extensions/docs/`（各扩展使用指南）
> - 主仓库 `../_TKWF/docs/G17A-设计扩展模块-使用指南.md`（作者视角）/ `G17B-使用扩展模块-使用指南.md`（消费方视角）为**通用扩展机制指南**，非具体扩展指南
> - 扩展模块开发方案/ADR/总览跟踪仍在主框架私有 `../_TKWF/docs/03_扩展模块/`
> - 同步扩展相关站点文章时，先核对 `_TKWF.Extensions` 仓库（README + docs），再核对主仓库 D17/G17A/G17B

### 1.2 版本管理规则

- **设计文档版本**与 TKWF 框架版本**无对应关系**
- **大版本**（V1→V2）：结构性重构时升级，旧版本备份到 `../_TKWF/docs/TKWF.Docs_设计文档/_Archive/V{n}/`
- **子版本**（V1.0→V1.1）：新增章节/内容调整时升级，文件名固定，旧内容只存 git 历史
- **修订**（V1.0→V1.0.1）：错别字/格式/术语修正，直接修改文件头部元数据

### 1.3 变更记录模板

每种子版本迭代完成后，在 `变更记录/` 下新建 `V1.x.x-变更记录.md`，内容结构：

```markdown
# TKWF.Docs 变更记录 — V1.x.x
> 对齐 TKWF：V4.9.x · 日期：YYYY-MM-DD · 状态：已实施/已审核/已发布
> 前置版本：V1.x.y（日期）

## 一、本次变更（新增/修改/删除 表格）
## 二、涉及文件（文件路径 + 变更类型）
## 三、变更背景（如适用）
## 四、审核记录
## 五、遗留事项
```

### 1.4 维护检查清单（每次会话开始/结束时检查）

- [ ] 方案主文档版本号是否与最新版本一致
- [ ] 是否缺少最近一次子版本迭代的变更记录
- [ ] 大版本切换时是否完成 `_Archive/V{n}/` 备份
- [ ] 术语是否与 TKWF CHANGELOG 同步
- [ ] 版本号/功能点是否以 `_TKWF` 源码与 `docs/CHANGELOG.md` 为准核对

### 1.5 设计文档目录存放规则

所有非公开设计文档统一保存到 `../_TKWF/docs/TKWF.Docs_设计文档/`，不进公开仓库。目录结构：

```
_TKWF/docs/TKWF.Docs_设计文档/
├── TKW.Framework-文档站设计方案.md          # 主方案文档
├── 变更记录/                                # 设计方案自身迭代的变更记录
├── 竞品分析/                                # 竞品对标、市场调研
├── 架构评审/                                # Oracle 架构评审结论
├── 内容策略/                                # 文档站内容规划、信息架构设计
├── 用户研究/                                # 用户反馈、使用场景分析
├── _Archive/                                # 旧大版本归档
├── AGENTS_Docs.md                           # 本规则完整版（含私有信息）
└── ...
```

产品规划类文档（如 V5 国际化规划）存 `01-产品规划/V{版本}/`，不进 `TKWF.Docs_设计文档/`。

---

## 二、TKWF.Docs 站点维护规则

> **单一事实来源原则**：所有内容以 `_TKWF` 仓库为准，依赖关系不可颠倒。

### 2.0 依赖方向（强制）

```
_TKWF（源码 + docs/ 源文档）  ←——— 唯一事实来源 ———  TKWF.Docs（展示/衍生层）
```

- `_TKWF` 是权威来源，TKWF.Docs 是衍生层，不得自创事实
- 更新顺序：`_TKWF` 先变 → 本仓库后同步
- 引用方式：引用 `_TKWF/docs/` 下的 D/G/T 编号，不引用本仓库转述作为依据
- 内容冲突时以 `_TKWF` 源码 + 源文档为准

### 2.1 构建与发布规则

- 文档站基于 DocFX（`docs/docfx.json`），构建 `articles/**`、`api/**`、`toc.yml`、`index.md`
- **API 参考由 `metadata` 段在构建期生成，不入库**（`docs/api/` 已 gitignore；`toc.yml` 也不再跟踪）——`metadata.src.files` 的 glob 与框架仓目录结构强耦合，现行口径是**四个顶层目录通配**：`_Framework/**`、`_Domain.Api/**`、`_Domain.ApiService/**`、`_Domain.Infrastructure/**`（另加 `_Domain.SG/CodeGeneration.Abstractions/**` 以补齐项目引用解析）。框架侧若改动**顶层目录名**必须同步改 glob，否则静默退化为"零项目匹配 → API 文档全空（线上 `/api/` 404）"。自检：`docfx metadata docs/docfx.json` 应产出 ≈845 个 yml（CI SC-16 门禁 ≥700，glob 失配即暴跌）、`docfx build` **0 error**；warning 仅允许 DocFX 固有的 `Found project reference without a matching metadata reference` 与框架侧 NuGet 漏洞（NU19xx），其余告警由 CI SC-06 阻断
- **禁止在 `metadata` 段设置 `"properties": { "TargetFramework": ... }`**——会强制覆盖所有项目 TFM，导致同名程序集重复导入（`CS1704`）而 metadata 整体失败
- **`docs/` 根目录下的新 `.md` 文件不会出现在网页上，但会进公开仓库**——内部内容勿放此处
- 文档站内容修改提交前需确认无敏感信息
- 部署：推送 `main` 触发 GitHub Actions 自动构建到 GitHub Pages（DocFX + `webui/` SPA，产物合并后发布）
- **对外域名**：`https://tkwf.loongba.cn`（Cloudflare 橙云代理 → GitHub Pages）。旧地址 `loongba.github.io/TKWF.Docs/*` 由 GitHub 原生 301 至新域对应路径；SPA router 按 hostname 自适应双域名（见 `webui/src/router.tsx`）
- **关联站点**：`loongba.cn` 为跳转落地页（CF Worker 服务），横幅入口指向本站；主站内容在 `coffeedrunk.cn`

### 2.2 版本同步机制（prebuild 脚本）

**Pre-build 脚本**：`docs/prebuild.ps1`

- 在 `docfx build` 前执行，自动从 `_TKWF/docs/CHANGELOG.md` 提取最新 3 版本
- 同步 3 处维护点：
  1. `docs/llms.txt` — 当前同步版本号
  2. `docs/index.md` — 版本动态区块（最近 3 版本表格）
  3. `docs/articles/agentic/source-doc-map.md` — 对齐 TKWF 版本号
- 本地执行：`pwsh docs/prebuild.ps1`；CI 集成：workflow 中 `docfx build` 前添加 `- run: pwsh docs/prebuild.ps1`

**打 tag**：`pwsh scripts/tag.ps1`（自动取 TKWF 最新 v* tag → 同步版本 → 提交 → tag → 推送）

**tag 触发规则**：仅当 `_TKWF` 发布新版本（需同步版本号）时打 tag；文档内容微调（版本号不变）不需要 tag，普通 `git commit` + `git push` 即可。

**tag 不要求连续（跳版合并）**：中间版本漏打 tag 时，**只给最新同步点打当前版本 tag**，不回补历史版本 tag（本站 v4.10.24 → v4.10.85 即此形态）。tag 形式与历史一致用 **lightweight**（`git tag v{x.y.z}`，不加 `-a`）；`docfx.yml` 仅由 `push main` / `workflow_dispatch` 触发，打 tag 不会引起额外构建。

### 2.3 内容对齐流程（TKWF 新版本发布时）

| 步骤 | 动作 | 说明 |
|:-----|:------|:------|
| 1 | **更新文档内容** | 对齐 TKWF 最新版本（新增特性、修正 API 名、更新示例代码） |
| 2 | **审核 + 记录** | 创建 `docs/变更记录/V4.9.x-内容对齐记录.md` |
| 3 | **提交 + 推送 + tag** | `pwsh scripts/tag.ps1` |

内容变更记录模板见 `docs/变更记录/` 下已有文件。

**阶段口径（2026-12-23 用户裁定，强制）**：正式对外公开发布（V5）前，框架处于内部/契约快速迭代期，**不为破坏性变更维护消费方迁移教程、兼容/升级指引或旧版并存说明**；内容原则是"只描述现行口径"。破坏性变更只需在 source-doc-map 描述与相关文章「使用约束」处如实标注（如版本号、必须同批升级的组件），不单列迁移文档；变更记录中不得把"缺迁移教程"列为遗留项。V5 正式发布时再按当时策略评估是否补迁移文档。

### 2.4 版本号维护清单（每次打 tag 前检查）

- [ ] 改框架版本后先跑 `pwsh docs/prebuild.ps1`（同步七处版本号；CI 也会跑并校验无漂移）
- [ ] 跑 `pwsh scripts/self-check.ps1`（L1 全绿方可提交：版本一致/死链/真孤儿/schema/scaffold/CONTENT_MAP/llms.txt 链接；L2 提示教程头注版本供人工判定）——这一条已覆盖原"README 版本/文章版本引用"等机械检查，细节见私有仓《自检与优化机制.md》
- [ ] 文章**正文**中的版本引用无自动检查（SC-09 仅覆盖教程头注），靠人工抽查
- [ ] 构建验证由 CI 门禁承担（SC-06：docfx 0 error + 允许 DocFX 固有 project-ref warning 与框架侧 NU19xx；SC-16：API 产物计数 ≥700）；本地可选 `docfx build docs/docfx.json`

> 原清单中的"检查 404.md / robots.txt 版本引用"已删除——两文件实际无版本引用（404.md 无、robots.txt 仅 Sitemap 链接），属无效检查项。

---

## 三、通用工作规则

- 文档改动前先读 `../_TKWF/docs/00-文档体系说明.md`，遵循 D/G/T 分类
- 术语变更（如 `UseNoAop<T>()` → `Use<T>()`）需跨仓库 grep 清理
- 提交前检查 git status，只 add 本次相关的文件
- 提交前跑 `pwsh scripts/self-check.ps1`（L1：版本一致/死链/真孤儿/schema 配对/脚手架 全绿方可提交）；完整自检机制与执行时机见私有仓 `TKWF.Docs_设计文档/自检与优化机制.md`，待办记录见私有仓 `任务看板.md`
- **全量体检触发**：距上次全量体检（见台账 §二）已过 ≥3 个发版 tag 或 ≥1 季度 → 先做全量体检（self-check + check-ia + 机制减法复盘）再继续其他工作
- **D/G 系列文档持续优化或复查**（如"优化 D/G 文档""深度优化""复查/复核 D/G"）：先读 `../_TKWF/docs/TKWF.Docs_设计文档/文档持续优化-总体思想与SOP.md` 再按其流程执行——§4 为内容深度优化、§4.6 为阶段性机械复查（防 LLM 缺陷积累），认知基准见同目录 `框架理解档案.md`；细节只在 SOP，不在本文件。
- **迁移/兼容内容纪律**：执行口径以 §2.3「阶段口径（V5 前，强制）」为唯一权威源——不改写旧→新迁移教程、旧版对照表与兼容/废弃叙述，已有此类内容发现即清理为「只描述现行口径」；仅保留正确使用所必需的版本约束。

---

## 四、文档同步规则（_TKWF/docs → TKWF.Docs）

> **适用场景**：`_TKWF/docs/` 发生文档变更（新增/修改/重命名/归档/重编号），需同步到 TKWF.Docs 站点。
> 与 §二.3 的区别：§二.3 针对框架版本发布（tag 级别），本节针对**源文档体系自身的结构性变更**。

### 4.1 同步触发条件

收到 "同步文档" 指令时，按以下步骤判定范围：

1. `git -C ../_TKWF log --since='<上次同步时间>' --name-status --format='--- %h %s' -- docs/` — 列出文件变更
2. 读 `../_TKWF/docs/00-文档体系说明.md` — 获取最新文档体系全貌
3. `git -C ../_TKWF tag --list 'v*' --sort=-v:refname | Select-Object -First 3` — 确认最新 TKWF 版本
4. `git log --oneline -5` — 确认本仓库上次同步点

### 4.2 变更类型与同步动作矩阵

| `_TKWF/docs/` 变更类型 | TKWF.Docs 同步动作 |
|:-----------------------|:-------------------|
| **新增源文档** | source-doc-map 新增行 |
| **源文档重编号** | source-doc-map 更新编号；grep 全仓库旧编号引用并替换 |
| **源文档归档** | source-doc-map 删除对应行或标注"已归档" |
| **源文档内容修改** | 检查 articles 是否有衍生内容需同步；source-doc-map 描述按需更新 |
| **新增文档系列** | source-doc-map 新增分节；设计方案 §3.2 更新 |
| **文档体系整理** | 全量对比 source-doc-map 与 00-文档体系说明，补齐缺失条目 |

### 4.3 source-doc-map.md 更新规则

- 按主题分区（介绍与现状/核心概念/传输与客户端/…），不按 D/G/T 字母分类；收录**有对应公开文章**的 D/G 系列源文档，无公开文章的（含 T 测试文档）不登记（与下方"填 `—`"规则一致）；命名空间与编号以 `00-文档体系说明.md` 为准
- 编号与源文档**逐字一致**，重编号后旧编号不保留
- 每个条目描述控制在 1-2 句，含版本/状态标注
- 有对应公开文章的填链接，无对应的填 `—`
- 末尾 `> 对齐 TKWF：V{x.y.z}` 由 prebuild.ps1 自动同步，不手动修改
- 重编号后直接使用新编号，不在映射表中保留旧编号→新编号映射
- **「笔记」定位目录不纳入映射表**：`04-架构笔记/`（架构理解与开发导航，自定位"笔记，非权威设计文档"，不属 D/G/T/AC 编号体系）不登记到 `source-doc-map.md`（2026-10-27 裁定）

### 4.4 articles 内容同步规则

| 判定条件 | 动作 |
|:---------|:-----|
| 公开文章引用了被修改源文档的具体内容（API 名、代码示例、架构描述） | 同步更新 |
| 公开文章只引用源文档编号/标题作为"进一步阅读"链接 | 无需同步 |
| 源文档重编号，公开文章引用旧编号 | grep 全仓库替换 |
| 源文档归档，公开文章引用该文档 | 更新引用为替代文档或删除 |

> `docs/变更记录/` 下的历史记录文件**不修改**——保留旧编号以反映当时事实。

> **引用链接取向**（2026-10-27 裁定）：新增内容优先指向**本站文章路径**（相对链接）；`github.com/LoongBa/TKW.Framework` 源文档 blob 链接仅作溯源补充，不再批量新增（存量保留，随文章迭代自然收敛）——站点以在线文档为主。

### 4.5 同步验证清单

- [ ] source-doc-map 条目数量与 `00-文档体系说明.md` 的 D/G/T/AC 表格一致
- [ ] source-doc-map 中无已归档文档的残留条目（或已标注"已归档"）
- [ ] 全仓库 grep 无旧编号残留
- [ ] `README.md` "当前同步版本"与 `_TKWF` 最新 tag 一致
- [ ] `pwsh docs/prebuild.ps1` 执行通过
- [ ] `docfx build docs/docfx.json` 零 warning

---

## 五、设计方案更新触发规则

### 5.1 更新触发条件

| 触发条件 | 升版本类型 |
|:---------|:-----------|
| 新增/删除顶层导航分类（toc.yml 结构性变更） | 子版本 |
| 新增/删除文章（§3.2 新文章清单变化） | 子版本 |
| 引用模式变更（链接策略调整） | 子版本 |
| 首页设计变更（Hero 文案、对比表、场景卡片） | 子版本 |
| 新增文档系列且需在站点引用 | 子版本 |
| 源文档大规模重编号 | 修订 |
| 源文档新增内容需在站点文章中体现 | 修订 |
| 错别字、格式修正、术语同步 | 修订 |

### 5.2 不需要更新设计方案的情况

- 源文档内容修改（无编号变化）→ source-doc-map 同步即可
- 源文档归档（不影响站点导航）→ source-doc-map 标注即可
- TKWF 框架版本升级（无文档结构变化）→ prebuild.ps1 + 内容对齐记录即可

### 5.3 设计方案与文档同步的协作关系

```
_TKWF/docs 发生变更
  ├── 文档结构变化 → 文档同步（§四）→ 是否影响导航/文章清单/引用策略？
  │     ├── 是 → 更新设计方案（§五）→ 升版本 + 变更记录
  │     └── 否 → 仅文档同步，设计方案不动
  └── 纯内容修改 → 文档同步（§四）
```

### 5.4 设计方案版本判定流程

```
文档同步完成 → 检查 §5.4 清单（全否→不动；修订级→V1.x.y+1；子版本级→V1.x+1）
```

---

## 六、SPA 首页内容地图维护规则

> **核心文件**：`docs/CONTENT_MAP.md` — 内容维护者与 UI Agent 之间的唯一契约。
> 完整规则见 CONTENT_MAP.md 本身，本节仅记录 SOP 与版本规则。

### 6.1 角色分工

| 角色 | 职责 | 碰的文件 |
|:---|:---|:---|
| **内容维护者**（本项目） | 写/改内容 JSON/MD、维护 CONTENT_MAP.md | `docs/content/**`、`docs/CONTENT_MAP.md` |
| **UI Agent** | 按 CONTENT_MAP.md 接线，组件纯渲染，零硬编码 | `webui/src/components/**`、`webui/src/routes/**` |

### 6.2 接收 UI Agent 输出包（SOP）

| 步骤 | 命令 | 说明 |
|:-----|:------|:------|
| 1 | `Remove-Item -Recurse -Force webui/` | 删干净，不留旧文件 |
| 2 | 解压包 → `webui/` | 放入新文件 |
| 3 | `Remove-Item -Recurse -Force webui/src/content/` | 删除 UI Agent 本地副本，事实来源是 `docs/content/` |
| 4 | `cd webui && pnpm install` | 装依赖 |
| 5 | `cd webui && pnpm build` | 验证编译通过 |
| 6 | `git status` + `git diff` | 审查变更 |
| 7 | `git add webui/ && git commit` | 提交 |

**UI Agent 交付时需附带变更说明**：如果设计调整中修改了 `docs/content/` 下的文件，交付包应附一份变更摘要，列明修改了什么（文件路径 + 改动说明），以便核对和同步。

### 6.3 CONTENT_MAP.md 版本号规则

| 级别 | 触发条件 | 示例 |
|:---|:---|:---|
| **大版本**（V1→V2） | 结构性重构（接入协议、角色分工变更） | V1→V2 |
| **子版本**（V1.0→V1.1） | 新增 schema/规则/章节/页面映射 | V1.0→V1.1 |
| **修订**（V1.0→V1.0.1） | 错别字、格式修正、路径修正 | V1.0→V1.0.1 |

**不需要升版本的情况**：内容文件数据更新（改文案/版本号/代码示例），只需更新 §八 映射表。

### 6.4 维护检查清单

- [ ] CONTENT_MAP.md 的 schema 与实际内容文件一致
- [ ] 新增内容文件后 CONTENT_MAP.md §八 映射表已更新
- [ ] `versions.json` 和 `site.json` 的版本号与 `_TKWF` CHANGELOG 一致
- [ ] 内容文件中的图标 key 在 `icon-map.ts` 中有对应映射
- [ ] 新增 Section 后 `sections.json` 注册表已更新