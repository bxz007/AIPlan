# Antigravity 推荐工具、插件、内置 Skills 与协作生态

> 对应需求：`1.c`（Gemini - Antigravity 专属生态）。跨 CLI 通用 MCP（`Context7`、Unity MCP、`Playwright`）与本地 CLI 检索工具请同步参考 [通用 MCP 与高效工具清单](../../Common/05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md)。

---

## 1. 最实用内置 Skills 与快捷工作流（开箱即用，别浪费！）

Antigravity 已预装一批极高价值的内置技能与斜杠命令，很多新手完全不知道而自己去瞎造轮子：

| 名称 / 触发方式 | 解决什么实战痛点 | 使用建议 |
| :--- | :--- | :--- |
| **`/migrate-agent-settings`**（内置 `migrate-agent-settings` Skill） | **一键把你现有的 Codex / Claude Code / Cursor / Gemini CLI 配置（MCP、Skills、Rules、Subagents）无损打包成一个 Antigravity Plugin** | 跨 CLI 玩家首日必跑，省去手工搬运配置 |
| **`/learn`** | 当你纠正 AI 的一次错误后，把经验结构化沉淀为可审阅的 Rule/Skill 提案 | 每次项目踩坑后跑一次，让项目宪法越用越聪明 |
| **`/plan` + `/grill-me`** | 需求复杂或存在设计分歧时，先逐题访谈定决策，再出带路径与验收策略的详细实施计划 | **Unity 复杂系统改造 / Web 核心表结构变更前强制启用** |
| **`/browser`**（内置 Browser Subagent） | 无需额外部署复杂脚本即可直接操作真实可视化浏览器做登录态调试、表单验证、UI 视觉检查 | **Web 全栈开发验收神器**（配合 `execute_url(localhost:<port>)` 授权） |
| **`/agy-customizations`** | 让你直接让 AI 按最新官方 Schema 帮你创建或排错 `hooks.json`、`plugin.json`、`skills.json` | 写复杂 Hook JSON 时先调它核对严格 camelCase 契约，避免 fail-open 静默失效 |
| **`run-workflow`（Python 动态编排）** | 当任务可扇出为几十个独立文件/模块审查或分段流水线时，用 Python 脚本编排 `parallel` / `pipeline` / `phase` 调度多代理 | 比口头催单 Agent 批量处理稳得多且结构化聚合 |
| **`/swarm` & `/teamwork`** | 命名多工人并行协作 + 共享消息板 + `share`/`branch` 独立工作区隔离 + 独立 Verifier | 大型跨模块开发（如同时推 Web 前后端+测试，或 Unity 多子系统并行） |
| **`/goal` & `/boost` & `/schedule`** | `/goal` 适合长程无人值守直至目标验证达成；`/boost` 触发多视角深度推理；`/schedule` 设置定时/周期巡检任务 | 例如可用 `/schedule` 定期提醒巡检 AI 手册更新！ |

---

## 2. 官方 Marketplace 高 ROI 插件精选（按需安装，切忌全装）

通过 `/plugin` 打开 Plugins Manager 按需启用（关闭未用插件不会加载其 MCP 和规则，零上下文开销）：

| 插件名称 | Catalog ID | 适用场景 | 推荐理由 |
| :--- | :--- | :--- | :--- |
| **Context7** | `antigravity-plugins-partners/plugin/context7` | **Unity & Web 必装** | 一键获得实时精准版本官方文档查询，大幅压低 API 幻觉 |
| **Chrome DevTools** | `antigravity-plugins-official/plugin/chrome-devtools-plugin` | **Web 全栈强推** | 深度浏览器自动化、Console/Network/性能剖析与调试 |
| **Supabase / Vercel / Cloudflare** | `antigravity-plugins-partners/plugin/supabase` 等 | Web 全栈（对应技术栈时） | 仅在项目确实使用对应云/数据库时按项目启用 |
| **Figma** | `antigravity-plugins-partners/plugin/figma` | Web 前端还原设计稿 | 直接读取设计稿结构与组件映射，减少肉眼抄 CSS 偏差 |
| **Notion / Linear** | `antigravity-plugins-partners/plugin/notion` / `linear` | 团队规格与任务追踪 | 直接读取团队最新 PRD/Issue，减少手工复制粘贴失真 |

---

## 3. Antigravity MCP 配置关键注意事项（含 Unity & Web 组合）

配置文件位置：**全局 `~/.gemini/config/mcp_config.json`** 或 **插件内 `plugins/<name>/mcp_config.json`**（CLI 支持 `agy mcp add / list / enable / disable` 管理）。

### 避坑要点（官方 `agy-customizations/docs/mcp_servers.md` 证据）
1. **不支持旧版 HTTP+SSE 传输（2024-11-05 规范）**：远程 MCP 必须连接 **Streamable HTTP** 端点（通常以 `/mcp` 结尾而非 `/sse`）；如果某个第三方远程服务只提供旧版 SSE，需要通过本地 `stdio` 桥接工具（如 `mcp-remote`）转发。
2. **用 Plugin 隔离项目级 MCP**：全局 `mcp_config.json` 只放跨项目都需要的（如 `context7`）；Unity 专用 MCP（[CoplayDev/unity-mcp](https://github.com/CoplayDev/unity-mcp) 或 [IvanMurzak/Unity-MCP](https://github.com/IvanMurzak/Unity-MCP)）建议封装为一个项目内 `.agents/plugins/unity-dev-kit/` 插件（打包 `mcp_config.json` + `rules/AGENTS.md` + `hooks.json` + `skills/`），**只在打开 Unity 仓库时自动挂载，打开 Web 项目时完全零加载、零 Token 开销！**

### 行业最优组合速查

| 行业 | 推荐启用组合 |
| :--- | :--- |
| **纯 Unity 游戏开发（重点）** | **Context7 插件** + 项目级 Plugin（封装 **Unity MCP** + `unity_precheck.ps1` Hook + `AGENTS.unity` 规则）+ 本地 `rg`/`fd`/`ast-grep` |
| **Web 全栈开发** | **Context7 插件** + 内置 **`/browser`**（或 **Chrome DevTools 插件**）+ 项目级 `web_gate_check.ps1` Stop Hook + 本地只读 DB MCP（按需） |

---

返回：[Antigravity 专题首页](../README.md) | 查看可直接套用模板：[settings.json.example](../templates/settings.json.example) | [hooks.json.example](../templates/hooks.json.example)
