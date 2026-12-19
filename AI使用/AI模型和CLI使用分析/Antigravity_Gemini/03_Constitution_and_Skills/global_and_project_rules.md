# Antigravity 全局与项目宪法规则、Skills、Plugins 与 Hooks 配置指南

> 对应需求：`1.b.3`（Gemini - Antigravity 专属落地）。所有路径、优先级与字节/Token 上限均核验自本地权威技能文档 `agy-customizations` 与官方 `antigravity.google/docs/*`。

---

## 1. 五类定制原语一图选型（别把所有东西全塞进 Rules！）

| 定制类型 | 存放文件 / 目录 | 加载时机与作用域 | 最适合放什么 |
| :--- | :--- | :--- | :--- |
| **Rules（宪法规则）** | `GEMINI.md`、`AGENTS.md`、`.agents/rules/*.md` | 层级常驻（`always_on`）或按模型判断（`model_decision`） | **仅放 P0 红线、P1 高频规范、精确构建/测试命令与目录边界** |
| **Skills（渐进技能）** | `.agents/skills/<name>/SKILL.md` | **渐进式披露**：常驻仅注入 `name + description`，命中任务按需读全文 | **P2 建议规则**、多步 SOP（如 Unity 发版验收、DB 迁移评审）、带 `scripts/` 与 `references/` 的重型手册 |
| **Plugins（打包分发）** | `.agents/plugins/<name>/plugin.json` | 团队一键打包复用（启停状态记在用户 `config.json`，重装不丢） | 把一整套关联的 Rules + Skills + Hooks + MCP 封装成团队标准研发包 |
| **Hooks（生命周期钩子）** | `.agents/hooks.json` | 确定性代码在 6 大事件点同步拦截/注入 | **机械安全闸门（`PreToolUse`）与防偷懒验收门禁（`Stop`）** |
| **MCP Servers（外部工具）** | `~/.gemini/config/mcp_config.json` 或插件内 `mcp_config.json` | 随会话或插件激活 | 接入 `Context7`、Unity MCP、Playwright、内部只读数据库等外部系统 |

---

## 2. 发现路径与 5 级覆盖优先级

Antigravity 发现同名定制时，严格按以下优先级覆盖（**高覆盖低**），且按解析后真实文件路径**自动去重**（绝不重复注入两次）：

1. **Workspace Project（最高）**：从当前工作目录（CWD）向上逐级遍历到仓库根（`.git` 所在目录），加载沿途的 `GEMINI.md`、`AGENTS.md`、`.agents/`（同时兼容 `.agent/`、`_agents/`、`_agent/`）。
2. **Declared Configurations**：工作区 `.agents/skills.json` 或 `.agents/plugins.json` 中显式注册与 `inherits` 继承的路径（非常适合团队把共享技能放进仓库 `tools/agents/skills/` 后通过 `skills.json` 指向！）。
3. **Global Discovery（本机全局）**：**`~/.gemini/config/`**（对本机全部项目生效，存放全局宪法、`skills.json`、`mcp_config.json` 等）。
4. **Built-in Customizations**：应用内置挂载的官方技能（如 `agy-customizations`、`run-workflow` 等）。
5. **Global Declared Configurations（最低）**：全局 JSON 显式声明项。

> **跨 CLI 单源复用最佳实践**：
> - Antigravity **原生支持 `AGENTS.md` 与 `.agents/skills/`**！
> - 因此**项目根直接维护一份 `AGENTS.md`** 即可同时驱动 Codex、DeepSeek Harness 与 Antigravity；只有当你需要写 Antigravity 独有指令（如引用内置 `/browser`、`/swarm` 或专属插件）时，再额外放置一份极薄的 `GEMINI.md`。
> - 全局 Skills 只需在 `~/.gemini/config/skills.json` 写一条 `{"entries": [{"path": "~/.agents/skills"}]}`，无需拷贝文件即可直接复用统一全局技能库！

---

## 3. 致命隐藏坑：24 KB 单文件截断与 20,000 Token 规则总预算！

> **一手官方证据（`agy-customizations/docs/rules.md`）**：
> - **单文件硬上限 `24 KB`（`24,000` bytes）**：包含展开 `@[label](path)` 引用后计算；超过即**按行边界截断**！写满 30 KB 规范时，排在文件底部的测试验收规则会被直接砍掉！
> - **常驻规则总预算 `20,000` Tokens（`defaultRulesBudget`）**：全局与项目所有 `always_on` 规则共享该独立预算（与 Skills/MCP 预算分开）；**一旦超额，溢出规则会被降级为文件路径指针而不再内联全文**！

**规避铁律**：
- 全局 `~/.gemini/config/AGENTS.md` 控在 **3 KB** 内，项目根 `AGENTS.md` 控在 **8 KB** 内，子目录规则控在 **3 KB** 内；
- 凡超过 100 行的规范文档、接口表、检查清单全部做成 Skill，把详尽文档下沉到 `skills/<name>/references/`；
- 随时在 CLI 中输入 `/context` 检查 Rules 实际占用，确保零截断、零降级。

---

## 4. Lifecycle Hooks（`.agents/hooks.json`）6 大事件实战速查

| 事件名 | 触发时机 | 必须注意的官方细节（防死循环与性能陷阱） |
| :--- | :--- | :--- |
| **`SessionStart`** | 新会话开始时执行一次 | 适合注入轻量环境提示（如当前 Git 分支、Unity 版本提醒），不要跑耗时命令 |
| **`PreToolUse`** | 工具调用前（支持正则 `matcher`，如 `run_command\|write_file`） | 支持返回 `decision`（`allow`/`deny`/`ask`/`force_ask`）或 `overwrite` 浅层改写参数；注意用户级 Hook 报错会 **fail-open** |
| **`PostToolUse`** | 工具调用后（支持 `matcher`） | 适合自动格式化或用 `overwriteResult` 脱敏工具输出中的敏感片段 |
| **`PreInvocation`** | **每次调用模型前**（一回合跑 10 次工具就会触发 11 次！） | **关键防抖**：务必判断输入中的 `invocationNum == 0` 才注入每回合提醒，避免重复注入 10 遍烧爆 Token；输出必须严格匹配 `PreInvocationHookResult` 键名 |
| **`PostInvocation`** | 模型与工具步骤结束后 | 可返回 `"terminationBehavior": "force_continue"` 或 `"terminate"` |
| **`Stop`** | Agent 试图结束本回合时 | **防偷懒终极武器**：返回 `{"decision": "continue", "reason": "..."}` 强制打回修测试；**务必检查 `continuationActive` 或 `executionNum` 设上限（如 ≤ 2 次）防死循环** |

> **插件打包踩坑提醒（`agy-customizations/docs/plugins.md`）**：若你把定制打包为原生插件（`.agents/plugins/<name>/plugin.json`），`hooks.json` **必须直接放在插件根目录**（`<plugin_dir>/hooks.json`），不要套在 `hooks/` 子目录下，否则运行时不会加载！

---

配套模板：[GEMINI.example.md](../templates/GEMINI.example.md) | [hooks.json.example](../templates/hooks.json.example) | 下一章：[Antigravity 推荐插件、内置 Skills 与多 Agent 生态](../04_Tools_Plugins_Skills/recommended_ecosystem.md)
