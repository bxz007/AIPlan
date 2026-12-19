# DeepSeek 模型 + DeepSeek Harness (`dsh`) 实战使用手册

> 对应需求：`2.a`（DeepSeek 模型 - DeepSeek Harness `dsh` 专属部分）。
> **范围边界**：跳过环境与安装步骤（`1.a`）；跨模型通用安全心智、Unity/Web 三角色 P0/P1/P2 规则、通用宪法规范及前沿框架请直接查阅 [Common 目录](../Common/README.md)。

---

## 核心心智模型（一句话看懂 DeepSeek Harness）

与闭源单体 CLI 不同，**DeepSeek Harness (`deepseek-ai/deepseek-harness`, 命令 `dsh`)** 是基于 **Cordis 依赖注入框架** 构建的开源 Agent 运行时，核心哲学是 **“Everything is a Plugin（万物皆插件）”**：模型适配、权限预设、指令注入、Skill 系统、Web/TUI 界面、甚至子 Agent 编排全都是可插拔的 Cordis 插件。
它的两大杀手锏是：**极致的上下文缓存成本优势（DeepSeek KV/Prefix Cache）** 与 **跨工具元编排能力（Meta-Orchestration，可调度 Codex / Claude Code 等异构 Agent 协同）**。

---

## 本目录文档与模板导航

| 文件 / 资产 | 对应需求项 | 核心内容 |
| :--- | :--- | :--- |
| [01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md](./01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md) | `1.b.1` | Cordis 插件树与 `cordis.yml`/`cordis.patch.yml` 覆盖机制、多界面切换、DeepSeek 上下文前缀缓存保鲜策略、高频避坑与证据 |
| [02_Security_and_Approval/security_and_approval.md](./02_Security_and_Approval/security_and_approval.md) | `1.b.2` | `@deepseek-ai/dsh-permission-presets` 均衡预设、**第三方 Cordis 插件本地代码执行红线**、MCP 与子 Agent 权限收口 |
| [03_Constitution_and_Skills/global_and_project_rules.md](./03_Constitution_and_Skills/global_and_project_rules.md) | `1.b.3` | `@deepseek-ai/dsh-agent-instructions` 全局/项目 `AGENTS.md` 注入、`@deepseek-ai/dsh-skill` + `dsh-skill-filesystem` 渐进技能体系 |
| [04_Tools_Plugins_Skills/recommended_ecosystem.md](./04_Tools_Plugins_Skills/recommended_ecosystem.md) | `1.c` | `@deepseek-ai/dsh-*` 核心插件分类、Creator Mode 实战纪律、Meta-Orchestration 跨 CLI 编排与 Unity/Web 组合推荐 |
| [templates/cordis.patch.yml.example](./templates/cordis.patch.yml.example) | `2.b` 模板资产 | 推荐均衡安全预设与插件覆盖的 `$DSH_HOME/cordis.patch.yml` 样例（合法 YAML） |
| [templates/AGENTS.dsh.example.md](./templates/AGENTS.dsh.example.md) | `2.b` 模板资产 | 适配 DeepSeek 上下文缓存与 DSH 插件生态的 `AGENTS.md` 模板 |

---

返回：[总纲手册 README](../README.md) | 对比：[Codex CLI](../Codex_GPT/README.md) | [Antigravity](../Antigravity_Gemini/README.md)
