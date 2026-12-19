# e.4 多 Agent 合理指挥与协作实现方案（先总结方案，再附原方案与权威链接）

> 对应需求：`1.e.4`。
> **第一条反常识忠告**：**能用单 Agent + 清晰工具链干净解决的任务，绝不要硬上多 Agent！** 多 Agent 会带来 3–15 倍的 Token 消耗（Anthropic 实测数据）与跨上下文对齐成本。只有当任务满足 **可并行拆解、需要隔离偏见（生成 vs 验收）、或单上下文塞不下** 三个条件之一时，多 Agent 才能爆发真正威力。

---

## 第一部分：多 Agent 合理指挥与协作核心方案总结

### 1. 五种经过实战验证的协作拓扑（按复杂度递增）

```mermaid
flowchart TD
    subgraph P1["1. Workflow 确定性流水线"]
        A1["阶段1: Spec解析"] --> A2["阶段2: 代码实现"] --> A3["阶段3: 测试门禁"]
    end

    subgraph P2["2. Orchestrator-Worker 扇出聚合"]
        O["Lead Orchestrator (规划与汇总)"] --> W1["Worker 1 (模块A)"]
        O --> W2["Worker 2 (模块B)"]
        O --> W3["Worker 3 (调研/搜索)"]
        W1 --> O
        W2 --> O
        W3 --> O
    end

    subgraph P3["3. Generator-Verifier 对抗验证"]
        G["Generator (写码/修改)"] -->|"提交 Diff + 日志"| V["Verifier (独立只读验收)"]
        V -->|"FAIL: 精确缺陷单"| G
        V -->|"PASS"| Done["交付放行"]
    end
```

| 协作模式 | 指挥结构 | 最佳适用场景（Unity / Web 举例） | 关键防翻车要点 |
| :--- | :--- | :--- | :--- |
| **模式 1：确定性流水线（Workflow / Pipeline）** | 代码或脚本写死流转阶段，每阶段仅由 LLM 执行子任务 | 固定 SOP：如 `Spec 校验 -> 批量生成配表/DTO -> 跑预检脚本 -> 出变更摘要` | 阶段间用**强类型 JSON / Markdown 文件契约**传递，禁止自由闲聊 |
| **模式 2：指挥官—工人扇出（Orchestrator-Worker / Fan-out）** | 1 个高推理主力（Lead）负责拆解与合并，N 个快速/轻量 Worker 并行处理独立切片 | 大规模跨目录重构、同时调研多个子系统、并行补齐 5 个独立模块的单元测试 | **硬性文件所有权切分**：每个 Worker 只许改自己专属文件集，禁止两个 Worker 同时写同一文件 |
| **模式 3：生成—验收分离（Generator-Verifier）** | 编写者与审查者物理隔离，Verifier 仅拥有只读权限和干净上下文 | 核心战斗数值、安全鉴权、数据库迁移、任何需要防 AI 偷懒的关键 PR | 明确 Verifier 的**一票否决权**及最多打回轮次（建议 ≤ 3 轮，超限升级人工） |
| **模式 4：角色型团队与共享任务板（Agent Teams / Swarm）** | 指挥官 + 命名专业角色（架构师/前端/后端/QA/监控者），共享任务板与独立工作区副本（`git worktree` / `share` workspace） | 大型端到端特性开发（如同时改 Web 前后端+DB+E2E，或同时改 Unity 逻辑+UI+测试） | **必须工作区隔离**（每个写手独立 `worktree`/`share`），由指挥官统一合并与解决冲突；配超时/卡死监测 |
| **模式 5：跨工具元编排（Meta-Orchestration）** | 顶层编排器按任务专长把子任务路由给不同模型/CLI（例如 DeepSeek Harness 调用 Codex 写算法、调用浏览器子代理做 UI 验收） | 极致性价比与能力互补：廉价高上下文模型做调度与探索，强推理模型啃硬骨头 | 统一底层 `AGENTS.md` 宪法，避免子 CLI 各自遵循冲突的编码风格 |

---

### 2. 指挥多 Agent 不翻车的 6 条调度铁律

