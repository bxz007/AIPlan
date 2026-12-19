# Gemini 模型 + Google Antigravity (`agy` / App / IDE) 实战使用手册

> 对应需求：`2.a`（Gemini 模型 - Antigravity 专属部分）。
> **范围边界**：跳过环境与安装步骤（`1.a`）；跨模型通用安全心智、Unity/Web 三角色 P0/P1/P2 规则、通用宪法规范及前沿框架请直接查阅 [Common 目录](../Common/README.md)。

---

## 核心心智模型（一句话看懂 Antigravity）

Google Antigravity 是一套覆盖 **CLI (`agy`)、桌面 App（Antigravity 2.0）与主流 IDE 扩展** 的 AI-First 研发平台，其核心工程优势在于四点：
1. **双模接力（Orchestrator）**：单回合内自动由旗舰规划模型（如 Gemini 4 Neon）拆解复审，由高速执行模型（如 Gemini Helium / Hydrogen）读改测，验证失败两次自动回交规划器；
2. **细粒度安全引擎 + OS 沙箱**：`Deny > Ask > Allow` 三表引擎叠加原生 AppContainer/Seatbelt/Namespaces 沙箱，并可用 `Auto` 模式自动判断越界命令可逆性；
3. **完备定制与生命周期闭环**：分级 `GEMINI.md`/`AGENTS.md` + 渐进式 Skills + Plugins + **6 事件 Lifecycle Hooks**（含可强行拦回偷懒 Agent 的 `Stop` Hook）；
4. **原生多形态协作**：内置浏览器子代理、只读研究子代理、Python 编排脚本 (`run_workflow`)、命名共享消息板 `/swarm` 与长程团队 `/teamwork`。

---

## 本目录文档与模板导航

| 文件 / 资产 | 对应需求项 | 核心内容 |
| :--- | :--- | :--- |
| [01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md](./01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md) | `1.b.1` | `settings.json` 核心参数、Gemini Neon/Carbon/Helium/Hydrogen/Orchestrator 选型、高频救命斜杠命令、Windows 沙箱与 BYOK 避坑证据 |
| [02_Security_and_Approval/security_and_approval.md](./02_Security_and_Approval/security_and_approval.md) | `1.b.2` | `Deny > Ask > Allow` 语法、`Request Review` vs `Auto`、**Windows PowerShell 精确匹配与 `regex:` 关键坑点**、Terminal Sandbox 与 `PreToolUse` 动态门禁 |
| [03_Constitution_and_Skills/global_and_project_rules.md](./03_Constitution_and_Skills/global_and_project_rules.md) | `1.b.3` | 5 级发现优先级、**24 KB 单文件与 20,000 Token 规则总预算治理**、Skills / Plugins / `skills.json` 与 6 大 Hooks 实战 |
| [04_Tools_Plugins_Skills/recommended_ecosystem.md](./04_Tools_Plugins_Skills/recommended_ecosystem.md) | `1.c` | 高价值内置 Skills、Marketplace 插件、MCP（Streamable HTTP vs 废弃 SSE）、Swarm/Workflow 与 Unity/Web 推荐配置 |
| [templates/settings.json.example](./templates/settings.json.example) | `2.b` 模板资产 | 推荐均衡安全 + 实时用量显示 + Windows `regex:` 权限样例（合法 JSON，含官方 `$schema`） |
| [templates/hooks.json.example](./templates/hooks.json.example) | `2.b` 模板资产 | `PreToolUse` 参数级拦截 + `Stop` 机械验收门禁样例（严格 camelCase，合法 JSON） |
| [templates/pretool_guard.ps1](./templates/pretool_guard.ps1) | `2.b` 模板资产 | 配套 `hooks.json` 的 Windows PowerShell `PreToolUse` 动态安全守卫脚本（保护 `.meta`/`.env`/高危命令） |
| [templates/GEMINI.example.md](./templates/GEMINI.example.md) | `2.b` 模板资产 | Antigravity 适配版项目宪法薄补充模板（严控 24 KB 预算） |

---

返回：[总纲手册 README](../README.md) | 对比：[Codex CLI](../Codex_GPT/README.md) | [DeepSeek Harness](../DeepSeek_Harness/README.md)
