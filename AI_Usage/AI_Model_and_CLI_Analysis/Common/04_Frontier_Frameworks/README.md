# 前沿 AI 工程框架与实战思路（2025–2026 共识沉淀）

> 对应需求：`1.e.1 ~ 1.e.4`。
> **时代分水岭结论**：到 2026 年，一线工程团队已彻底走出靠单句“咒语”碰运气的 Vibe Coding，形成了统一公式：**`高质量 Agent = 前沿模型 + 上下文工程 (Context Engineering) + 护栏与反馈环 (Harness Engineering) + 规格驱动 (Spec-Driven Development)`**。模型智力已足够高，真正拉开产出差距的是你给它搭建的**信息边界、验证闭环与协作拓扑**。

---

## 本目录专题导航

| 文件 / 资产 | 对应需求 | 核心内容摘要 |
| :--- | :--- | :--- |
| [e1_anti_hallucination.md](./e1_anti_hallucination.md) | `1.e.1` 减少 AI 幻觉 | 幻觉的 4 类根因剖析 + 6 层工程消杀方案（Spec 前置、工具接地、文档 MCP、Context Rot 治理、证据锚定、独立 Verifier 隔离审查） |
| [e2_precision_anti_laziness_qa.md](./e2_precision_anti_laziness_qa.md) | `1.e.2` 精准提示、防偷懒与验收闭环 | 精准任务单 6 要素 + 识别 AI 5 种隐蔽偷懒套路 + 机械化验收体系（Stop Hook 拦截、Ralph Loop 迭代自纠、DoD 确定性门禁） |
| [e3_token_saving_rules.md](./e3_token_saving_rules.md) | `1.e.3` 省 Token 不降质规则体系 | “精确搜索 -> 行号定位 -> 切片读取”三步法、渐进式披露、Prefix Cache 保鲜、子代理上下文隔离、防空转熔断与直接可粘贴规则 |
| [e4_multi_agent_orchestration.md](./e4_multi_agent_orchestration.md) | `1.e.4` 多 Agent 指挥与协作 | **先总结** 5 种主流协作拓扑与指挥官 6 条防翻车铁律；**再附** Anthropic、OpenAI、LangGraph、Claude Agent Teams、Antigravity Swarm、DeepSeek Harness 等原方案解析与权威链接 |
| [assets/token_discipline_rules.md](./assets/token_discipline_rules.md) | 实用资产 | 可直接粘贴进 `AGENTS.md` / `GEMINI.md` 的省 Token 提示纪律块 |
| [assets/anti_laziness_prompt_kit.md](./assets/anti_laziness_prompt_kit.md) | 实用资产 | 高精度任务下发模板 + 验收契约模板（附 Unity / Web 实战填表示例） |
| [assets/stop_gate_checklist.md](./assets/stop_gate_checklist.md) | 实用资产 | 机械化完工门禁清单 + Windows PowerShell 通用 Stop Gate 校验逻辑示例 |

---

## 四大核心演进范式速览

```mermaid
flowchart LR
    P["Prompt Engineering<br/>(写好单次提示词)"] --> C["Context Engineering<br/>(精准投喂最少高信噪比上下文)"]
    C --> S["Spec-Driven Development<br/>(仓库内可执行规格契约)"]
    S --> H["Harness Engineering<br/>(沙箱 + Hooks + 测试反馈背压)"]
    H --> M["Bounded Multi-Agent<br/>(隔离上下文 + 明确分工协作)"]
```

- **Context Engineering（上下文工程）**：把上下文窗口当“有限工作台”而非“垃圾仓库”，用 `AGENTS.md` + 渐进式 `SKILL.md` + `/compact` 精准控制模型在当前步能看到的每一份信息。
- **Spec-Driven Development（SDD，规格驱动开发）**：把需求、边界、数据契约和验收条件版本化为仓库内 `spec.md` / `plan.md` / `tasks.md`，让 Coding Agent 从“猜意图”变为“按图施工”。
- **Harness Engineering（驾驭工程）**：不依赖“请仔细检查”的口头叮嘱，而是用编译、类型检查、单测、Lint、PreToolUse/Stop Hook 构建确定性**机械背压（Back-pressure）**，迫使 Agent 在交付前自动发现并修完错误。

---

返回：[Common 目录](../README.md) | [总纲手册 README](../../README.md)
