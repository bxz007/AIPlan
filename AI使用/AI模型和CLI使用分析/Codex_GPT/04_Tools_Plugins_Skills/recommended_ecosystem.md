# Codex CLI 推荐工具、MCP、Skills 与协作生态

> 对应需求：`1.c`（GPT - Codex CLI 专属推荐）。跨 CLI 通用选型原则与 MCP 过载避坑提醒见 [通用 MCP 与高效工具清单](../../Common/05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md)。

---

## 1. Codex 原生 MCP 管理与高 ROI 挂载推荐

Codex 支持通过 `codex mcp` 子命令一键注册或在 `config.toml` 中声明式配置 `[mcp_servers.<name>]`。**强烈建议只在全局挂 `context7`，其余项目型 MCP 写入对应仓库的 `.codex/config.toml`（Trust 后自动激活），避免全局工具膨胀！**

### 快速注册与管理命令
```powershell
# 注册最新官方文档查询 MCP（防框架版本 API 幻觉）
codex mcp add context7 -- npx -y @upstash/context7-mcp

# Web 全栈项目建议（建议挂到项目级 .codex/config.toml）
codex mcp add playwright -- npx -y @playwright/mcp

# 查看当前生效的 MCP 列表
codex mcp list
```

### 面向两个目标行业的最优 Codex MCP 组合

| 目标行业 | 推荐挂载组合（保持总数 ≤ 3） | 明确用途 |
| :--- | :--- | :--- |
| **纯 Unity 游戏开发（重点）** | 1. **CoplayDev `unity-mcp`** 或 **IvanMurzak `Unity-MCP`**<br>2. **`context7`**（查 Unity 6 / UniTask / URP 文档）<br>3. 本地 CLI 组合：`rg` + `fd` + `unity_precheck.ps1` | 打通 Unity Console 报错、场景/资产读写与测试执行，同时用本地脚本低 Token 完成静态红线扫描 |
| **Web 全栈开发** | 1. **`context7`**（锁死 Next.js/React/Prisma 等最新版本 API）<br>2. **`playwright`**（本地浏览器端到端 UI 与 Console/Network 验收）<br>3. 只读本地 DB MCP（可选）+ 本地 `gh` / `rg` / `ast-grep` | 实现“编码 -> 单测 -> 真实浏览器验收 -> 查 CI/PR”完整闭环 |

---

## 2. Codex 官方与高价值 Skills 生态

1. **OpenAI 官方 Skills 仓库**：[https://github.com/openai/skills](https://github.com/openai/skills) — 包含与 Codex `.agents/skills/` 原生契合的标准 Skill 范例与构建规范。
2. **Agent Skills 开放规范与跨端复用**：[https://agentskills.io](https://agentskills.io) — 遵循同一目录约定（`SKILL.md` + `scripts/` + `references/`），同一套技能可直接被 Codex、DeepSeek Harness 与 Antigravity 共享。
3. **强烈建议在项目中自建的 3 个高频 Skill**：
   - `unity-precheck-and-test`：封装 [unity_precheck.ps1](../../Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/templates/unity_precheck.ps1) + Unity MCP/Batchmode 测试流；
   - `spec-to-tasks`：按 [GitHub Spec Kit](https://github.com/github/spec-kit) 思路把策划/产品 Spec 拆为带边界用例与验收条件的原子任务清单；
   - `independent-diff-review`：按 [独立 Verifier 提示词](../../Common/04_Frontier_Frameworks/assets/anti_laziness_prompt_kit.md#三独立-verifier防自证清白审查提示词模板) 对当前分支 Diff 做安全、性能与反偷懒审查。

---

## 3. Codex 内置杀手级工作流能力

| 能力 | 最佳使用姿势 | 实用价值 |
| :--- | :--- | :--- |
| **Subagents (`spawn_agent`)** | 遇到大型代码库探索或多模块并行检查时，显式指示 Codex 派发只读子代理并发调研，只回传精炼文件行号摘要 | 子代理自动继承父会话沙箱与权限边界，既隔离主上下文防 Token 爆炸，又保证不越权 |
| **多 Profile 一键切换 (`--profile`)** | 在 `~/.codex/config.toml` 预置 `dev`（均衡开发）、`review`（只读高推理审阅）、`fast`（轻量速改）三套 Profile | 一条命令 `codex --profile review` 秒切只读高推理审计态，彻底告别手工反复改配置 |
| **非交互批处理 (`codex exec`)** | 配合 PowerShell 在本地 Git hook 或发版前运行只读自动化审查 | 将 Codex 变成确定性工程流水线的一环 |
| **Codex App / IDE 联动** | 复杂 Diff 审阅或并行多线程会话可配合 `codex app` / IDE 扩展使用，底层共享同一套 `~/.codex/config.toml` 与 `AGENTS.md` | CLI 负责极速脚本化执行，App/IDE 负责可视化审查 |

---

返回：[Codex 专题首页](../README.md) | 查看可直接套用模板：[config.toml.example](../templates/config.toml.example) | [default.rules.example](../templates/default.rules.example)
