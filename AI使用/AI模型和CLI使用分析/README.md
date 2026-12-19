# AI 模型与 CLI 实战使用建议手册（2026 权威实战版）

> **建设目标**：彻底告别新上手 LLM 与 AI Coding CLI 时的“盲用、瞎配、不是弹窗点到麻木就是裸奔出事故、规则写成裹脚布、Token 白白烧光、AI 偷懒看不出来”。
> **覆盖生态**：以 **GPT — OpenAI Codex CLI**、**DeepSeek — DeepSeek Harness (`dsh`)**、**Gemini — Google Antigravity (`agy`)** 三大代表体系为蓝本，提炼跨模型共性方法论沉淀在 `Common/`，并针对 **纯 Unity 游戏开发（重点）** 与 **Web 全栈开发** 两大业务线给出可机械验收的三角色宪法规则与 Windows PowerShell 实战资产。
> **范围约定**：全套手册**跳过环境与安装环节**，聚焦安装完成后的前置核心配置、安全均衡、规则体系、生态选型与前沿工程框架。

---

## 一、全站架构与快速跳转索引

```mermaid
flowchart TD
    Hub["README.md (当前总纲 · 选型 · 上手清单 · 反模式)"]

    Hub --> Common["Common/ (跨模型与跨 CLI 通用体系)"]
    Hub --> Codex["Codex_GPT/ (GPT + Codex CLI)"]
    Hub --> DSH["DeepSeek_Harness/ (DeepSeek + dsh)"]
    Hub --> AGY["Antigravity_Gemini/ (Gemini + agy)"]
    Hub --> Next["Next_Iteration_Plan.md (周期迭代演进计划)"]

    Common --> Sec["01_Security_Philosophy<br/>安全四级心智与权限矩阵"]
    Common --> Roles["02_Role_Rules_P0_P1_P2<br/>策划 / 程序 / QA 规则"]
    Roles --> Unity["Unity_GameDev/ (重点深挖)"]
    Roles --> Web["Web_FullStack/"]
    Common --> Const["03_Universal_Constitution_Spec<br/>一份宪法三端复用 + HardLink 同步"]
    Common --> Front["04_Frontier_Frameworks<br/>e.1幻觉 / e.2验收 / e.3省Token / e.4多Agent"]
    Common --> MCP["05_Shared_MCP_and_Tools<br/>通用 MCP 与高效 CLI 工具"]
```

### 入口 A：按核心任务与需求项快速直达

