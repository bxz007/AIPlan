# GPT 模型 + OpenAI Codex CLI 实战使用手册

> 对应需求：`2.a`（GPT 模型 - Codex CLI 专属部分）。
> **范围边界**：跳过环境与安装步骤（`1.a`）；跨模型通用的安全心智、三角色 P0/P1/P2 规则、通用宪法设计及前沿框架请直接查阅 [Common 目录](../Common/README.md)。

---

## 核心心智模型（一句话看懂 Codex CLI）

OpenAI Codex CLI 采用**“7 层叠加 `config.toml` 设置 + OS 沙箱与 Permission Profiles 物理边界 + Approval Policy/ExecPolicy 审批规则 + 层级 `AGENTS.md` 自然语言宪法 + `.agents/skills` 渐进技能”**五位一体架构。用好它的关键在于**先把沙箱与 Trust 机制配稳，再靠 Profile 切任务档位，绝不盲目开无沙箱全放行**。

---

## 本目录文档与模板导航

| 文件 / 资产 | 对应需求项 | 核心内容 |
| :--- | :--- | :--- |
| [01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md](./01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md) | `1.b.1` | 7 层配置优先级、模型与推理档位（`reasoning_effort`）、`codex doctor` 体检、非交互 `codex exec` 与 Windows 高频踩坑及官方证据 |
| [02_Security_and_Approval/security_and_approval.md](./02_Security_and_Approval/security_and_approval.md) | `1.b.2` | Permission Profiles（`:read-only`/`:workspace`/`:danger-full-access`）、Approval Policy、ExecPolicy `.rules`（`prefix_rule` + 校验测试）均衡方案 |
| [03_Constitution_and_Skills/global_and_project_rules.md](./03_Constitution_and_Skills/global_and_project_rules.md) | `1.b.3` | 全局 `~/.codex/` 与项目 `.codex/`（需 Trust）+ 层级 `AGENTS.md`（32 KiB 预算治理）+ `.agents/skills` + Hooks 配置方式 |
| [04_Tools_Plugins_Skills/recommended_ecosystem.md](./04_Tools_Plugins_Skills/recommended_ecosystem.md) | `1.c` | `codex mcp add` 推荐清单、官方 Skills、Subagents（`spawn_agent`）与 Unity/Web 实用组合 |
| [templates/config.toml.example](./templates/config.toml.example) | `2.b` 模板资产 | 推荐日常均衡型 `~/.codex/config.toml`（含 Profile 切换与 MCP 挂载示例，合法 TOML） |
| [templates/default.rules.example](./templates/default.rules.example) | `2.b` 模板资产 | ExecPolicy 命令规则样例（区分 allow / prompt / forbidden） |
| [templates/AGENTS.codex.example.md](./templates/AGENTS.codex.example.md) | `2.b` 模板资产 | 适配 Codex CLI 32 KiB 预算的项目级 `AGENTS.md` 模板 |

---

返回：[总纲手册 README](../README.md) | 对比：[DeepSeek Harness](../DeepSeek_Harness/README.md) | [Antigravity](../Antigravity_Gemini/README.md)
