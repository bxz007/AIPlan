# Antigravity 安全授权与低打扰均衡配置（含 Windows 关键避坑）

> 对应需求：`1.b.2`（Gemini - Antigravity 专属落地）。通用四级安全心智（L0–L3）见 [Common 安全授权心智模型](../../Common/01_Security_Philosophy/security_authorization_model.md)。所有规则语义均核验自官方 `permissions.md` 与 `sandbox.md`。

---

## 1. 核心裁决引擎：`Deny > Ask > Allow` 三表 + 7 类动作

Antigravity 将所有敏感动作统一抽象为 `action(target)`，冲突时严格遵循 **Deny > Ask > Allow**（例如同时在 Ask 写了 `command(*)` 又在 Allow 写了 `command(git)`，则 Ask 胜出依然会弹窗！）。

| 动作 (`action`) | 目标写法 | 默认回退行为 | 关键联动特性 |
| :--- | :--- | :--- | :--- |
| `read_file` | `read_file(/path)` 或 `*` | 工作区内允许，工作区外 **Ask** | 开启沙箱时自动注入沙箱**只读挂载白名单**；`deny read_file` **隐式同时拒绝 `write_file`** |
| `write_file` | `write_file(/path)` 或 `*` | 工作区内允许，工作区外 **Ask** | 开启沙箱时自动注入沙箱**读写挂载白名单**；`allow write_file` **隐式包含 `read_file`** |
| `command` | `command(prefix)` / `command(regex:...)` / `*` | 沙箱内允许（Request Review / Auto），沙箱外 **Ask** | 命中 Allow 则**沙箱内外均免确认运行**（企业版对沙箱外使用独立 `unsandboxed(...)`） |
| `read_url` | `read_url(domain)` 或 `*` | **Ask** | 匹配域名及子域名，同时**自动编译进终端沙箱的出站网络白名单**！ |
| `execute_url` | `execute_url(domain)` / `localhost:port` | **Ask** | 控制内置浏览器子代理打开页面；`localhost` 按端口严格隔离，`read_url` 授权不覆盖它 |
| `download_url` | `download_url(domain)` | **Ask** | 控制浏览器子代理下载；可执行与高危主动标记文件默认被阻断 |
| `mcp` | `mcp(server/tool)` / `mcp(server/*)` | **Ask** | 强烈建议按具体只读工具或只读 Server 白名单，**切勿配置 `mcp(*)`** |

---

## 2. 预设档位怎么选？（最省心均衡配方）

| 预设（App / CLI） | 终端沙箱 | 终端命令策略 | 文件访问策略 | 推荐结论 |
| :--- | :--- | :--- | :--- | :--- |
| **`Auto`**（CLI: `"agentMode": "auto"`） | **默认开启** | 沙箱内直通；需出沙箱时自动评估，安全可逆免弹窗、高危不可逆暂停询问 | 工作区 + 临时目录 + 安全 VCS 仓库与非覆盖追加自动放行；敏感路径（`.git`/`hooks.json`/`mcp_config.json`）仍强询问 | **个人主力最推荐！** 完美兼顾安全底线与零审批疲劳 |
| **`Request Review`**（v2.39.0 合并默认；CLI: `proceed-in-sandbox`） | 可用时开启 | 沙箱内直通；沙箱外一律询问（除非有 `command` Allow 规则） | 工作区 + 临时目录（无沙箱则仅工作区） | 偏保守开发、或企业账号（企业版暂不含 `Auto`）的首选均衡方案 |
| **`Turbo`**（CLI: `always-proceed` / `--dangerously-skip-permissions`） | **关闭** | 全无限制自动执行 | 全磁盘读写 + Web/MCP 全放行 | **日常严禁使用！** 仅限无凭据一次性沙箱虚拟机 |

---

## 3. Windows 用户必看：两条极容易踩爆的权限匹配规则！

> **一手官方证据（`antigravity.google/docs/permissions.md` v2.33.0+）**：