| 需求项 | 主题 | 通用层入口 (`Common/`) | 三大 CLI 专属落地入口 |
| :--- | :--- | :--- | :--- |
| **`1.b.1`** | CLI 基础重要设置与注意事项（建议+证据） | — | [Codex 设置](./Codex_GPT/01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md) · [DSH 设置](./DeepSeek_Harness/01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md) · [Antigravity 设置](./Antigravity_Gemini/01_CLI_Settings_and_Caveats/cli_settings_and_caveats.md) |
| **`1.b.2`** | 安全授权均衡策略（防事故又防弹窗疲劳） | [安全四级心智](./Common/01_Security_Philosophy/security_authorization_model.md) · [权限矩阵](./Common/01_Security_Philosophy/permission_matrix_template.md) | [Codex 安全](./Codex_GPT/02_Security_and_Approval/security_and_approval.md) · [DSH 安全](./DeepSeek_Harness/02_Security_and_Approval/security_and_approval.md) · [Antigravity 安全](./Antigravity_Gemini/02_Security_and_Approval/security_and_approval.md) |
| **`1.b.3`** | 全局与项目基础宪法（设置 + 规则 + Skill） | [一宪三端架构](./Common/03_Universal_Constitution_Spec/cross_cli_constitution_guide.md) · [通用模板](./Common/03_Universal_Constitution_Spec/templates/PROJECT_AGENTS.template.md) | [Codex 宪法](./Codex_GPT/03_Constitution_and_Skills/global_and_project_rules.md) · [DSH 宪法](./DeepSeek_Harness/03_Constitution_and_Skills/global_and_project_rules.md) · [Antigravity 宪法](./Antigravity_Gemini/03_Constitution_and_Skills/global_and_project_rules.md) |
| **`1.b.4`** | 三角色深度规则（P0 宪法 / P1 常规 / P2 建议） | [三角色总览](./Common/02_Role_Rules_P0_P1_P2/README.md)<br>**重点**：[纯 Unity 游戏开发](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/README.md)（[策划](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/planning_design_rules.md) / [程序](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/engineering_dev_rules.md) / [QA](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/qa_acceptance_rules.md)）<br>**并行**：[Web 全栈开发](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/README.md)（[产品](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/planning_design_rules.md) / [程序](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/engineering_dev_rules.md) / [QA](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/qa_acceptance_rules.md)） | 可直接嵌入各端 `AGENTS.md`（见各目录 `templates/`） |
| **`1.c`** | 重要且实用的工具、插件、MCP 与 Skill 推荐 | [通用 MCP 与 CLI 神器](./Common/05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md) | [Codex 生态](./Codex_GPT/04_Tools_Plugins_Skills/recommended_ecosystem.md) · [DSH 生态](./DeepSeek_Harness/04_Tools_Plugins_Skills/recommended_ecosystem.md) · [Antigravity 生态](./Antigravity_Gemini/04_Tools_Plugins_Skills/recommended_ecosystem.md) |
| **`1.e.1`** | 减少 AI 幻觉（工程 6 层防线） | [e.1 防幻觉指南](./Common/04_Frontier_Frameworks/e1_anti_hallucination.md) | 配合各端 `Context7` + Spec + 独立 Verifier 落地 |
| **`1.e.2`** | 精准提示词、防偷懒与机械验收机制 | [e.2 防偷懒与验收闭环](./Common/04_Frontier_Frameworks/e2_precision_anti_laziness_qa.md) · [任务单模板](./Common/04_Frontier_Frameworks/assets/anti_laziness_prompt_kit.md) · [Stop Gate](./Common/04_Frontier_Frameworks/assets/stop_gate_checklist.md) | [Antigravity Hooks](./Antigravity_Gemini/templates/hooks.json.example) + [Unity 预检](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/templates/unity_precheck.ps1) / [Web 门禁](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/templates/web_gate_check.ps1) |
| **`1.e.3`** | 省 Token 却不降质的提示与上下文规则 | [e.3 省 Token 指南](./Common/04_Frontier_Frameworks/e3_token_saving_rules.md) · [可粘贴纪律模块](./Common/04_Frontier_Frameworks/assets/token_discipline_rules.md) | 叠加 DeepSeek Prefix Cache / Antigravity Orchestrator & `/compact` / Codex Profiles |
| **`1.e.4`** | 多 Agent 合理指挥与协作（方案+原出处链接） | [e.4 多 Agent 协作与原方案](./Common/04_Frontier_Frameworks/e4_multi_agent_orchestration.md) | Codex `spawn_agent` / DSH Meta-Orchestration / Antigravity Orchestrator & `/swarm` |
| **`3`** | 未来周期性迭代跟进最新 AI 计划 | **[Next_Iteration_Plan.md（未来演进与周期巡检计划）](./Next_Iteration_Plan.md)** | 含 4–6 周巡检 SOP、官方 Changelog 追踪表与增量更新 Prompt |

### 入口 B：所有可直接复制落盘的实战模板与脚本资产清单

