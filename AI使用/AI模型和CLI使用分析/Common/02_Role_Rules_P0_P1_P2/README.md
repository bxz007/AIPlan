# 三角色 AI 协作规则体系（P0 宪法 / P1 常规 / P2 建议）

> 对应需求：`1.b.4`。按你的实际业务场景拆分为两个独立行业目录，并**优先深度剖析纯 Unity 游戏开发**：
> 1. **[Unity_GameDev（纯 Unity 游戏开发 — 重点深挖）](./Unity_GameDev/README.md)**
> 2. **[Web_FullStack（Web 全栈开发）](./Web_FullStack/README.md)**

---

## 1. P0 / P1 / P2 三级规则权威定义

把所有规范混成一锅粥，是导致 AI 忽略关键红线、上下文膨胀的头号原因。本体系采用严格的三级分层，并与 [跨 CLI 宪法架构](../03_Universal_Constitution_Spec/cross_cli_constitution_guide.md) 深度绑定：

| 级别 | 名称 | 定义与违背后果 | 在 AI 工具中的推荐承载方式 | 数量建议 |
| :--- | :--- | :--- | :--- | :--- |
| **P0** | **宪法规则（Constitution）** | **绝对不可违背的零容忍红线**。违背任一条即直接判定任务失败（可能导致数据损坏、资产引用雪崩、线上漏洞、静默伪造通过或核心规则被篡改） | 常驻项目根 `AGENTS.md` 顶部 + **尽量由 Hook / 静态检查脚本机械拦截**（不单靠模型自觉） | 每个角色精选 **5–8 条**，句句带硬约束 |
| **P1** | **常规规则（Standard）** | **默认作业标准与团队工程共识**。日常开发必须遵守；仅当人类明确书面豁免（例如快速验证一次性原型）时可临时放宽 | 写入项目 `AGENTS.md` 中段或对应子目录局部 `AGENTS.md` | 每个角色 **6–10 条**，清晰可核查 |
| **P2** | **建议规则（Advisory）** | **进阶提质、性能优化与体验打磨建议**。按场景选择性采用，避免常驻塞满上下文 | 封装为按需触发的 `.agents/skills/<name>/SKILL.md` 或评审清单 | 随业务沉淀，按需加载 |

---

## 2. 三角色 AI 协作闭环（防止“上游模糊、下游瞎编、验收走过场”）

```mermaid
flowchart LR
    Design["1. 策划/产品设计 (Spec Truth)"] -->|"输出结构化 Spec + Schema + 边界表"| Dev["2. 程序开发 (Bounded Impl)"]
    Dev -->|"输出最小 Diff + 编译/单测证据"| QA["3. 品质验收 (Independent Verifier)"]
    QA -->|"不通过：带复现与指标回退"| Dev
    QA -->|"Spec 缺失/歧义：回溯澄清"| Design
    QA -->|"通过：交付证据链"| Release["可合并 / 可提测版本"]
```

**三角色最核心的分工铁律**：
- **策划设计管“定义真相”**：用 AI 拓宽思路、查漏补缺、生成边界矩阵，但**最终规则与数值拍板权在人，且必须固化为版本化 Spec/Schema**，绝不允许口头自然语言直接丢给写码 Agent。
- **程序开发管“有边界实现”**：用 AI 高速读码、重构、写测试与实现，但**必须严守工程红线与机械验证**，严禁靠 AI “肉眼觉得没问题”交付。
- **品质验收管“独立证伪”**：绝不让刚写完代码的同一个会话自卖自夸；必须通过**独立验收上下文 + 确定性工具脚本 + 真实运行态证据**发现 AI 的偷懒与隐蔽回退。

---

## 3. 行业目录入口

| 行业目录 | 重点覆盖内容 | 策划设计 | 程序开发 | 品质验收 | 可落地资产 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **纯 Unity 游戏开发（重点）** | `.meta`/GUID 安全、热路径 0 GC、Addressables 内存、SO/Prefab 边界、策划配表/战斗状态机 Spec、Batchmode UTF & Profiler 门禁 | [策划设计规则](./Unity_GameDev/planning_design_rules.md) | [程序开发规则](./Unity_GameDev/engineering_dev_rules.md) | [品质验收规则](./Unity_GameDev/qa_acceptance_rules.md) | [Unity 宪法片段](./Unity_GameDev/templates/AGENTS.unity.snippet.md) / [PowerShell 预检脚本](./Unity_GameDev/templates/unity_precheck.ps1) |
| **Web 全栈开发** | 全状态交互 Spec、服务端权威鉴权与安全红线、DB 迁移安全、前后端类型单一真相源、Playwright E2E 与契约验收 | [产品设计规则](./Web_FullStack/planning_design_rules.md) | [程序开发规则](./Web_FullStack/engineering_dev_rules.md) | [品质验收规则](./Web_FullStack/qa_acceptance_rules.md) | [Web 宪法片段](./Web_FullStack/templates/AGENTS.web.snippet.md) / [PowerShell 验收脚本](./Web_FullStack/templates/web_gate_check.ps1) |

---

返回：[Common 目录](../README.md) | [总纲手册 README](../../README.md)
