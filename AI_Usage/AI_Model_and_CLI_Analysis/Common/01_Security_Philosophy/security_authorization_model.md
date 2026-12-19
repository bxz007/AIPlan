# 安全授权基础心智模型：均衡安全与低打扰

> 对应需求：`1.b.2` 通用基础原理（各 CLI 具体语法映射见 [Codex 安全配置](../../Codex_GPT/02_Security_and_Approval/security_and_approval.md)、[DSH 安全配置](../../DeepSeek_Harness/02_Security_and_Approval/security_and_approval.md)、[Antigravity 安全配置](../../Antigravity_Gemini/02_Security_and_Approval/security_and_approval.md)）。

---

## 1. 为什么“全自动”和“全人工确认”都会失败？

新上手 AI Coding CLI 时，绝大多数人会陷入两个极端：

| 极端策略 | 表面体验 | 真实灾难与工程证据 |
| :--- | :--- | :--- |
| **全放行（YOLO / Turbo 无沙箱）** | 零打断、跑得极快 | 1. **间接提示词注入（Indirect Prompt Injection）**：网页、第三方 README、Issue 评论或 MCP 返回值中隐藏恶意指令，诱导 Agent 读取 `~/.ssh`、`.env` 并外传。<br>2. **不可逆破坏**：误执行 `Remove-Item -Recurse -Force`、`git reset --hard`、`DROP TABLE` 或误改 Unity `.meta` 导致全项目引用丢失。 |
| **全人工确认（Strict / 每次读改都弹窗）** | 看似最安全 | **审批疲劳（Approval Fatigue）**：当 10 分钟内弹出 40 次 `git status`、`rg`、`dotnet test` 确认框时，人脑会退化为机械连点 `y`——结果真正危险的那一次（如 `git push --force` 或执行远端下载脚本）反而被条件反射放行，**实际安全性低于分层自动模式**。 |

**核心工程结论（来自 OpenAI Codex 与 Google Antigravity 官方安全架构的共同收敛）**：
> **必须把“物理执行边界（OS Sandbox）”与“人工审批策略（Approval Policy）”解耦。**
> - **沙箱决定爆炸半径（Blast Radius）**：即使模型抽风或遭遇注入，OS 级沙箱从内核层面物理阻断其碰触敏感目录与未授权外网。
> - **审批决定跨界放行（Boundary Crossing）**：在沙箱内、可逆的日常研发动作自动执行（消除 80%+ 无效弹窗）；只有**跨出沙箱、不可逆、涉及外部世界或凭据**的动作才弹窗或硬拒绝。

---

## 2. 四级授权心智模型（L0 – L3）

无论你使用 Codex、DeepSeek Harness 还是 Antigravity，建议统一使用以下四级分类来配置你的权限策略：

| 等级 | 策略定位 | 典型操作清单 | 建议执行方式 | 典型风险评估 |
| :--- | :--- | :--- | :--- | :--- |
| **L0 静默放行** | 只读观测、无副作用、无外网 | 读取工作区代码、`git status/diff/log`、`rg`/`fd`/`Select-String` 搜索、静态类型检查、只读单测、Code Linter（非自动写盘或仅在沙箱内） | **Allow（免确认自动执行）** | 爆炸半径近乎为 0，高频触发，必须放行以消除疲劳 |
| **L1 沙箱自治** | 工作区内可逆修改、本地构建 | 修改工作区源码（在 Git 版本控制下）、运行本地编译/单测/构建脚本、生成临时构建产物 | **Sandbox Auto（沙箱内免确认，越界立即转 Ask）** | 有 Git 兜底可随时回滚，OS 沙箱禁止访问凭据与外网 |
| **L2 跨界确认** | 跨沙箱/联网/状态外泄/高成本 | `npm install`/`dotnet add package` 装包、`git push`/创建 PR、访问外网 API、执行写操作 MCP（改数据库/发消息/发邮件）、修改工作区外文件、运行自定义未知脚本 | **Ask / Force Ask（强制人工审查参数后确认）** | 动作产生外部副作用或引入供应链风险，频率较低，值得人眼把关 |
| **L3 永久红线** | 凭据窃取、不可逆毁灭、权限逃逸 | 读取/修改 `~/.ssh`、`~/.aws`、`~/.git-credentials`、`.env*`/密钥文件；`rm -rf`/`Remove-Item -Recurse -Force` 根或非构建目录；`git push --force` 主分支；`sudo`/提权；修改安全配置自身（如 `hooks.json`/`settings.json`/`config.toml`）；管道执行远端脚本（`irm ... \| iex`、`curl \| sh`） | **Deny（硬拒绝，永不放行）** | 一旦执行无法挽回或直接失窃凭据，必须在规则层与 Hook 层双重封死 |

---

## 3. Windows 环境的 4 条关键安全注意事项（实战必读）