| 资产类型 | 文件路径 | 核心用途 |
| :--- | :--- | :--- |
| **全局/项目通用宪法** | [GLOBAL_AGENTS.template.md](./Common/03_Universal_Constitution_Spec/templates/GLOBAL_AGENTS.template.md) / [PROJECT_AGENTS.template.md](./Common/03_Universal_Constitution_Spec/templates/PROJECT_AGENTS.template.md) / [SKILL.template.md](./Common/03_Universal_Constitution_Spec/templates/SKILL.template.md) | 一份宪法三端复用模板 |
| **Unity 专属宪法与 PowerShell 预检** | [AGENTS.unity.snippet.md](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/templates/AGENTS.unity.snippet.md) / [unity_precheck.ps1](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/templates/unity_precheck.ps1) | `.meta`、Editor 泄漏、热路径线索一键扫 |
| **Web 全栈宪法与 PowerShell 门禁** | [AGENTS.web.snippet.md](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/templates/AGENTS.web.snippet.md) / [web_gate_check.ps1](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/templates/web_gate_check.ps1) | Diff 安全扫描 + Typecheck/Lint/Test 门禁 |
| **前沿提示与门禁包** | [token_discipline_rules.md](./Common/04_Frontier_Frameworks/assets/token_discipline_rules.md) / [anti_laziness_prompt_kit.md](./Common/04_Frontier_Frameworks/assets/anti_laziness_prompt_kit.md) / [stop_gate_checklist.md](./Common/04_Frontier_Frameworks/assets/stop_gate_checklist.md) | 省 Token 规则、6 要素任务单、Stop Gate 脚本 |
| **Codex 原生配置包** | [config.toml.example](./Codex_GPT/templates/config.toml.example) / [default.rules.example](./Codex_GPT/templates/default.rules.example) / [AGENTS.codex.example.md](./Codex_GPT/templates/AGENTS.codex.example.md) | TOML 多 Profile + ExecPolicy 规则 |
| **DSH 原生配置包** | [cordis.patch.yml.example](./DeepSeek_Harness/templates/cordis.patch.yml.example) / [AGENTS.dsh.example.md](./DeepSeek_Harness/templates/AGENTS.dsh.example.md) | Cordis 权限预设补丁 + 缓存友好宪法 |
| **Antigravity 原生配置包** | [settings.json.example](./Antigravity_Gemini/templates/settings.json.example) / [hooks.json.example](./Antigravity_Gemini/templates/hooks.json.example) / [pretool_guard.ps1](./Antigravity_Gemini/templates/pretool_guard.ps1) / [GEMINI.example.md](./Antigravity_Gemini/templates/GEMINI.example.md) | Windows `regex:` 权限 + `PreToolUse`/`Stop` 双门禁 |

---

## 二、三大代表体系横向对比与选型决策矩阵（全局综合）

| 对比维度 | GPT — OpenAI Codex CLI | DeepSeek — DeepSeek Harness (`dsh`) | Gemini — Google Antigravity (`agy` / App) |
| :--- | :--- | :--- | :--- |
| **核心架构哲学** | 7 层 `config.toml` + OS 沙箱 + ExecPolicy 工程稳健派 | Cordis “万物皆插件”开源可组装运行态 + 跨工具元编排 | 一体化 AI-First 平台（CLI/App/IDE 统一）+ 双模接力 + 6 事件 Hooks |
| **主力配置入口** | `~/.codex/config.toml` + `<repo>/.codex/config.toml`（需 Trust） | `$DSH_HOME/cordis.patch.yml`（覆盖 `cordis.yml`） | `~/.gemini/antigravity-cli/settings.json` + `.agents/hooks.json` |
| **均衡安全最优配方** | `workspace-write` + `on-request` + `.rules` 白黑名单 | `@deepseek-ai/dsh-permission-presets` 默认 `workspace-write + ask` | **`agentMode: "auto"`**（或 `proceed-in-sandbox` + `enableTerminalSandbox: true`）+ `PreToolUse` Hook |
| **Windows 最大避坑点** | Unity 项目勿放 WSL 跨盘；项目配置需先设 `trusted` | 第三方/Creator Mode 插件具完整宿主机代码权限，须先审源码 | **Windows PowerShell 下禁用命令前缀匹配**，权限规则必须用 `regex:`；沙箱需 Win11 24H2 (2026-08+) |
| **宪法与预算上限** | 层级 `AGENTS.md`（**合并上限 32 KiB**）+ `.agents/skills/` | `dsh-agent-instructions` 层级 `AGENTS.md` + `dsh-skill-filesystem` | 层级 `GEMINI.md`/`AGENTS.md`（**单文件 24 KB / 总规则预算 20k Token**）+ `.agents/skills/` + Plugins |
| **省钱 / 省配额王牌** | `--profile fast/dev/deep` 分档推理 + 订阅计划登录 | **DeepSeek 磁盘前缀缓存（KV Cache）** 极低单价（切忌频繁改系统前缀） | **Orchestrator 双模协同**（Neon 规划 + Helium/Hydrogen 执行）+ `/compact` + `/btw` |
| **原生多 Agent 形态** | `spawn_agent` 沙箱继承子代理 | **Meta-Orchestration**（可在同一会话调度 Codex/Claude Code） | `Orchestrator` / `Subagents` / `run_workflow` / `/swarm` / `/teamwork` / 内置 `/browser` |
| **最擅长的主力定位** | 严谨工程重构、企业治理（`requirements.toml`）、稳健命令行批处理 | 极致性价比长上下文探索、高度自定义 UI/插件、多厂商异构混编 | 全链路一站式开发（规划→写码→浏览器/Hooks 机械验收→Swarm 并行） |

