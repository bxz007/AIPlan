# DeepSeek Harness (`dsh`) 核心插件、Creator Mode 与跨工具元编排生态

> 对应需求：`1.c`（DeepSeek - `dsh` 专属生态）。跨 CLI 通用 MCP（如 `Context7`、`Unity-MCP`、`Playwright`）与本地检索工具请同步参考 [通用 MCP 与高效工具清单](../../Common/05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md)。

---

## 1. DSH 官方核心插件分类（按需组合，拒绝盲装）

基于 `deepseek-ai/deepseek-harness` 的 Cordis 生态，日常开发最值得优先熟悉和启用的官方插件层如下：

| 插件类别 | 代表包 / 能力方向 | 实用价值与推荐动作 |
| :--- | :--- | :--- |
| **权限与安全基座** | `@deepseek-ai/dsh-permission-presets` | **必装必配**：把默认预设锁死为 `workspace-write + approval: ask`，守住安全底线 |
| **宪法指令注入** | `@deepseek-ai/dsh-agent-instructions` | **必装**：自动发现并加载 `~/.dsh/AGENTS.md` 与项目层级 `AGENTS.md` |
| **渐进技能引擎** | `@deepseek-ai/dsh-skill` + `dsh-skill-filesystem` | **必装**：扫描 `~/.agents/skills` 与 `<repo>/.agents/skills`，与 Codex/Antigravity 无缝共享技能资产 |
| **多端交互面板** | Web UI / TUI / Desktop 界面插件 | 多会话、插件树管理、审批审阅时开 Web UI；轻量编码用 TUI |
| **MCP 桥接插件** | 外部 MCP Client 集成能力 | 按项目需要挂接 `Context7`、Unity MCP（`CoplayDev/unity-mcp` 或 `IvanMurzak/Unity-MCP`）、`Playwright MCP` |
| **子 Agent 与元编排插件** | Meta-Orchestration / Sub-agent 调度插件 | 见下文第 3 节：将异构 CLI 纳入统一编排工作流 |

---

## 2. 差异化利器一：Creator Mode（对话式定制专属插件）

相比传统 CLI 只能写静态 Shell 脚本 Hook，DSH 的 **Creator Mode** 允许你用自然语言直接把高频团队痛点固化成 Cordis TypeScript 插件（带 UI 面板、状态钩子或专属工具）。

**在 Unity 与 Web 项目中的 3 个高价值定制插件灵感**：
1. **Unity 预检状态面板插件**：在 DSH Web UI 侧边栏直接展示当前 Unity 工程的 `unity_precheck.ps1` 结果、最近 EditMode 测试通过率与待处理 `.meta` 警告，省去手动翻终端。
2. **策划配表 Diff 审阅器插件**：修改 Luban/CSV 配表或 `ScriptableObject` 配置时，自动对比数值变化幅度并在界面高亮超出 ±20% 的异常突变字段。
3. **Web 接口与迁移护栏插件**：在提交前自动扫描 `git diff` 是否改动已应用 Migration 文件或遗漏服务端鉴权中间件，直接阻断合并。

> **再次强调安全纪律**：Creator Mode 产出的插件代码默认运行于宿主进程，**务必经人工 Code Review 后再写入持久化 `cordis.patch.yml`**。

---

## 3. 差异化利器二：Meta-Orchestration（跨 CLI 异构编排实战）

DeepSeek Harness 最独特的工程定位在于**不把你锁定在单一模型或单一厂商生态**——你可以把高性价比、长上下文的 DeepSeek 作为“总控调度与初筛层”，同时将 OpenAI Codex 或 Claude Code 作为专业子代理纳入同一工作流：

```mermaid
flowchart LR
    User["开发者 (DSH Web/TUI)"] --> Lead["DSH 主控会话 (DeepSeek 高性价比长上下文)<br/>负责：需求拆解 / 全局检索 / 汇总整合"]
    Lead -->|"常规编码与单测"| LocalWorker["DeepSeek 子代理<br/>(Prefix Cache 极低成本)"]
    Lead -->|"疑难并发/复杂算法攻关"| CodexSub["Codex 子代理<br/>(高推理档位 + 受限沙箱)"]
    Lead -->|"独立盲审 Diff"| Verifier["异构 Verifier 子代理<br/>(跨模型盲审消除同源盲区)"]
```

**跨模型异构盲审（Cross-Model Verification）的巨大红利**：
- 让 DeepSeek 写的代码交给 Codex/Gemini 独立审查，或反过来——**不同模型家族的训练分布与盲区高度互补**，比“同模型自己查自己”能多抓出大量隐蔽边界 Bug。

---

## 4. 权威生态参考

- DeepSeek Harness 官方仓库与插件开发文档：[https://github.com/deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)
- Agent Skills 开放标准（兼容 `dsh-skill-filesystem`）：[https://agentskills.io](https://agentskills.io)

---

配套模板：[cordis.patch.yml.example](../templates/cordis.patch.yml.example) | [AGENTS.dsh.example.md](../templates/AGENTS.dsh.example.md) | 返回：[DSH 专题首页](../README.md)