### 坑点 1：Windows PowerShell 下**禁用前缀匹配**，必须用 `regex:`！
- 在 macOS/Linux（POSIX Shell）下，`command(git)` 可以自动前缀匹配 `git status`、`git diff`。
- **但在 Windows（`PowerShell` / `pwsh` / `cmd`）下**，因为引号与语句连接语义与 POSIX 截然不同，Antigravity **强制禁用前缀匹配，改为整行逐字符精确匹配**！
- **正确写法**：在 Windows 下给 `settings.json` 写 Allow / Deny 命令规则，必须使用 `command(regex:...)`，并且**严格排除 `;`、`|`、`` ` ``、`$()` 等命令注入字符**！
  - ✅ 安全 Allow 样例：`command(regex:^git (status|diff|log|branch)( [^;|&`$]*)?$)`
  - ✅ 安全 Deny 样例：`command(regex:.*(Remove-Item.*-Recurse|rm -rf|git push.*--force|git reset --hard).*)`

### 坑点 2：Windows 路径匹配自动剥离盘符并转为 `/`
- Antigravity 评估文件路径规则前，会先把 `C:\Users\alice\.ssh` 归一化为 `/Users/alice/.ssh`（去掉 `C:` 并把 `\` 换成 `/`）。
- 因此在 `permissions.deny` 中封禁凭据目录时，写成 `read_file(/Users/<你的用户名>/.ssh)`、`read_file(/Users/<你的用户名>/.aws)`（注意开启终端沙箱时 `read_file`/`write_file` 必须用绝对路径或 `*`）。
- **好消息**：Terminal Sandbox 默认已自动屏蔽 `~/.ssh`、`.env`、`~/.git-credentials` 以及 `AppData\Roaming`（常见开发工具链除外），显式加 Deny 属于双保险。

---

## 4. 用 `PreToolUse` Hook 补齐静态规则盲区（动态参数审查）

静态权限规则无法检查复杂多参数组合或文件内容细节（例如“允许编辑 `Assets/Scripts/`，但禁止修改 `.meta` 或禁止删除测试用例断言”）。通过 `.agents/hooks.json` 的 **`PreToolUse`** Hook 可以用 Windows PowerShell 脚本解析完整 Tool Call JSON：

- **必须牢记的官方 Fail-Open 契约（`agy-customizations/docs/hooks.md`）**：
  - 用户与工作区级 `PreToolUse` Hook 如果脚本报错（非 0 退出码、超时、输出非合法 camelCase JSON），系统会**记录错误并 Fail-Open（放行）**以免坏脚本卡死工作流！
  - 因此，**拦截危险操作时，脚本必须正常 `exit 0` 并在 `stdout` 打印严格 camelCase JSON**：
    ```json
    {"decision": "deny", "reason": "禁止直接修改 .meta 或执行强推命令"}
    ```
  - 决策取值说明：`"allow"`（自动放行）、`"deny"`（立即硬阻断）、`"ask"`（弹出审批，遵守缓存）、`"force_ask"`（无视历史“始终允许”缓存，每次必问）。
- **交互弹窗省事小技巧**：在 Editor 遇到文件/URL/MCP 审批弹窗时，点击 Allow 前可以**直接在弹窗输入框编辑放宽路径范围**（例如把单文件 `/project/a.txt` 改成目录 `/project`），仅对当前回合生效，省去后续连环确认（注：终端命令不支持编辑范围）。

---

## 5. 官方证据来源

- Antigravity Agent Permissions（`deny > ask > allow`、Windows exact-match 与路径归一化）：[https://antigravity.google/docs/permissions](https://antigravity.google/docs/permissions)
- Antigravity Terminal Sandbox（AppContainer 隔离与沙箱网络白名单）：[https://antigravity.google/docs/sandbox](https://antigravity.google/docs/sandbox)
- Antigravity Lifecycle Hooks（`PreToolUse` JSON 契约与 Fail-Open/Fail-Closed 边界）：[https://antigravity.google/docs/hooks](https://antigravity.google/docs/hooks)

---

配套模板：[settings.json.example](../templates/settings.json.example) | [hooks.json.example](../templates/hooks.json.example) | [pretool_guard.ps1](../templates/pretool_guard.ps1) | 下一章：[Antigravity 全局与项目宪法、Skills、Plugins 与 Hooks 指南](../03_Constitution_and_Skills/global_and_project_rules.md)