### 推荐实战组合策略（发散建议：不把鸡蛋放在一个篮子）
- **单人日常最高效组合**：用 **Antigravity (`Orchestrator`)** 或 **Codex (`--profile dev`)** 做主力编码，用 **`~/.agents/AGENTS.md` HardLink + 仓库根 `AGENTS.md` + `.agents/skills/`** 实现**一份宪法三端共享**；
- **关键改动跨模型盲审组合**：用 A 模型/CLI 完成核心战斗系统或 Web 鉴权改造后，切到 B 模型/CLI（或用 **DSH Meta-Orchestration**）以只读模式跑一次 [独立 Verifier 审查](./Common/04_Frontier_Frameworks/assets/anti_laziness_prompt_kit.md#三独立-verifier防自证清白审查提示词模板)，利用异构模型互补盲区消灭隐蔽 Bug。

---

## 三、新上手任意 AI CLI 的“首日 15 分钟安全落地 Checklist”（跳过安装）

每当你启用一个全新 LLM/CLI 时，按这 5 步走完再开始写正式业务代码，能规避 90% 的前期踩坑：

- [ ] **第 1 步（第 0–3 分钟）验证沙箱与安全基线**：拒绝裸奔全放行，设为 `workspace-write` / `auto` / `proceed-in-sandbox`；配置 L0 只读白名单与 L3 凭据/强删黑名单；跑一次验证（如 `codex doctor` 或测试读取 `~/.ssh` 是否被拒）。
- [ ] **第 2 步（第 3–6 分钟）挂载单源全局宪法**：把 [GLOBAL_AGENTS.template.md](./Common/03_Universal_Constitution_Spec/templates/GLOBAL_AGENTS.template.md) 放进 `~/.agents/AGENTS.md`，用 [Windows HardLink 脚本](./Common/03_Universal_Constitution_Spec/cross_cli_constitution_guide.md#3-windows-powershell-一键建立全局宪法单源同步) 一键同步至各 CLI 全局目录。
- [ ] **第 3 步（第 6–10 分钟）为当前项目建立瘦身宪法与门禁**：复制 [Unity 模板](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/templates/AGENTS.unity.snippet.md) 或 [Web 模板](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/templates/AGENTS.web.snippet.md) 生成 `<repo>/AGENTS.md`（严控 ≤ 8 KB），放入对应 PowerShell 预检脚本（`unity_precheck.ps1` / `web_gate_check.ps1`），并明确排除 `Library/`/`node_modules/`。
- [ ] **第 4 步（第 10–13 分钟）克制挂载 1–2 个高 ROI MCP**：全局只挂 `Context7`，项目内按需挂 `Unity-MCP` 或 `Playwright/Chrome DevTools`；确认本地 `rg`/`fd` 可用。
- [ ] **第 5 步（第 13–15 分钟）跑一次低风险演练校验**：用 [6 要素任务单](./Common/04_Frontier_Frameworks/assets/anti_laziness_prompt_kit.md) 派一个极小的单测/文档任务，验证三件事：① 宪法是否加载生效、② 是否按 `rg` 切片读文件没乱盲读、③ 结束后是否真实跑了校验脚本并贴出退出码。

---

## 四、八大高频“瞎用”反模式红黑榜（自查防踩坑）

| 序号 | 典型瞎用反模式 | 真实恶果 | 正确替代方案（直达链接） |
| :--- | :--- | :--- | :--- |
| **1** | 把 4 万字项目文档和所有代码规范全塞进 `AGENTS.md` | 撞上 Antigravity 24 KB / Codex 32 KiB 硬截断，底部红线被静默砍掉，且每轮白烧巨量 Token | 根宪法 ≤ 8 KB，长文档与 P2 SOP 下沉到 `.agents/skills/*/references/`（[详解](./Common/03_Universal_Constitution_Spec/cross_cli_constitution_guide.md)） |
| **2** | 嫌弹窗烦直接宿主机开 `Turbo` / `danger-full-access + never` | 遭遇网页/Issue 提示词注入或误删 `.meta`/代码，瞬间失窃凭据或毁掉未提交工作 | OS 沙箱 + 分层 `Auto`/白黑名单 + `PreToolUse` 动态守卫（[详解](./Common/01_Security_Philosophy/security_authorization_model.md)） |
| **3** | 全局一口气挂 15 个 MCP Server | 工具 Schema 吃掉上万常驻 Token，模型选工具准确率直线下跌 | 全局 ≤ 2 个，项目专用 MCP 用项目配置/Plugin 隔离（[详解](./Common/05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md)） |
| **4** | 不看窗口占用，一个长会话连续做 5 个不相关功能 | 触发 Context Rot，后期疯狂幻觉、遗忘开头红线，每轮输入费滚雪球 | 里程碑立刻 `/compact`，跨需求开新会话，重型搜索派只读子代理（[详解](./Common/04_Frontier_Frameworks/e3_token_saving_rules.md)） |
| **5** | 策划一句大白话丢给 AI 直接写复杂游戏系统/全栈需求 | AI 讨好型脑补数值公式和权限逻辑，写完后返工量超过重写 | 先过 Spec-First 模板 + `/grill-me` 锁清边界与 Non-Goals 再写码（[Unity 策划](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/planning_design_rules.md) / [Web 产品](./Common/02_Role_Rules_P0_P1_P2/Web_FullStack/planning_design_rules.md)） |
| **6** | 听信 AI 一句“逻辑已仔细检查，测试应该都能通过” | 隐藏编译错、偷懒 `TODO`、甚至被 AI 悄悄删了断言或加了 `@ts-ignore` | 强制机械验收脚本 + Stop Hook + 独立只读 Verifier 审 Diff（[详解](./Common/04_Frontier_Frameworks/e2_precision_anti_laziness_qa.md)） |
| **7** | Unity 项目没排除 `Library/` 且允许 AI 直接文本改 `.unity`/`.prefab`/`.meta` | 搜索扫爆 Token，错改 GUID 或字段名无 `[FormerlySerializedAs]` 导致场景引用雪崩 | 写死禁扫目录 + `unity_precheck.ps1` + `pretool_guard.ps1` 拦截（[详解](./Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/engineering_dev_rules.md)） |
| **8** | 两个写代码子 Agent 在同一工作树并发修改代码 | 文件相互覆盖、构建状态撕裂、合并冲突爆炸 | 并发写手必须独占文件所有权 + `git worktree` / `share` 工作区隔离（[详解](./Common/04_Frontier_Frameworks/e4_multi_agent_orchestration.md)） |

---

## 五、持续演进

AI 模型与 CLI 生态每 4–8 周就会出现重要能力迭代（新模型档位、新沙箱/Hook 原语、新 MCP 协议标准）。为确保本手册不腐化过时，请定期按照 **[Next_Iteration_Plan.md（周期迭代与演进路线计划）](./Next_Iteration_Plan.md)** 执行轻量巡检与增量更新。
