---
order: 10
badge: "🔟"
tab: Agentic Skills
title: Agentic Skills + 人机友好文档
description: 16 个框架级 Skills，指导 Agent 按 skill 分步完成开发。
language: text
---

16 个框架级 Skills，每个 skill ≤400 行，llms.txt + 速查卡 + 与代码自动保持同步的活文档 —— Agent 思考越少越可控，框架支撑越多越可靠。

```text
tkwf-specs             → 需求 IR → 切片 → 交接
tkwf-design-principles  → 框架自身设计原则（P1-P15）
tkwf-ext-design-principles → 扩展模块设计/评审原则（扩展仓 P1-P13）
tkwf-solution          → 解决方案与 csproj
tkwf-business          → 业务规则物化（Business.md 门控）
tkwf-entity            → Entity/VEntity 编写
tkwf-service           → DomainService 编写
tkwf-extension         → 扩展模块开发
tkwf-extension-ui / tkwf-use-extension-ui / tkwf-ui-split-back → 扩展 UI 装配/接入/回收
tkwf-use-extension     → 扩展消费方接入
tkwf-test              → Contract 测试（InMemory DAC）
tkwf-tsclient          → 前端 RPC 调用
tkwf-tsclient-mock     → Mock 数据生成
tkwf-analytics-view    → 分析意图 → AnalysisSpec 产物

每个 skill ≤400 行：骨架 → 参数规则 → ✅/❌ 清单 → 编译错误速查
```
