# AI 使用手册周期性迭代与演进计划（v1.0 → v2.0）

> 对应需求：`3`（整理完成后回过头，结合本次沉淀、发散与已有文档制定新的周期性跟进计划，确保隔一段时间能低成本持续吸收最新 AI 模型、CLI 与工程范式）。
> **锚定基线日期**：2026-12-19（v1.0 基线，详见总纲 [README.md](./README.md)）。

---

## 一、v1.0 基线复盘：已建成的护城河与演进留白

### 1. 本轮 v1.0 已解决的核心问题
- **结构解耦**：共性沉淀在 [Common/](./Common/README.md)，个性分置在 [Codex_GPT/](./Codex_GPT/README.md)、[DeepSeek_Harness/](./DeepSeek_Harness/README.md)、[Antigravity_Gemini/](./Antigravity_Gemini/README.md)，形成可横向扩展的目录骨架。
- **单源多端宪法落地**：确立 `AGENTS.md` + `.agents/skills/` 为唯一事实源，配合 Windows PowerShell HardLink 同步，消除跨 CLI 规则漂移。
- **业务纵深闭环**：完成**纯 Unity 游戏开发（重点）**与**Web 全栈**三角色（策划/程序/QA）P0/P1/P2 分级规则，并配套 Windows PowerShell 静态预检与门禁脚本（`unity_precheck.ps1`、`web_gate_check.ps1`、`pretool_guard.ps1`、`stop_gate.ps1` 骨架）。
- **前沿方法论收口**：覆盖 Context Engineering、Spec-Driven Development、Harness Engineering（Stop Hook / Ralph Loop）、省 Token 检索纪律与多 Agent 协作拓扑及权威出处。

### 2. 回顾发散识别出的 6 个高价值演进缺口（下一轮重点攻克）

| 缺口编号 | 当前 v1.0 留白 | 为什么值得在后续周期补齐 | 建议优先级 |
| :--- | :--- | :--- | :--- |
| **GAP-1** | **缺乏量化实测 Benchmark（目前仍以官方证据+最佳实践为主）** | 新模型/新规则上线后，“到底省了多少 Token、幻觉率降了多少、Unity 热路径违规率是否归零”不能靠体感，需要小型可复现题库做实证对比 | **P0（最先落地）** |
| **GAP-2** | **纯 Unity 验收仍以文本/文件静态预检为主，缺少 Editor 深度资产校验包** | 静态 PowerShell 能查 `.meta` 和 `using UnityEditor`，但查不出 Prefab 内嵌套 `Missing Script`、Addressables 循环引用或真实 Profiler 每帧 GC 数值；需要配套 C# Editor Validator + MCP 闭环 | **P0（Unity 重点深化）** |
| **GAP-3** | **生态横向缺口：尚未纳入 Claude Code 与本地私密开源 CLI** | Anthropic Claude Code（及其 Agent Teams / Native Hooks）及离线/本地模型 CLI（应对保密内网游戏项目）是重要拼图 | **P1** |
| **GAP-4** | **手动复制模板仍有摩擦，缺少一键项目初始化脚手架** | 每次开新 Unity 或 Web 项目都要手拷多个模板文件；应封装一个 `init_ai_workspace.ps1` 自动组装宪法、Skills、Hooks 与预检脚本 | **P1** |
| **GAP-5** | **缺少无头 CI/CD 与定时自动巡检落地样例** | 当前聚焦本地人机交互；下一步应把 `agy -p` / `codex exec` / `dsh` 无头模式接入 PR 自动盲审与定时合规巡检 | **P2** |
| **GAP-6** | **多模态与设计—程序直连（UI/场景视觉闭环验收）** | 图像/视频理解与浏览器/Unity 截图对比正在快速成熟，可升级 QA 验收层的视觉自动化能力 | **P2** |

---

## 二、周期性技术雷达与更新 SOP（建议每 4–6 周执行一次）

AI CLI 工具迭代极快，建议设定固定周期（**每 4–6 周一次轻量巡检，每季度一次中度重构**；也可使用 Antigravity `/schedule` 或系统日历设置提醒），严格按以下 4 步推进，每次控制在 **30–60 分钟**内完成。

### 1. 官方一手变更追踪雷达（每次巡检直查这些源头）

