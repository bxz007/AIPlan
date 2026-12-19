# Antigravity (`agy` / App) 基础重要设置与高频注意事项（建议 + 证据）

> 对应需求：`1.b.1`。以下所有键名、默认行为与版本门槛均经 Google Antigravity 官方实时文档（`antigravity.google/docs/cli/reference.md`、`cli/best-practices.md`、`models.md`、`sandbox.md`）逐条核验。

---

## 1. CLI 核心配置入口与强烈推荐开启的 6 个设置

Antigravity CLI 配置文件位于 **`~/.gemini/antigravity-cli/settings.json`**（在文件首行加上 `"$schema": "https://antigravity.google/schemas/v1/settings.json"` 可直接在 VS Code 等编辑器获得字段补全与校验）。

| 设置键名 | 推荐值 | 默认值 | 为什么强烈推荐（官方证据与收益） |
| :--- | :--- | :--- | :--- |
| **`agentMode`** | `"auto"`（个人账号且本机支持沙箱） | `"auto"`（v1.5.7+ 可用时）或 `""` | 自动开启终端沙箱；自动评估沙箱外命令，安全可逆动作免打断、高危不可逆动作继续询问（最均衡的体验） |
| **`enableTerminalSandbox`** | `true` | `false` | 即使切回非 `auto` 模式（如 `default`/`plan`）也保持 OS 级终端沙箱开启 |
| **`toolPermission`** | `"proceed-in-sandbox"` | `"request-review"` | 在非 `auto` 模式下，沙箱内命令免确认，跨出沙箱才询问，极大缓解审批疲劳 |
| **`usageIndicators`** | `["context", "quota", "reset"]` | `[]` | 在输入框底部实时显示上下文占用百分比（如 `ctx 42%`，对齐自动压缩阈值）与配额余量，**让你精准掌握何时该 `/compact`** |
| **`notifications`** | `true` | `false` | 长任务需要审批或执行完毕时触发桌面通知/响铃，再也不必死盯终端 |
| **`artifactReviewPolicy`** | `"asks-for-review"` | `"asks-for-review"` | 确保 `/plan` 生成实施计划后暂停等你审阅再动手改代码，防方向跑偏 |

---

## 2. 模型与思考档位选型策略（省配额、提质量核心）

根据官方 `models.md`（均支持最高 512K 上下文）：

| 模型 / 模式 | 定位与特点 | 思考档位 | 推荐适用场景 |
| :--- | :--- | :--- | :--- |
| **`Orchestrator`**（**强烈推荐日常默认**） | 单回合内双模协同：Planner（如 Gemini Neon / Carbon）负责只读探索、规划与复审，Executor（如 Gemini Helium / Hydrogen）负责搜改测；**若验证连续失败 2 次自动把控制权交回 Planner 修复方案** | 在 `/model` 中分别调 Planner 与 Executor 档位（注意独立 `/effort` 不适用于 Orchestrator） | 80% 的日常 Unity/Web 特性开发、Bug 修复、多文件重构——**拿顶级规划质量，花更少 Token 与等待时间** |
| **`Gemini Neon`** | 旗舰推理模型（付费 Pro/Ultra/Enterprise 可用） | `low` / `medium`(默认) / `high` / `xhigh`(UI 显示 `Extra`) | 架构从零设计、疑难并发竞态、复杂渲染/状态同步排查、深度代码安全审计 |
| **`Gemini Carbon`** | 前沿推理模型（付费 Pro/Ultra/Enterprise 可用） | `low` / `medium` / `high` | 复杂工程任务与 Enterprise 版 Orchestrator 默认 Planner |
| **`Gemini Helium`** | 高速高效执行模型（全套餐可用，Free/Plus/Trial 默认） | `low` / `medium` / `high`(默认) / `xhigh` | 高频日常编码、单测补齐、文档整理、并行子代理高速探索 |
| **`Gemini Hydrogen`** | 轻量快速模型（全套餐可用） | `low` / `medium` / `high` / `xhigh` | 样板脚手架、简单脚本生成、Orchestrator 默认 Executor |

> **CLI 临时切模型神技**：不想改全局默认模型、只想单条高难指令用顶配？直接输入 `/model <model> <你的提示词>`，只对该条生效不改变默认选择！

---

## 3. 极大提升效率的 10 个内置斜杠命令与快捷键

