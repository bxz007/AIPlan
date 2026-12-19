# 跨 CLI 统一宪法规则架构指南（一份宪法，三端复用）

> 对应需求：`1.b.3` 通用架构层（具体到各 CLI 的发现路径、预算上限与配置文件详见 [Codex 宪法与 Skill](../../Codex_GPT/03_Constitution_and_Skills/global_and_project_rules.md)、[DSH 宪法与 Skill](../../DeepSeek_Harness/03_Constitution_and_Skills/global_and_project_rules.md)、[Antigravity 宪法与 Skill](../../Antigravity_Gemini/03_Constitution_and_Skills/global_and_project_rules.md)）。

---

## 1. 为什么必须区分“设置 + 常驻宪法 + 按需 Skill”三层？

新手最常见的错误是把所有开发规范、API 文档、业务背景全堆进一个巨大的 `AGENTS.md`（或 `GEMINI.md`）里。**这会直接触发三大工程灾难（均有官方实测依据）**：

1. **硬截断与静默降级**：
   - **证据 1（Antigravity 官方 `docs/rules.md`）**：单个规则文件硬上限 **24 KB（24,000 bytes）**，超出直接按行截断；全部常驻规则共享 **20,000 Token 规则总预算（`defaultRulesBudget`）**，超出预算的规则会被降级为文件路径指针而不再内联！
   - **证据 2（OpenAI Codex 官方文档）**：层级 `AGENTS.md` 默认合并总大小上限为 **32 KiB**，超出部分同样会被截断丢弃。
2. **指令稀释（Instruction Dilution / Context Rot）**：
   - **证据（Anthropic *Effective Context Engineering for AI Agents*）**：随着系统上下文塞入大量当前任务无关的规则，模型对真正关键的 P0 红线的注意力显著下降，且每轮对话都在重复为无效文本付 Token 账单。
3. **跨工具维护分裂**：
   - 当你在同一台机器或同一个仓库里混用 Codex、DeepSeek Harness 和 Antigravity 时，分别维护三份提示词必然在两周内彻底漂移。

**正确架构：严格分离三层职责**

| 层级 | 承载内容 | 加载时机 | 建议体量上限 | 跨端统一载体 |
| :--- | :--- | :--- | :--- | :--- |
| **第 1 层：运行设置（Settings / Security）** | 默认模型、思考档位、OS 沙箱、权限白黑名单、Lifecycle Hooks | 启动时由宿主程序读取（不占 Prompt Token） | 配置精简、有版本控制 | 各 CLI 原生配置（`config.toml` / `cordis.patch.yml` / `settings.json`） |
| **第 2 层：常驻宪法（Global + Project Rules）** | 仅放 **P0 零容忍红线 + P1 高频通用约束 + 核心目录/构建命令地图** | 每轮会话自动注入（Always-on） | **全局 ≤ 100 行（~3 KB）**<br>**项目根 ≤ 200 行（~8 KB）**<br>**子目录按需 ≤ 60 行** | **统一写进 `AGENTS.md`**（三端原生支持！） |
| **第 3 层：按需程序手册（Skills）** | **P2 建议规则**、复杂多步流程（如 Unity 打包验收、DB 迁移流程、PR 审查清单）、脚本与参考文档 | **渐进披露（Progressive Disclosure）**：常驻仅注入 `name + description`，命中任务时才按需读取全文 | 单个 `SKILL.md` ≤ 300 行，大资料下沉到 `references/` | **统一放在 `.agents/skills/<name>/SKILL.md`**（三端事实标准！） |

---

## 2. “一份宪法、三端复用”的目录拓扑与映射表

令人欣慰的是，截至 2026 年，**OpenAI Codex CLI、DeepSeek Harness (`dsh`)、Google Antigravity (`agy`) 三者已经高度收敛到 `AGENTS.md` + `.agents/skills/` 开放约定**！

### 2.1 三端路径对照总表

| 作用域 | 唯一事实源（推荐） | OpenAI Codex CLI | DeepSeek Harness (`dsh`) | Google Antigravity (`agy`) |
| :--- | :--- | :--- | :--- | :--- |
| **全局个人设置** | 各自维护 | `~/.codex/config.toml` | `$DSH_HOME/cordis.patch.yml` | `~/.gemini/antigravity-cli/settings.json` |
| **全局个人宪法** | `~/.agents/AGENTS.md`（符号链接分发） | `~/.codex/AGENTS.md` | `~/.dsh/AGENTS.md` | `~/.gemini/config/AGENTS.md` 或 `GEMINI.md` |
| **全局个人 Skills** | `~/.agents/skills/` | `~/.agents/skills/`（或 `~/.codex/skills/`） | `~/.agents/skills/`（原生扫描） | `~/.gemini/config/skills/`（可用 `skills.json` 指向 `~/.agents/skills`） |
| **项目根宪法** | `<repo>/AGENTS.md`（入 Git） | `<repo>/AGENTS.md`（原生自动读取） | `<repo>/AGENTS.md`（原生自动读取） | `<repo>/AGENTS.md`（原生自动读取；若需 Antigravity 专属补充可另置薄 `GEMINI.md`） |
| **子目录局部宪法** | `<repo>/Assets/Scripts/AGENTS.md` 等 | 从 CWD 向上遍历到仓库根合并 | 从 CWD 向上遍历到仓库根合并 | 从 CWD 向上遍历到仓库根合并（按路径去重） |
| **项目级 Skills** | `<repo>/.agents/skills/<skill>/SKILL.md` | 原生自动发现 | 原生自动发现（`dsh-skill-filesystem`） | 原生自动发现 |
| **项目级安全/Hooks** | 各 CLI 专用子配置 | `.codex/config.toml` + `.codex/rules/*.rules` | 项目级 `cordis.patch.yml` / 插件配置 | `.agents/hooks.json` + `.agents/plugins/` |

