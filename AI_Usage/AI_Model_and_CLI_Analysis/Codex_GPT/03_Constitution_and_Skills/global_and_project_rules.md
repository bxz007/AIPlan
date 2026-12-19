# Codex CLI 全局与项目宪法规则及 Skills 配置指南

> 对应需求：`1.b.3`（GPT - Codex CLI 专属落地）。跨 CLI 单源复用原则与 Windows HardLink 同步脚本请参考 [跨 CLI 统一宪法架构](../../Common/03_Universal_Constitution_Spec/cross_cli_constitution_guide.md)。

---

## 1. Codex 三件套落地地图（设置 + 宪法 + Skills）

| 能力维度 | 全局生效路径（所有项目共享） | 项目生效路径（入 Git 团队共享） | 生效规则与上限证据 |
| :--- | :--- | :--- | :--- |
| **运行设置与安全** | `~/.codex/config.toml` | `<repo>/.codex/config.toml` | 项目级 `.codex/config.toml` **仅在仓库被标记为 Trusted 后加载** |
| **命令权限规则** | `~/.codex/rules/*.rules` | `<repo>/.codex/rules/*.rules` | 通过 `prefix_rule` 精细放行/确认/拦截外部命令 |
| **常驻宪法规则** | `~/.codex/AGENTS.md` | `<repo>/AGENTS.md` 及任意子目录 `AGENTS.md` | 从全局 → 仓库根 → 当前工作目录（CWD）**层级发现合并**，更贴近 CWD 的局部规则优先级更高；**默认总合并体积上限 32 KiB**，超出将被截断 |
| **按需渐进技能** | `~/.agents/skills/<name>/SKILL.md` | `<repo>/.agents/skills/<name>/SKILL.md` | 渐进式披露：仅按需激活完整正文，可附带 `scripts/`、`references/` 及 skill 级 frontmatter Hooks |

---

## 2. 科学切分全局 vs 项目 vs 子目录宪法（严防撞 32 KiB 截断墙）

由于 Codex 对合并后的 `AGENTS.md` 设有 **32 KiB 预算上限**，强烈建议按如下配额分配，留出 50% 以上余量避免静默截断：

1. **全局 `~/.codex/AGENTS.md`（预算 ≤ 3 KiB）**
   - 放跨项目不变的个人铁律：中文回答风格、防幻觉证据要求、省 Token 检索纪律（优先 `rg`/`fd`/`ast-grep`、禁整文件盲读）、Windows PowerShell 5.1+ 语法偏好。
   - 建议直接通过 [Windows HardLink 脚本](../../Common/03_Universal_Constitution_Spec/cross_cli_constitution_guide.md#3-windows-powershell-一键建立全局宪法单源同步) 链接到 `~/.agents/AGENTS.md`，与 DSH / Antigravity 共享同一份文件。
2. **项目根 `<repo>/AGENTS.md`（预算 ≤ 8 KiB）**
   - 放项目技术栈精确版本、核心目录地图、权威 Build/Lint/Test 命令、以及从 [Unity 规则](../../Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/templates/AGENTS.unity.snippet.md) 或 [Web 规则](../../Common/02_Role_Rules_P0_P1_P2/Web_FullStack/templates/AGENTS.web.snippet.md) 精选出的 P0/P1 红线。
3. **子目录局部 `AGENTS.md`（按需设置，每个 ≤ 3 KiB）**
   - 例如在 Unity 项目中：
     - `Assets/Scripts/Combat/AGENTS.md`：只写战斗帧同步与 0 GC 细则；
     - `Assets/Tests/AGENTS.md`：只写 EditMode/PlayMode 测试编写约定；
   - 例如在 Web 全栈 Monorepo 中：
     - `apps/web/AGENTS.md`：只写 React/Next.js RSC 与五态规则；
     - `services/api/AGENTS.md`：只写鉴权与 Prisma 迁移红线。
   - **好处**：当 Codex 在前端目录干活时，根本不会加载后端和战斗系统的细则，既省 Token 又防规则干扰。

---

## 3. 用 `.agents/skills/` 承载复杂 SOP 与 P2 建议规则

将高频但非每轮必用的流程（例如“Unity 发版前资产与性能验收”、“Web PR 安全审计”、“策划 Spec 边界评审”）写成标准 Skill 放在 `<repo>/.agents/skills/<skill-name>/SKILL.md`：
- **核心写法要点**：YAML frontmatter 中的 `description` 决定 Codex 何时自动触发该 Skill，**必须用清晰具体的触发条件句式**（例如：“当用户要求审查 Unity 战斗脚本或执行提交前资产检查时使用”）；
- **Hooks 联动**：Codex 支持在 `config.toml` 或 `SKILL.md` frontmatter 中配置生命周期钩子（`PreToolUse`、`PostToolUse`、`SessionStart`、`UserPromptSubmit`），实现激活特定 Skill 时自动启用对应校验门禁；
- **大参考资料下沉**：把 500 行的数值表规范或 API 对照表放进同目录 `references/` 下，在 `SKILL.md` 中用相对路径链接，只在真正查表时按需读取。

---

## 4. 验证你的宪法与技能是否按预期生效

配置完成后，不要靠猜，直接做 30 秒验证：
1. 在目标子目录启动 `codex`，第一句询问：“请简要列出你当前已加载的 `AGENTS.md` 路径、核心 P0 约束及可用 Skills 名称（不要修改任何文件）。”
2. 核对回答中是否精准包含你的全局规则、项目根规则与当前子目录规则，且没有任何末尾条文丢失（验证未撞 32 KiB 上限）。

---

配套模板：[AGENTS.codex.example.md](../templates/AGENTS.codex.example.md) | 下一章：[Codex 推荐工具、MCP 与生态](../04_Tools_Plugins_Skills/recommended_ecosystem.md)
