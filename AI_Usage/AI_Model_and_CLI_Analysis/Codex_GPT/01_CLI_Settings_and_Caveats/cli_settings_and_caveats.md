# Codex CLI 基础重要设置与高频注意事项（建议 + 证据）

> 对应需求：`1.b.1`。以下内容基于 OpenAI Codex 官方文档（`developers.openai.com/codex`）及 `openai/codex` 仓库配置体系核验整理。

---

## 1. 先搞懂 7 层配置优先级，告别“改了不生效”

Codex 的设置由 `config.toml` 逐键合并（后层覆盖前层），**新手最常困惑“为什么项目里改了 `.codex/config.toml` 没反应”**，根源就在优先级与项目信任机制：

| 优先级（低 → 高） | 层级 | 典型路径（Windows / 通用） | 关键说明与注意事项 |
| :--- | :--- | :--- | :--- |
| 1 | Built-in Defaults | 内置默认 | 开箱兜底值 |
| 2 | System | `%ProgramData%\OpenAI\Codex\config.toml`（Win）<br>`/etc/codex/config.toml`（Unix） | 机器级默认 |
| 3 | Managed Config | 企业 MDM 下发 | 企业管理层 |
| 4 | **User（个人全局）** | **`~/.codex/config.toml`** | **个人主力配置文件**（默认模型、安全基线、常用 MCP） |
| 5 | **Profile（场景档位）** | `--profile <name>` 或 `[profiles.<name>]` | 推荐定义 `dev` / `review` / `ci` 等不同强度档位一键切换 |
| 6 | **Project（项目级）** | **`<repo>/.codex/config.toml`** | **关键坑点：仅当该项目在用户配置中被标记为 Trusted 时才会加载！** 防止拉下陌生开源仓库即被恶意配置劫持 |
| 7 | Session CLI Flags | `-c key=val`, `-m`, `-a`, `-s` | 单次会话临时覆写，优先级最高 |

> **企业硬顶棚提示（官方证据：`openai/codex/docs/config.md`）**：管理层若部署了 **`requirements.toml`**（如 `allow_managed_hooks_only = true`），它构成**不可被用户 `config.toml` 弱化的硬安全上限**；在 `config.toml` 中写 `allow_managed_hooks_only` 不会生效，必须在 `requirements.toml` 中设置。

---

## 2. 上手必须优先关注的核心设置与建议

| 设置项 / 能力 | 推荐策略 | 踩坑证据与实用理由 |
| :--- | :--- | :--- |
| **模型与 `reasoning_effort` 分档** | 日常编码设 `medium`（速度与深度均衡）；架构设计/疑难调试/安全审查切 `high` 或 `xhigh`；轻量检索/批量改名切轻量模型或 `low` | 高推理档位思考 Token 消耗高、响应慢；通过 `config.toml` 定义多个 `[profiles.*]`（如 `--profile deep` 与 `--profile fast`）比每次手工改配置更稳 |
| **开机/改配后先跑体检 `codex doctor --summary`** | 每次升级或调整沙箱/MCP 后必跑一次 | 官方内置诊断工具，一次性核验认证状态、`config.toml` 语法、MCP 连接健康与本机 OS 沙箱前提条件（如 Windows 沙箱 / WSL2 `bubblewrap`） |
| **ChatGPT 订阅 vs API Key 账单区分** | 日常交互优先 `Sign in with ChatGPT`（用 Plus/Pro/Business 订阅配额）；仅在 CI/脚本批处理或特定网关需求下配 API Key | 证据：`openai/codex/README.md` 明确建议优先使用 ChatGPT 计划登录以获得可预测配额；API Key 按量计费若遇循环报错极易烧爆预算 |
| **非交互模式与脚本集成** | 自动化审查、批量生成提交说明、CI 门禁使用 `codex exec`（搭配只读或受限 Profile） | 避免在脚本中打开交互式 TUI 卡死管道；可搭配结构化输出约束确保下游脚本可靠解析 |
| **会中权限与上下文动态查看** | 善用 `/permissions` 核查当前生效沙箱与审批模式；长任务切换里程碑时主动压缩或开新会话 | 避免误以为自己仍在只读模式却意外允许了写入，或拖着巨型脏上下文触发 Context Rot |

---

## 3. Windows 用户的 3 个专项避坑点

1. **明确原生 Windows 沙箱 vs WSL2 边界**：
   - 若你在做 **Web 全栈**（Node/Python/Docker 为主），在 **WSL2** 内运行 Codex 可直接享受成熟轻量的 Linux `bubblewrap` + `seccomp` 隔离且命令规则与 POSIX 生态 100% 匹配；
   - 若你在做 **纯 Unity 游戏开发**（Unity Editor 与工程位于 Windows 原生 NTFS 分区），必须在 **Windows 原生环境**运行 Codex 并确认原生 Windows 沙箱处于激活状态（切忌把 Unity 大工程放进跨 WSL `/mnt/e/` 挂载盘，IO 极慢且文件权限易错乱）。
2. **项目 `.codex/config.toml` 不生效排查**：拉取团队仓库后，先检查 `~/.codex/config.toml` 中对应路径是否已加入 `[projects."E:\\..."] trust_level = "trusted"`，未信任仓库会被 Codex 自动忽略项目级配置与 Hooks。
3. **PowerShell 命令兼容性**：在全局 `~/.codex/AGENTS.md` 中声明“Windows 下优先 PowerShell 5.1+ 语法，禁用 `&&` 与 POSIX 独占参数”，防止 Codex 惯性输出 `head -n` / `rm -rf` 导致连续报错空转。

---

## 4. 证据与官方参考来源

- OpenAI Codex GitHub 仓库与官方文档入口：[https://github.com/openai/codex](https://github.com/openai/codex)
- OpenAI Codex Configuration Basic / Advanced / Reference：[https://developers.openai.com/codex/config-basic](https://developers.openai.com/codex/config-basic) / [https://developers.openai.com/codex/config-reference](https://developers.openai.com/codex/config-reference)
- OpenAI Codex `docs/config.md`（关于 `requirements.toml` 与 Lifecycle Hooks 边界）：[https://github.com/openai/codex/blob/main/docs/config.md](https://github.com/openai/codex/blob/main/docs/config.md)

---

下一章：[Codex 安全授权与低打扰均衡配置](./../02_Security_and_Approval/security_and_approval.md) | 返回：[Codex 专题首页](../README.md)