---

## 3. Windows PowerShell 一键建立“全局宪法单源同步”

为了避免 `~/.codex/AGENTS.md`、`~/.dsh/AGENTS.md`、`~/.gemini/config/AGENTS.md` 三处内容各改各的，推荐在 Windows 上以 `~\.agents\AGENTS.md` 为唯一事实源，并用 PowerShell 建立同步（优先硬链接/符号链接；若未开启开发者模式则用一键拷贝脚本同步）：

```powershell
# PowerShell 5.1+：将 ~\.agents\AGENTS.md 同步到 Codex / DSH / Antigravity 全局规则位
# 说明：硬链接（HardLink）在 Windows 同盘符下无需管理员权限，且三端实时共享同一份文件！
$source = Join-Path $HOME '.agents\AGENTS.md'
if (-not (Test-Path $source)) {
    throw "请先创建唯一事实源: $source"
}

$targets = @(
    (Join-Path $HOME '.codex\AGENTS.md'),
    (Join-Path $HOME '.dsh\AGENTS.md'),
    (Join-Path $HOME '.gemini\config\AGENTS.md')
)

foreach ($t in $targets) {
    $dir = Split-Path -Parent $t
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    if (Test-Path $t) { Remove-Item -Force $t }
    New-Item -ItemType HardLink -Path $t -Target $source | Out-Null
    Write-Output "Linked (HardLink): $t -> $source"
}
```

> **Windows 实战提示**：
> - `New-Item -ItemType HardLink` 在同一 NTFS 分区（都在 `C:\Users\<你>\` 下）**不需要管理员权限、不需要开 Windows 开发者模式**，比 SymbolicLink 省心得多！
> - 对于全局 Skills 目录（目录不能建 HardLink），可用 **Directory Junction**（同样免管理员权限）：
>   ```powershell
>   # 让 Antigravity 通过 ~/.gemini/config/skills.json 指向 ~/.agents/skills 更优雅（推荐）；
>   # 或用 Junction：cmd /c mklink /J "$HOME\.gemini\config\skills" "$HOME\.agents\skills"
>   ```

---

## 4. 写好宪法规则的 6 条黄金法则

1. **只写“反直觉 + 项目特有 + 会犯错”的规则**：不要写“代码要整洁、变量名要有意义”这种模型本来就知道的废话，浪费 Token。
2. **用“禁止什么 + 替代动作是什么 + 如何验收”的刚性句式**：
   - 差：“注意 Unity 性能。”
   - 好：“**[P0]** 禁止在 `Update/FixedUpdate/LateUpdate` 中使用 `GetComponent`、`Find`、LINQ、字符串拼接或 `new` 分配堆内存；引用必须在 `Awake` 缓存，高频容器使用对象池；提交前必须给出无新增热路径 GC Alloc 的检查说明。”
3. **全局规则只放个人铁律，项目规则只放仓库事实**：
   - 全局（`~/.agents/AGENTS.md`）：语言偏好、防幻觉证据要求、省 Token 检索纪律、安全红线、沟通简洁度。
   - 项目（`<repo>/AGENTS.md`）：技术栈版本、精确的 Build/Test/Lint 命令、目录边界、架构禁区、三角色 P0/P1 规则。
4. **分模块目录放局部 `AGENTS.md`**：例如在大型 Monorepo 中，前端 `apps/web/AGENTS.md` 只放前端约束，服务端 `services/api/AGENTS.md` 只放接口/数据库约束，Unity `Assets/Scripts/Combat/AGENTS.md` 只放战斗帧同步规则——只有进入对应目录时才加载，极度省 Token。
5. **用 Skill 承接“偶尔才做、但步骤复杂”的 SOP**：例如“Unity Addressables 打包前检查”、“Prisma 生产数据库迁移审查”、“UI 回归截图验收”，写进 `.agents/skills/<name>/SKILL.md`，平时仅消耗 ~50 Token 的摘要。
6. **建立“纠错即沉淀”闭环**：每当 AI 犯了一个会再次发生的低级错，不要只骂它一句——立刻把教训提炼成 1–2 行刚性规则补进项目 `AGENTS.md`（在 Antigravity 中可直接用 `/learn` 自动提炼），同时每 2–4 周做一次**规则瘦身清理**，删掉模型已不再犯错或过时的条目。

---

## 5. 开箱即用模板资产

- [全局个人宪法模板 (`GLOBAL_AGENTS.template.md`)](./templates/GLOBAL_AGENTS.template.md)
- [项目级宪法模板 (`PROJECT_AGENTS.template.md`)](./templates/PROJECT_AGENTS.template.md)
- [跨 CLI 通用 Skill 模板 (`SKILL.template.md`)](./templates/SKILL.template.md)

---

返回：[Common 目录](../README.md) | 下一章：[通用 MCP 与高效工具清单](../05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md)