在 Windows（尤其是 Windows PowerShell 5.1+）下使用 AI CLI，有四处极易忽略的平台差异：

1. **PowerShell 命令匹配陷阱（前缀白名单失效与绕过）**
   - **证据**：Google Antigravity 官方 `permissions.md`（v2.33.0+）明确指出，由于 Windows PowerShell / `pwsh` / `cmd` 的引号转义与语句串联语义与 POSIX Shell 差异巨大，Antigravity 在 Windows Shell 下**默认禁用前缀匹配，要求整行精确匹配或使用 `regex:` 规则**。
   - **实战影响**：你在 Linux 下常用的 `command(git)` 到了 Windows 可能依然频繁弹窗；同时，如果你手写过于宽泛的正则（如 `command(regex:git .*)`），攻击者可通过 `;` 串联或子表达式 `$(...)` 绕过。**正确做法**：正则必须锚定并排除命令串联符（如 `;`、`|`、`` ` ``、`$()`）。
2. **OS 级沙箱的系统版本前提**
   - **证据**：Antigravity Windows Terminal Sandbox 基于进程安全环境 + AppContainer，要求 **Windows 11 24H2 及 2026 年 8 月后更新**；Codex CLI 在 Windows 上同样依赖平台沙箱或 WSL2 `bubblewrap`。若系统版本不满足，沙箱会自动降级（例如 `proceed-in-sandbox` 退化为 `request-review`）。
   - **实战建议**：首次启用某 CLI 后，**先验证沙箱是否真实生效**（如执行 `codex doctor` 或在沙箱内尝试读取 `$HOME\.ssh` 验证被拒），不要以为配了开关就万事大吉。
3. **路径归一化差异**
   - Windows 存在盘符（`C:\`、`E:\`）与反斜杠，部分 CLI（如 Antigravity）在评估规则前会剥离盘符并统一转为 `/`；写 Deny 规则保护凭据时，务必同时核对该 CLI 的路径书写格式并做一次实际测试。
4. **“先 Git 快照，再放手让 Agent 改”**
   - 在 Windows 下如果沙箱尚未覆盖某些工具（如 Unity Editor 进程联动、COM/本地服务调用），**工作树干净（`git status` 无未提交改动）或单开工作分支**是你最廉价的物理安全网。

---

## 4. 静态规则的盲区与动态门禁（PreToolUse Hook）

静态规则（白名单/黑名单）通常只看“命令前缀”或“路径前缀”，存在三类天然盲区：
- **安全命令 + 危险参数**：如 `git` 在白名单内，但 `git push --force origin main` 或 `git -c core.pager=...` 极度危险；`python` 在白名单内，但 `python -c "import os; os.system(...)"` 等同于任意代码执行。
- **写文件到敏感位置**：如工作区内允许写文件，但 Agent 顺手修改了 `.github/workflows/`、`.env`、`hooks.json` 或 Unity 的 `ProjectSettings/` 核心签名配置。
- **跨工具链组合**：先写一个 `.ps1` 脚本到工作区，再调用 `powershell -File` 执行。

**最佳实践**：采用 **“三道防线”**：
1. **第一道（OS Sandbox）**：物理隔离磁盘与外网（兜底所有命令）。
2. **第二道（Deny > Ask > Allow 静态规则）**：秒级拦截已知红线，放行确定安全的只读与单测命令。
3. **第三道（PreToolUse Hook 动态检查）**：用轻量级 PowerShell/Python 脚本解析完整 Tool Call JSON 参数，精准拦截高危子参数（如 `--force`、`--no-verify`、破坏性 SQL、改 `.meta` 文件等）。具体可直接套用的 PowerShell 门禁脚本见 [Antigravity hooks.json 样例](../../Antigravity_Gemini/templates/hooks.json.example)。

---

## 5. 证据与权威参考

- Google Antigravity Official Docs — Agent Permissions (`deny > ask > allow`, Windows exact-match rules, shell injection constructs): [https://antigravity.google/docs/permissions](https://antigravity.google/docs/permissions)
- Google Antigravity Official Docs — Terminal Sandbox (OS primitives & Windows AppContainer requirements): [https://antigravity.google/docs/sandbox](https://antigravity.google/docs/sandbox)
- OpenAI Codex Documentation — Security, Sandboxing & Permission Profiles: [https://developers.openai.com/codex](https://developers.openai.com/codex)
- DeepSeek Harness — Plugin Security & Permission Presets (`@deepseek-ai/dsh-permission-presets`): [https://github.com/deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)
- OWASP Top 10 for LLM Applications (LLM01 Prompt Injection & LLM06 Excessive Agency): [https://genai.owasp.org/llm-top-10/](https://genai.owasp.org/llm-top-10/)

---

配套模板：[安全权限矩阵清单模板](./permission_matrix_template.md) | 返回：[Common 目录](../README.md)