1. **任务派发契约化（Brief 必须自带边界与验收标准）**
   - 严禁给子 Agent 含糊指令（如“帮我看看战斗模块”）。每一条派发 Brief 必须写死 4 项：**所有权范围（Own What）**、**禁止触碰区（Do Not Touch）**、**交付格式（Return Schema）**、**完工判定（Done Looks Like）**。
2. **写操作必须物理隔离，读操作共享即可**
   - **只读调研/审查子代理**：共享主工作区（`inherit`），零拷贝开销。
   - **并发写代码子代理**：必须使用独立 Git Worktree 或隔离工作副本（如 Antigravity Swarm 的 `workspace: "share"` / `"branch"`），绝不让两个写手在同一工作树同时改文件互相覆盖！
3. **上下文按“指针”传递，拒绝“历史全文克隆”**
   - 主副 Agent 交接时，**不要把 5 万字主对话塞给子 Agent**；只传 `任务目标 + 相关文件路径/Spec 路径 + 关键约束`；子 Agent 完成后把详细产物落盘到文件，仅回传精炼摘要与文件路径给指挥官（防止指挥官上下文爆炸）。
4. **严格分离“规划模型”与“执行模型”**
   - 指挥官（Planner / Verifier）用高推理深度模型保证方向不偏；并行 Worker 用高吞吐低成本模型（如 Gemini Helium/Hydrogen、DeepSeek 常规档）压低总账单与延迟。
5. **内置熔断与反空转机制（Circuit Breaker）**
   - 每个子 Agent 必须设定最大迭代步数/重试上限与超时；若连续 2–3 轮未能推进状态（如死磕同一报错），强制上报 `BLOCKED` 由指挥官重规划或请人类介入，禁止烧干配额。
6. **最终集成与验收永远归口单一权威**
   - 多路 Worker 完成后，必须由指挥官（或独立 Verifier）在**合并后的统一代码树**上跑通一次完整编译与集成测试——因为 A 和 B 各自单测全绿，合在一起仍可能接口不兼容。

---

## 第二部分：参考原方案详解与权威链接汇总

以下为支撑上述方案的 8 个当前最具影响力、工程界公认信赖的原方案与官方框架：

