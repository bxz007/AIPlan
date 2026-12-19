# Codex CLI 安全授权与低打扰均衡配置

> 对应需求：`1.b.2`（GPT - Codex CLI 专属落地）。通用四级安全心智（L0–L3）请先阅读 [Common 安全授权心智模型](../../Common/01_Security_Philosophy/security_authorization_model.md)。

---

## 1. Codex 的三层安全协同机制

Codex 把安全拆解为三个正交维度，**均衡体验的关键是让“OS 沙箱兜底 + 精细规则放行只读/测试 + 高危动作拦截”三者配合**：

| 安全层 | 职责 | 关键配置方式 |
| :--- | :--- | :--- |
| **第 1 层：OS 级沙箱 / Permission Profiles** | **物理划定磁盘与网络边界**（即使模型被提示词注入，也触碰不到未授权目录与外网） | 现代 Codex 推荐可继承的 **Permission Profiles**（内置 `:read-only`、`:workspace`、`:danger-full-access`，支持自定义细粒度目录拒读如 `**/*.env` 与域名白名单），逐步取代旧版粗粒度 `sandbox_mode`（`read-only` / `workspace-write` / `danger-full-access`） |
| **第 2 层：Approval Policy（审批策略）** | **决定何时暂停向人弹窗确认** | `on-request`（越出沙箱或高影响动作时询问）、`never`（仅限强沙箱/CI 隔离容器内使用）、`granular` / Auto-review（按细则或审阅模式自动放行低风险请求） |
| **第 3 层：ExecPolicy `.rules` + Lifecycle Hooks** | **命令级白名单/确认/禁令**，解决高频无害命令反复弹窗及危险参数拦截 | 在 `~/.codex/rules/` 或 `<repo>/.codex/rules/` 编写 `.rules` 文件（`prefix_rule` 支持 `allow` / `prompt` / `forbidden`），并用 `codex execpolicy check` 离线测试规则命中情况 |

---

## 2. 推荐的“安全 × 低打扰”三档场景配置

| 使用场景 | 沙箱 / Profile 策略 | Approval Policy | ExecPolicy `.rules` 策略 | 适用时机 |
| :--- | :--- | :--- | :--- | :--- |
| **日常主力研发（强烈推荐默认）** | **Workspace 写沙箱**（工作区内可写、`.git/` 与 `.codex/` 及 `.env` 保护、默认断网） | **`on-request`**（或开启低风险 Auto-review） | L0 只读与单测 `allow`；装包/`git push` 设为 `prompt`；破坏性命令设为 `forbidden` | 90% 的 Unity / Web 日常编码任务 |
| **代码审阅 / 陌生开源仓库调研** | **只读模式（`:read-only`）** | `on-request` | 仅放行 `rg`/`fd`/`git status`/`git diff`/`git log` | 接手陌生仓库、独立 Verifier 审查、防恶意仓投毒 |
| **无人值守 CI / 一次性容器批处理** | **受限 Workspace + 容器外层隔离** | `never`（严禁在宿主机配 `danger-full-access` + `never`！） | 严格锁死仅允许构建与测试命令 | GitHub Actions / Docker 沙箱自动化任务 |

> **绝对红线警告**：**永远不要在个人宿主机上同时开启 `:danger-full-access` 与 `approval_policy = "never"`**。一旦读取了带有间接提示词注入的网页、Issue 或第三方依赖说明，Agent 拥有与你本人等同的全部本地读写和联网权限。

---

## 3. 用 ExecPolicy `.rules` 精准消灭 80% 烦人弹窗

当你开启沙箱 + `on-request` 时，高频命令（如查看 Git 状态、查询 PR、跑只读检索、跑特定单测）若偶尔需要跨沙箱边界，可以用 `.rules` 精准设定策略，并先通过 CLI 做离线验证（绝不盲配）：

### 规则编写要点（完整模板见 [default.rules.example](../templates/default.rules.example)）
- **`decision = "allow"`**：仅给**绝对只读、无副作用**或明确可控的本地测试命令（如 `git status`、`git diff`、`git log`、`rg`、`gh pr view`）。
- **`decision = "prompt"`**：给有外部副作用或网络写操作的命令（如 `git push`、`npm install`、`pnpm add`、`gh pr create`）。
- **`decision = "forbidden"`**：给不可逆破坏与凭据风险命令（如 `git push --force`、`git reset --hard`、`rm -rf`）。

### 规则离线自检命令（强烈建议每次改完规则必跑）
```powershell
# 测试某条具体命令会触发 allow / prompt / forbidden 哪条规则
codex execpolicy check --pretty --rules "$HOME\.codex\rules\default.rules" -- git status
codex execpolicy check --pretty --rules "$HOME\.codex\rules\default.rules" -- git push --force origin main
```

---

## 4. 进阶防护：用 `PreToolUse` Hook 补齐参数级审查

静态 `prefix_rule` 适合按命令前缀快速拦截；如果团队需要针对 **Unity `.meta` 误删**、**Web 历史 DB Migration 误改**或 **特定文件敏感写入** 做精细内容级校验，可在 Codex 的 Lifecycle Hooks（`PreToolUse`）挂载轻量级 PowerShell/Python 审查脚本。企业环境还可通过 `requirements.toml` 设置 `allow_managed_hooks_only = true` 锁定只允许管理员认可的 Hook 生效。

---

## 5. 证据与参考来源

- OpenAI Codex Security, Sandboxing & Permission Profiles：[https://developers.openai.com/codex](https://developers.openai.com/codex)
- OpenAI Codex Config & Managed Requirements (`requirements.toml`)：[https://github.com/openai/codex/blob/main/docs/config.md](https://github.com/openai/codex/blob/main/docs/config.md)

---

配套模板：[config.toml.example](../templates/config.toml.example) | [default.rules.example](../templates/default.rules.example) | 下一章：[Codex 全局与项目宪法及 Skills 配置](../03_Constitution_and_Skills/global_and_project_rules.md)
