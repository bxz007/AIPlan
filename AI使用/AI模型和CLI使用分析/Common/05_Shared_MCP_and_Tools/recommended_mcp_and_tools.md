# 跨 CLI 通用工具、MCP Server 与高效生态推荐

> 对应需求：`1.c`（通用跨平台层）。三大 CLI 的原生专属插件、内置 Skill 与命令配置请进一步查阅：
> - [Codex CLI 专属生态推荐](../../Codex_GPT/04_Tools_Plugins_Skills/recommended_ecosystem.md)
> - [DeepSeek Harness (`dsh`) 专属插件与生态推荐](../../DeepSeek_Harness/04_Tools_Plugins_Skills/recommended_ecosystem.md)
> - [Antigravity (`agy`) 专属插件与内置 Skill 推荐](../../Antigravity_Gemini/04_Tools_Plugins_Skills/recommended_ecosystem.md)

---

## 1. 先立一个反直觉铁律：严禁“MCP 收集癖”

新手常犯的错误是一口气在全局装上 10~20 个 MCP Server。**千万不要这样做！**
- **证据与原理**：每挂载一个 MCP Server，其所有工具的 JSON Schema 描述都会注入系统上下文（通常一个复杂 MCP 消耗 2,000 ~ 10,000+ Token）。同时启用过多工具不仅**每轮白白烧 Token**，还会显著降低 LLM 选择正确工具的准确率（Tool Selection Degradation）。
- **黄金准则**：
  - **全局常驻 MCP 控制在 1–2 个最高频刚需**（例如文档防幻觉 `Context7`）；
  - **项目专用 MCP 按项目配置或随用随开**（例如 Unity 项目只挂 Unity MCP，Web 项目只挂 Playwright/DB MCP）；
  - **优先用本地高性能 CLI 替代低效 MCP**：如果本地已有 `rg`、`gh`、`dotnet`、`pnpm`，通过受控 Shell 调用往往比包一层 MCP 更省 Token 且更可控。

---

## 2. 强烈推荐的通用 MCP Server（按 ROI 排序）