| 追踪域 | 官方一手追踪地址 | 重点盯防的变更信号 |
| :--- | :--- | :--- |
| **Antigravity (`agy` / Gemini)** | Releases JSON：[https://antigravity.google/api/releases.json](https://antigravity.google/api/releases.json)<br>Changelog：[https://antigravity.google/docs/changelog.md](https://antigravity.google/docs/changelog.md)<br>Models：[https://antigravity.google/docs/models.md](https://antigravity.google/docs/models.md) | 新模型代号与档位、Windows AppContainer 沙箱与 PowerShell 权限匹配规则变动、规则预算（24KB/20k）调整、新增 Hook 事件（如异步/HTTP Hook） |
| **OpenAI Codex CLI (GPT)** | GitHub Releases：[https://github.com/openai/codex/releases](https://github.com/openai/codex/releases)<br>官方文档：[https://developers.openai.com/codex](https://developers.openai.com/codex) | 新 GPT/Codex 模型、`config.toml` 字段废弃与迁移（如 Permission Profiles 全面替代 `sandbox_mode`）、ExecPolicy `.rules` 转正语法、Hooks/Subagents 升级 |
| **DeepSeek Harness (`dsh`)** | GitHub 仓库：[https://github.com/deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)<br>DeepSeek API 文档：[https://api-docs.deepseek.com/](https://api-docs.deepseek.com/) | DeepSeek 新代模型与缓存策略变动、`@deepseek-ai/dsh-*` 官方插件包名/配置变更、安全沙箱与 Meta-Orchestration 新能力 |
| **Unity & Web 核心 MCP** | [CoplayDev/unity-mcp](https://github.com/CoplayDev/unity-mcp)<br>[IvanMurzak/Unity-MCP](https://github.com/IvanMurzak/Unity-MCP)<br>[microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp)<br>[upstash/context7](https://github.com/upstash/context7) | 新版 MCP 传输协议（Streamable HTTP / OAuth）、Unity 6.x 新 API 适配、省 Token 查询协议更新 |
| **前沿工程范式** | [Anthropic Engineering](https://www.anthropic.com/engineering)<br>[Agent Skills Spec](https://agentskills.io)<br>[GitHub Spec Kit](https://github.com/github/spec-kit) | Harness Engineering 新验收模式、Context Compression 突破、Multi-Agent 协议（如 A2A / ACP）标准化进展 |

### 2. 每次周期巡检的“6 项失效核查表（Staleness Audit）”

- [ ] **模型代号核查**：各模板与文档中的模型名称和档位是否已过时或被新主力取代？
- [ ] **配置键名核查**：`config.toml`、`cordis.patch.yml`、`settings.json`、`hooks.json` 是否出现废弃键名或更优默认模式？
- [ ] **Windows 沙箱与权限核查**：Windows PowerShell 权限匹配限制或 AppContainer 沙箱要求是否有松动或新增红线？
- [ ] **规则瘦身清理**：过去 1 个月实战中，现有 `AGENTS.md` 里有哪些规则新版模型已天然不会再犯（可以删掉省 Token）？又踩了哪些新坑（需要升级进 P0/P1）？
- [ ] **MCP 与工具去重**：是否有本地新原生能力（如内置浏览器、原生代码检索）可以替代外部沉重 MCP？
- [ ] **自动化脚本验证**：重新跑一遍仓库链接校验与模板语法校验（JSON/TOML/YAML/PS1）。

---

## 三、分阶段迭代路线图（v1.1 → v1.2 → v2.0）

```mermaid
flowchart LR
    V10["v1.0 (当前基线)<br/>3大CLI + Common + Unity/Web规则"] --> V11["v1.1 (第1个迭代周期: +4~6周)<br/>自动化脚手架 + Unity深度Validator + 小型实测Benchmark"]
    V11 --> V12["v1.2 (第2个迭代周期: +2~3个月)<br/>新增 Claude_Code/ 与 Local_Offline/ + 跨CLI统一Plugin打包"]
    V12 --> V20["v2.0 (第3个迭代周期: +半年)<br/>无头CI/CD Agent门禁 + 视觉多模态QA闭环 + 团队级度量看板"]
```

### 阶段 v1.1：从“手册”进化为“可执行工程工具包”（目标：下一次迭代优先执行）
1. **新增一键初始化脚本 `Tools/init_ai_workspace.ps1`**：
   - 运行 `.\Tools\init_ai_workspace.ps1 -ProjectType Unity -TargetPath "E:\Projects\NewGame"` 或 `-ProjectType Web`，自动完成：生成精炼 `AGENTS.md`、拷贝对应预检/门禁 PowerShell 脚本、初始化 `.agents/skills/` 骨架与 `.agents/hooks.json`，把首日配置从 15 分钟压缩到 **30 秒**。
2. **深化纯 Unity 自动化验收包（`Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/editor_validators/`）**：
   - 补齐可直接拖入 Unity `Assets/Editor/` 的只读 C# 校验器样例：一键扫描全部 Prefab/Scene 的 `Missing Script`、检查未关闭 `RaycastTarget` 泛滥、检测重复 GUID、输出可被 Agent 解析的 JSON 报告。
3. **建立个人迷你评测基准（`Benchmarks/`）**：
   - 设计 **6 道标准化微考题**（3 道纯 Unity：战斗 Buff 0-GC 实现、序列化安全重构、Addressables 泄漏修复；3 道 Web 全栈：防 IDOR 鉴权接口、安全 DB 迁移、五态表单+E2E），每次更换主力模型、更新 CLI 或调整省 Token 规则时跑一遍记录真实耗时、Token 与一次通过率。

### 阶段 v1.2：生态横向扩容与资产插件化
1. **新增 `Claude_Code/` 专属目录**：沿用现有同构 4 子目录结构（`CLAUDE.md`、`.claude/settings.json`、Native Hooks、Agent Teams），并更新总纲对比矩阵。
2. **新增 `Local_Offline_CLI/` 专题（保密/断网项目备选）**：面向严格保密的商业游戏项目，整理本地推理（如 Ollama / vLLM + DeepSeek 开源权重 + `dsh` 自定义本地端点）的零外泄实践。
3. **封装可共享 Plugin 包**：将 `Unity_GameDev` 与 `Web_FullStack` 的 P0 规则、Skills 与门禁脚本打包成标准 Antigravity Plugin（`plugin.json`）与 DSH Cordis Plugin 模板，支持跨项目一键安装与版本升级。

### 阶段 v2.0：迈向团队级无头自动化与多模态闭环
1. **无头 PR 盲审与夜间巡检（CI/CD Headless Agents）**：沉淀基于 `agy -p --output-format json` 与 `codex exec` 的 PR 自动 Diff 盲审流水线（专门查 P0 红线与测试篡改）。
2. **多模态视觉验收规范**：在 Unity 与 Web QA 规则中接入截图/录屏对比闭环（UI 多分辨率穿帮自动识别、Shader 异常粉屏识别）。
3. **版本变更日志 `CHANGELOG.md`**：记录手册体系从 v1.0 起每次模型更替与范式迁移的演进史。

---

## 四、下次迭代直接复制即用的“增量巡检 Prompt 模板”

过 4–6 周当你需要跟进最新 AI 进展并迭代本仓库时，**无需从头解释需求**——直接在本工作区打开你正在用的 AI CLI，粘贴以下 Prompt 即可进入标准化迭代流程：

```markdown
/plan 请按照本目录 `Next_Iteration_Plan.md` 的周期巡检 SOP，对 `e:\AIProject\AIPlan\AI_Usage\AI_Model_and_CLI_Analysis` 执行一次增量技术雷达核验与迭代规划：

1. **一手情报核验**：联网核查自上次基线日期（见 Next_Iteration_Plan.md 顶部日期）以来，以下对象的官方最新变更：
   - OpenAI Codex CLI（模型、config.toml、Permission Profiles、ExecPolicy、Hooks）
   - DeepSeek Harness (`dsh`)（Cordis 插件生态、权限预设、DeepSeek 最新模型与缓存特性）
   - Google Antigravity (`agy`)（`releases.json` / `changelog.md` / `models.md` / Windows 沙箱与权限规则 / Hooks）
   - 纯 Unity 游戏开发相关 MCP（CoplayDev/unity-mcp、IvanMurzak/Unity-MCP）与 Web 验收工具（Playwright/Chrome DevTools MCP）
   - 最新 AI 工程框架（防幻觉、防偷懒验收、省 Token、多 Agent 协作）

2. **现状 Diff 诊断**：逐一比对本仓库现有文档与模板，输出《过时与新增项差异清单》（明确列出：哪些配置键名/模型代号已失效、哪些新特性值得补充、哪些规则已可删减瘦身）。

3. **结合路线图给本轮迭代计划**：从 `Next_Iteration_Plan.md` 的 v1.1 / v1.2 Backlog 中挑选本轮最高 ROI 的 1–2 个升级项，连同过时项修复一起生成详细实施计划提交我审批；所有脚本依然优先兼容 Windows PowerShell（不禁用 Python 3），继续跳过环境安装教程，优先深挖纯 Unity 游戏开发与 Web 全栈实战。
```

---

返回：[总纲手册 README](./README.md)
