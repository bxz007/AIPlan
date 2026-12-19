# Common：跨模型与跨 CLI 通用工程规范体系

> **设计原则**：凡是与具体 LLM 厂商或特定 CLI 语法无关的**底层安全心智、角色宪法规则、跨端规则复用架构、前沿工程框架及通用工具链**，全部沉淀在本目录。各具体工具目录（[Codex_GPT](../Codex_GPT/README.md)、[DeepSeek_Harness](../DeepSeek_Harness/README.md)、[Antigravity_Gemini](../Antigravity_Gemini/README.md)）只写其原生差异与配置映射，避免重复维护和口径漂移。
>
> **范围说明**：本手册体系跳过环境搭建与 CLI 安装步骤，假定你已完成工具安装并准备进入生产级规范使用。

---

## 目录导航

| 模块目录 | 对应需求项 | 核心解决的问题 | 推荐入口 |
| :--- | :--- | :--- | :--- |
| **01_Security_Philosophy** | `1.b.2` 通用安全心智 | 如何在“防误删/防注入/防泄密”与“拒绝高频弹窗打断”之间找到可量化的均衡点 | [安全授权四级心智模型](./01_Security_Philosophy/security_authorization_model.md) / [权限矩阵模板](./01_Security_Philosophy/permission_matrix_template.md) |
| **02_Role_Rules_P0_P1_P2** | `1.b.4` 三角色深度规则 | 策划设计、程序开发、品质验收三大角色在 AI 协作中的 P0 宪法 / P1 常规 / P2 建议规则，按 **纯 Unity 游戏开发（重点）** 与 **Web 全栈** 独立成册 | [三角色规则总览](./02_Role_Rules_P0_P1_P2/README.md) / [Unity 重点手册](./02_Role_Rules_P0_P1_P2/Unity_GameDev/README.md) / [Web 全栈手册](./02_Role_Rules_P0_P1_P2/Web_FullStack/README.md) |
| **03_Universal_Constitution_Spec** | `1.b.3` 跨端宪法复用 | 如何用 `AGENTS.md` + `.agents/skills/` 构建“一份宪法、三端复用”体系，避免规则膨胀与截断 | [跨 CLI 宪法架构指南](./03_Universal_Constitution_Spec/cross_cli_constitution_guide.md) / [模板目录](./03_Universal_Constitution_Spec/templates/PROJECT_AGENTS.template.md) |
| **04_Frontier_Frameworks** | `1.e.1 ~ 1.e.4` 前沿框架 | 2026 主流 Context/Harness Engineering 实践：防幻觉、精准提示与防偷懒验收闭环、省 Token 检索纪律、多 Agent 协作架构与原方案出处 | [前沿框架总览](./04_Frontier_Frameworks/README.md) |
| **05_Shared_MCP_and_Tools** | `1.c` 通用生态推荐 | 跨 Codex / DSH / Antigravity 均可复用的核心 MCP Server、高速本地检索工具（`rg`/`fd`/`ast-grep`）与 Unity/Web 专项工具 | [通用 MCP 与高效工具清单](./05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md) |

---

## 推荐阅读与落地顺序

1. **先立安全底线**：阅读 [安全授权四级心智模型](./01_Security_Philosophy/security_authorization_model.md)，明确 L0–L3 四类操作边界，再去配对应 CLI 的沙箱与白名单。
2. **再定角色红线**：按你的项目类型进入 [Unity 游戏开发规则](./02_Role_Rules_P0_P1_P2/Unity_GameDev/README.md) 或 [Web 全栈规则](./02_Role_Rules_P0_P1_P2/Web_FullStack/README.md)，提取 P0 宪法规则。
3. **建好单源宪法**：用 [跨 CLI 宪法架构指南](./03_Universal_Constitution_Spec/cross_cli_constitution_guide.md) 中的模板生成你的全局与项目 `AGENTS.md`。
4. **装上防错与省钱护栏**：从 [前沿框架与资产](./04_Frontier_Frameworks/README.md) 复制“省 Token 纪律”和“验收门禁脚本”进你的项目。
5. **精简挂载工具**：参考 [通用 MCP 与高效工具清单](./05_Shared_MCP_and_Tools/recommended_mcp_and_tools.md)，只启用当前项目真正高频需要的 2–4 个工具/MCP，严防工具 Schema 膨胀。

---

返回上级：[总纲手册 README](../README.md)