### 1. Anthropic — *Building Effective Agents*（Workflow vs Agent 黄金分类法）
- **原方案核心**：提出不要盲目上复杂框架，优先使用可组合的 5 种基础工作流模式（Prompt Chaining、Routing、Parallelization、Orchestrator-Workers、Evaluator-Optimizer），仅在步骤不可预测时升级为自主 Agent。
- **官方链接**：[https://www.anthropic.com/engineering/building-effective-agents](https://www.anthropic.com/engineering/building-effective-agents)

### 2. Anthropic — *How We Built Our Multi-Agent Research System*（Orchestrator-Worker 生产实证）
- **原方案核心**：揭秘 Claude Research 多 Agent 生产架构：Lead Agent（Opus）动态规划并并行派发多个独立上下文 Subagents（Sonnet），通过“独立窗口扩展总 Token 预算”在复杂评测上显著超越单 Agent；同时详细披露了**精确委派提示、文件引用交接、并行搜索、Token 成本控制（比单对话高约 4–15 倍）与渐进部署**等一线踩坑经验。
- **官方链接**：[https://www.anthropic.com/engineering/multi-agent-research-system](https://www.anthropic.com/engineering/multi-agent-research-system)

### 3. Anthropic — *Effective Harnesses for Long-Running Agents*（跨会话长程交接与进度账本）
- **原方案核心**：解决长任务跨多上下文窗口的“倒班交接”难题——拆分 **Initializer Agent**（建好环境、初始化 `feature_list.json` 与进度日志）与 **Coding Agent**（每次增量只攻克一个 Feature、跑完真实端到端测试、写 Git Commit 与状态交接），彻底遏制过早宣称完工。
- **官方链接**：[https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)

### 4. OpenAI Agents SDK（轻量级 Handoffs + Guardrails + Tracing）
- **原方案核心**：OpenAI Swarm 的生产级继承者（Python / TypeScript），提供极简的四大原语：**Agents、Handoffs（显式控制权移交）、Guardrails（并行输入/输出安全校验）与 Sessions/Tracing**，支持对接 OpenAI 及 100+ 第三方模型，常搭配 Temporal 实现长程持久化执行。
- **官方链接**：
  - GitHub (Python): [https://github.com/openai/openai-agents-python](https://github.com/openai/openai-agents-python)
  - 官方文档：[https://openai.github.io/openai-agents-python/](https://openai.github.io/openai-agents-python/)

### 5. LangGraph（基于状态图的确定性环状编排引擎）
- **原方案核心**：面向代码优先工程师的生产级多 Agent 编排引擎，将协作建模为带持久化 State、条件路由、环路（支持 Ralph Loop 式自纠）与 Human-in-the-Loop 断点恢复的图状态机，适合构建 CI/CD 与后端自动化流水线。
- **官方链接**：
  - GitHub：[https://github.com/langchain-ai/langgraph](https://github.com/langchain-ai/langgraph)
  - 官方文档：[https://docs.langchain.com/oss/python/langgraph/overview](https://docs.langchain.com/oss/python/langgraph/overview)

### 6. Google Antigravity 原生多 Agent 体系（Orchestrator / Subagents / Workflow / Swarm / Teamwork）
- **原方案核心**：按任务复杂度提供四层递进原语：
  1. **Orchestrator 模式**：单会话内自动在 Planner（如 Gemini Neon）与 Executor（如 Gemini Helium/Hydrogen）之间交接，验证失败 2 次自动回交规划器；
  2. **Subagents**：轻量并行任务委派；
  3. **Python Workflow (`run_workflow`)**：用代码写死 `parallel` / `pipeline` / `phase` 编排成批 Agent；
  4. **Swarm (`/swarm`) & Teamwork (`/teamwork`)**：命名工人 + 独立 `share`/`branch` 工作区 + 共享消息板 + Verifier 与 Monitor 协同。
- **官方链接**：
  - 模型与 Orchestrator：[https://antigravity.google/docs/models](https://antigravity.google/docs/models)
  - Swarm 文档：[https://antigravity.google/docs/swarm](https://antigravity.google/docs/swarm)
  - CLI 参考：[https://antigravity.google/docs/cli/reference](https://antigravity.google/docs/cli/reference)

### 7. OpenAI Codex CLI Subagents（`spawn_agent` 沙箱继承委派）
- **原方案核心**：在 Codex 终端工作流内通过 `spawn_agent` 派发隔离上下文的子代理并行执行调研或切片编码，且子代理默认严格继承父会话的 OS 沙箱边界与权限策略，不出现权限逃逸。
- **官方链接**：[https://developers.openai.com/codex](https://developers.openai.com/codex) / [https://github.com/openai/codex](https://github.com/openai/codex)

### 8. DeepSeek Harness (`dsh`) Meta-Orchestration（跨异构 CLI 元编排）
- **原方案核心**：基于 Cordis 插件架构，将其他编码 Agent（如 Codex、Claude Code）封装为可调度的子代理插件，在统一会话与 Web/TUI 界面中完成跨模型、跨工具的组合编排，兼顾 DeepSeek 高性价比调度与异构模型专长。
- **官方链接**：[https://github.com/deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)

---

### 方案选型速查表（一句话决定用哪套）

| 你的实际诉求 | 首选落地路径 |
| :--- | :--- |
| 日常单人写需求，想省心又省配额 | **Antigravity Orchestrator** 或 **单 Agent + 只读 Research Subagent** |
| 一次要做大型跨端特性（Unity 多系统 / Web 全栈前后端+测试） | **Antigravity `/swarm`（配 `share` 隔离）** 或 **Codex Subagents + Git Worktree** |
| 想混用 DeepSeek + Codex + Claude 多个工具取长补短 | **DeepSeek Harness (`dsh`) Meta-Orchestration** |
| 要把多 Agent 跑进公司后台服务 / CI 流水线持久化执行 | **LangGraph** 或 **OpenAI Agents SDK (+ Temporal)** |

---

返回：[前沿框架目录](./README.md) | [总纲手册 README](../../README.md)