| 命令 / 快捷键 | 核心作用 | 实战时机 |
| :--- | :--- | :--- |
| **`Shift + Tab`** | 循环切换模式：`default` → `accept-edits` → `auto` → `plan` | 开始复杂任务前秒切 `plan`，确认方案后切回 `auto` |
| **`/plan`** / **`/grill-me`** | 先调研规划出可审阅计划 / 逐题拷问澄清设计决策 | 策划写完 Spec 或启动跨模块开发前必用，防幻觉返工 |
| **`/compact [next-step]`** | 将前文探索总结为紧凑检查点释放上下文 | 当底部 `ctx` 超过 50% 或刚结束大型调研/修 Bug 时立刻执行 |
| **`/rewind`**（`/undo`） | 将会话与状态回退到早先稳定节点 | 发现 AI 改偏引入连环报错时立刻止损回退 |
| **`/fork`**（`/branch`） | 从当前稳定基线分叉出平行实验会话 | 想尝试激进重构或不确定方案时先分叉试水，失败直接 `/resume` 切回主线 |
| **`/btw <问题>`** | **后台旁路提问，完全不打断也不污染主会话上下文！** | 主 Agent 正在写码时顺手问一句语法或查一个概念 |
| **`/learn`** | 把刚刚纠正过 AI 的教训自动提炼成可审阅的持久 Rule/Skill 提案 | AI 每次踩项目坑后立刻跑一次，持续进化你的项目宪法 |
| **`/context`** / **`/usage`** | 可视化当前上下文各部分占比 / 查配额消耗 | 排查是谁把上下文吃爆了（常能揪出膨胀的 MCP Schema 或巨型规则） |
| **`Esc`**（单按 / 连按两次） | 单按立刻打断跑偏的搜索或生成；空输入框连按两次进回放/回退 | 看到 AI 开始盲读大文件或方向错误时第一时间刹车 |
| **`agy -p "..." --output-format json`** | 无头脚本模式（支持 `--json-schema` 强制结构化输出） | 嵌入 Windows PowerShell 自动化脚本或本地 Git Hook |

---

## 4. 新手最易踩的 4 个高频注意事项（附官方证据）

1. **Windows 终端沙箱的系统门槛（`sandbox.md`）**：
   - Windows 原生终端沙箱运行在 AppContainer 进程安全环境中，**需要 Windows 11 24H2 及 2026 年 8 月后系统更新**；若本机不满足，v1.4.4+ 会静默使 `enableTerminalSandbox` 无效、`proceed-in-sandbox` 退化为 `request-review` 且隐藏 `auto` 模式。
2. **个人 BYOK（自带 Gemini API Key）的 3 个硬限制（`models.md`）**：
   - 仅限桌面 **Antigravity App (`v2.38.0+`) 个人账号**（CLI 用 `modelProvider: "gemini"` + `GEMINI_API_KEY`）；
   - 开启后**不会自动回退到你的 Antigravity 套餐配额**（API Key 限流或欠费直接报错），且本地会话将无法使用 Claude 等第三方合作模型，切换回套餐必须删除 Key 并**重启 App**。
3. **不要盲目相信 `/codesearch`**：旧资料里提到的 `/codesearch`、`/cs`、`/search` 在新版 `agy` CLI 中已被移除（`cli/reference.md`），定位文件请直接用 `@` 自动补全或在指令中引导调用精确检索工具。
4. **善用 `@` 精准指路与 `Ctrl+V` 贴图排错（`cli/best-practices.md`）**：输入 `@` 直接选中目标文件/目录省去 AI 猜路径；排查 Unity UI 错位或 Web 样式 Bug 时直接截图 `Ctrl+V` 粘贴进输入框，比写 200 字描述精准得多。

---

## 5. 官方证据来源

- Antigravity CLI Reference (`settings.json` 全量键名与斜杠命令)：[https://antigravity.google/docs/cli/reference](https://antigravity.google/docs/cli/reference)
- Antigravity CLI Best Practices：[https://antigravity.google/docs/cli/best-practices](https://antigravity.google/docs/cli/best-practices)
- Antigravity Models & Orchestrator：[https://antigravity.google/docs/models](https://antigravity.google/docs/models)
- Antigravity Terminal Sandbox：[https://antigravity.google/docs/sandbox](https://antigravity.google/docs/sandbox)

---

下一章：[Antigravity 安全授权与 Windows 规则避坑](./../02_Security_and_Approval/security_and_approval.md) | 返回：[Antigravity 专题首页](../README.md)
