# DeepSeek Harness (`dsh`) 基础重要设置与高频注意事项（建议 + 证据）

> 对应需求：`1.b.1`。以下内容基于 `deepseek-ai/deepseek-harness` 开源架构与 DeepSeek 官方 API 缓存文档核验整理。
> **版本演进提示**：`dsh` 处于高速开源演进期，具体内置插件包名或配置键升级时，建议结合仓库最新 `README.md` 与内置 Profile 核对。

---

## 1. 理解 Cordis 分层配置：千万别直接乱改源码里的 `cordis.yml`

新手上手 `dsh` 最常见的错误，是直接去修改默认基础配置文件，导致一升级全覆盖或启动报错。

| 配置文件 | 角色定位 | 正确使用姿势 |
| :--- | :--- | :--- |
| **`cordis.yml`**（内置基础配置 / Profile 根） | 声明式定义核心插件依赖树（Cordis 根据依赖关系并发加载并自动解析服务，而非严格依赖书写顺序） | **视为只读基座**，了解当前挂载了哪些官方 `@deepseek-ai/dsh-*` 插件 |
| **`$DSH_HOME/cordis.patch.yml`**（个人覆盖层） | 在不改基础文件的前提下，用补丁（overlay / `- insert:` 等）增删插件、改写权限预设与自定义端点 | **个人定制唯一推荐入口**！升级 `dsh` 核心时你的个人设置完好无损 |
| **多界面入口** | 支持本地 **Web UI**（如 `npx @deepseek-ai/dsh web`）、**TUI 终端**、桌面布局及无头模式 | 复杂多会话、插件可视化管理优先用 Web UI；纯编码/脚本化流水线用 TUI/无头模式 |

---

## 2. 上手必须优先掌握的 5 大关键注意事项（建议 + 证据）

### 注意事项 1：保护 DeepSeek 的“上下文前缀缓存（Context / KV Cache）”红利
- **证据**：DeepSeek 官方 [Context Caching on Disk](https://api-docs.deepseek.com/guides/kv_cache) 机制会自动对重复的 Prompt 前缀做磁盘级缓存，缓存命中时输入费用断崖式下降且首字延迟大幅降低。
- **容易踩爆的坑**：
  - 在长会话中途频繁动态增删插件/MCP 工具、或在系统指令头部插入实时变动的时间戳/随机变量，会**直接击穿整条 Prefix Cache**，让每轮重新全价计费！
- **实操建议**：
  - 保持会话期间的常驻 `AGENTS.md` 与已启用插件列表稳定不变；
  - 将变化频繁的当前任务描述与报错日志放在用户消息末尾；
  - 善用 `dsh-skill` 渐进加载，不要把动态内容拼进系统头部。

### 注意事项 2：区分“标准推理模型”与“深度思考模型”及兼容端点
- **优势**：`dsh` 不仅原生适配 DeepSeek 高性价比主力模型（如 DeepSeek-V4 / 思考变体），还支持自定义 OpenAI 兼容与 Anthropic 格式端点（可接自建网关或本地模型）。
- **避坑**：
  - 复杂架构评审、跨模块 Bug 定位切深度思考档位；常规文件检索、批量样板代码与文档整理用标准快速档位，避免所有简单操作都在空耗长思维链；
  - 若使用第三方中转网关，务必核实其是否完整透传流式 Tool Calls 与缓存统计，劣质中转常导致工具调用 JSON 截断死循环。

### 注意事项 3：审慎对待 “Creator Mode（对话式动态造插件）”
- **能力亮点**：`dsh` 允许你在对话中直接生成并热加载新 Cordis 插件（导出 `apply(ctx)` 的 TypeScript 模块）来扩展界面、工具或自动化 Hook。
- **核心风险与建议**：动态生成的插件直接运行在你的本机 Node/TS 进程内，拥有完整宿主机权限！**铁律：Creator Mode 生成的任何插件，必须在沙箱/审阅代码后才启用，严禁让其自动接入外网凭据或绕过审批层**。

### 注意事项 4：按需裁剪插件树，拒绝“全家桶膨胀”
- 由于万物皆插件，挂载过多暴露工具的插件会向模型注入大量 Tool Schema，带来与 MCP 过载相同的**上下文浪费 + 选工具准确率下降**问题。
- **建议**：维护两套轻量 Profile —— `coding`（只含指令、Skill、权限预设、代码搜索与核心测试工具）与 `orchestrator`（额外加载跨 CLI 子代理编排插件）。

### 注意事项 5：Windows 原生路径与环境变量注意
- 在 Windows PowerShell 下确认 `$env:DSH_HOME` 指向明确目录（默认通常在用户主目录 `.dsh`），避免在多终端间路径不一致导致 `cordis.patch.yml` 未生效；
- 在 `cordis.patch.yml` 注册本地开发插件路径时，尽量统一使用正斜杠 `/`（如 `E:/AIProject/plugins/my-plugin.ts`）规避 YAML 反斜杠转义报错。

---

## 3. 证据与官方参考来源

- DeepSeek Harness 官方 GitHub 仓库（Cordis 插件架构、Profiles 与 `cordis.yml` / `cordis.patch.yml`）：[https://github.com/deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)
- DeepSeek 官方文档 — *Context Caching on Disk*：[https://api-docs.deepseek.com/guides/kv_cache](https://api-docs.deepseek.com/guides/kv_cache)

---

下一章：[DSH 安全授权与插件权限治理](./../02_Security_and_Approval/security_and_approval.md) | 返回：[DSH 专题首页](../README.md)