| MCP Server | 核心解决的问题 | 适用行业 | 推荐配置方式 / 仓库来源 | 权限建议 |
| :--- | :--- | :--- | :--- | :--- |
| **Context7** (`@upstash/context7-mcp`) | **防 API 幻觉第一神器**：实时拉取任意主流框架/库对应版本的最新官方文档与代码示例（React/Next/Prisma/Tailwind/UniTask 等），根治模型记忆滞后瞎编 API | Web 全栈 / Unity 通用 | `npx -y @upstash/context7-mcp` <br>GitHub: [upstash/context7](https://github.com/upstash/context7) | **L0 Allow**（纯只读文档查询） |
| **CoplayDev `unity-mcp`**（原 `justinpbarnett/unity-mcp`） | **纯 Unity 开发核心桥接**：让 AI 直接读写 Unity 场景层级、组件、脚本编译状态、Console 报错与运行测试，无需人工反复复制报错截图 | **纯 Unity 游戏开发（必看）** | Unity Package Manager Git URL + 本地 MCP Server <br>GitHub: [CoplayDev/unity-mcp](https://github.com/CoplayDev/unity-mcp) | 读场景/Console **L0 Allow**；删改场景对象/执行批处理 **L2 Ask** |
| **IvanMurzak `Unity-MCP`**（AI Game Developer） | **高阶 Unity 桥接 + 省 Token 查询**：提供紧凑查询语言 RQL、Roslyn 编译与 `[AiTool]` C# 特性一键暴露游戏内调试工具，支持 Cinemachine/Animation/Timeline 扩展 | **纯 Unity 游戏开发（进阶）** | `unity-mcp-cli` / OpenUPM `com.ivanmurzak.unity.mcp` <br>GitHub: [IvanMurzak/Unity-MCP](https://github.com/IvanMurzak/Unity-MCP) | 同上：读写分离授权 |
| **Playwright MCP** (`@playwright/mcp`) / **Chrome DevTools MCP** | **Web 全栈自动化验收**：让 Agent 通过可访问性树（Accessibility Snapshot，远比纯截图省 Token！）驱动真实浏览器点击、填表、查 Console/Network 报错并完成 E2E 回归 | **Web 全栈（必看）** | `npx -y @playwright/mcp` <br>GitHub: [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp) / [ChromeDevTools/chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp) | 仅对 `localhost` 放行 **L1**，外网 **L2 Ask** |
| **GitHub MCP**（或直接用 `gh` CLI） | 精准查 Issue、拉 PR Diff、审评论、管理分支与 CI 失败日志 | 全行业 | [github/github-mcp-server](https://github.com/github/github-mcp-server)（若本机已配 `gh` CLI，推荐优先用 `gh` 省上下文） | 只读查询 **L0**，写 PR/评论/合并 **L2 Ask** |
| **只读数据库 MCP（Postgres / SQLite）** | 让 AI 直接查真实表 Schema、索引与 `EXPLAIN ANALYZE`，杜绝猜字段名或写慢查询 | **Web 全栈** | 各数据库官方/社区 MCP（务必用**只读账号**连接本地或测试库） | 强制只读账号 + **L0/L1**；严禁直连生产库 |
| **Sequential Thinking**（仅弱推理模型需要） | 为不支持原生深度思考的轻量模型补充结构化拆解链 | 仅限非推理模型 | 注：**Gemini 4 Neon / Codex 推理档位 / DeepSeek R/V4 思考模式已有原生思考链，无需再挂此 MCP 浪费 Token** | 按需 |

---

## 3. 极大提升效率与省 Token 的本地 CLI 辅助工具

相比昂贵的 MCP，以下 4 个零常驻 Token 成本的本地 CLI 工具是让 AI Coding Agent 提速 3–5 倍、省 50%+ Token 的秘密武器（建议在项目 `AGENTS.md` 中明确告诉 Agent 优先调用它们）：

| 工具 | 核心用途 | 为什么对 AI 极其重要（省 Token 证据） | 来源 |
| :--- | :--- | :--- | :--- |
| **`ripgrep` (`rg`)** | 毫秒级正则代码搜索，默认自动忽略 `.gitignore`（`Library/`、`node_modules/`、`Temp/`） | 在 Unity 项目中 `Library/` 动辄数万文件，不用 `rg` 极易扫爆上下文；`rg -n` 直接返回精确行号，配合切片读取省 80% 读文件 Token | [BurntSushi/ripgrep](https://github.com/BurntSushi/ripgrep) |
| **`fd`** | 极速文件路径查找（默认遵守 `.gitignore`） | 替代笨重且常返回 `Library/` 噪音的递归列目录命令 | [sharkdp/fd](https://github.com/sharkdp/fd) |
| **`ast-grep` (`sg`)** | 基于 Tree-sitter AST 的结构化代码搜索与批量重构（支持 C# / TypeScript / TSX / JS / Python） | 正则搜 `Update(` 会匹配大量注释和字符串；`ast-grep` 能按语法树精准匹配类、方法、Hook 调用，极大减少误改与幻觉 | [ast-grep/ast-grep](https://github.com/ast-grep/ast-grep) |
| **`gh` (GitHub CLI)** | 命令行操作 PR / Issue / Actions 日志 | 用 `gh run view --log-failed` 只拉失败日志，比拉整份日志或挂完整 GitHub MCP 省数千 Token | [cli/cli](https://github.com/cli/cli) |

---

## 4. 值得关注的跨 CLI 开放 Skill 与规范生态

由于 Codex、DeepSeek Harness 与 Antigravity 均支持 `SKILL.md` 规范，以下开放生态资源可以“写一次，三端通用”：

1. **Agent Skills 开放规范与官方/社区技能仓库**：
   - Agent Skills 规范（`SKILL.md` frontmatter + `scripts/` + `references/`）：[https://agentskills.io](https://agentskills.io)
   - Anthropic 官方开源 Skills 示例集（含 `skill-creator`、文档/测试/前端设计等高质量参考实现）：[https://github.com/anthropics/skills](https://github.com/anthropics/skills)
   - OpenAI 官方 Skills 示例集（与 Codex `.agents/skills` 直接兼容）：[https://github.com/openai/skills](https://github.com/openai/skills)
2. **Spec-Driven Development（SDD）工具套件**：
   - **GitHub Spec Kit**：将 `specify -> plan -> tasks -> implement` 固化为标准模板与命令行工作流，显著减少策划与程序交接中的需求漂移：[https://github.com/github/spec-kit](https://github.com/github/spec-kit)
   - **OpenSpec**：轻量级变更驱动 Spec 框架，适合在存量代码库里按特性增量维护规格文档与验收清单：[https://github.com/Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec)
3. **社区实用技巧（Unity & Web 专属）**：
   - **Unity 侧**：将本项目中 `Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/` 的性能红线与 `.meta`/GUID 保护脚本封装为一个项目级 Skill（`.agents/skills/unity-qa-gate/SKILL.md`），每次改动后自动触发核查。
   - **Web 侧**：将 Prisma/SQL 迁移评审 + Playwright 核心路径冒烟封装为项目级 Skill（`.agents/skills/web-release-gate/SKILL.md`）。

---

返回：[Common 目录](../README.md) | 查看各 CLI 专属生态：[Codex](../../Codex_GPT/04_Tools_Plugins_Skills/recommended_ecosystem.md) / [DSH](../../DeepSeek_Harness/04_Tools_Plugins_Skills/recommended_ecosystem.md) / [Antigravity](../../Antigravity_Gemini/04_Tools_Plugins_Skills/recommended_ecosystem.md)
