# 通用安全授权矩阵模板（可直接对照落盘到各 CLI）

> 使用方式：在启用任何新 AI CLI 前，先勾选并确定你项目的下表基线，然后直接翻译为对应工具的原生配置：
> - **Codex CLI** -> `config.toml` Permission Profile + `.codex/rules/*.rules`（参见 [Codex 安全配置](../../Codex_GPT/02_Security_and_Approval/security_and_approval.md)）
> - **DeepSeek Harness** -> `cordis.patch.yml` `@deepseek-ai/dsh-permission-presets`（参见 [DSH 安全配置](../../DeepSeek_Harness/02_Security_and_Approval/security_and_approval.md)）
> - **Antigravity** -> `settings.json` `permissions` + `.agents/hooks.json`（参见 [Antigravity 安全配置](../../Antigravity_Gemini/02_Security_and_Approval/security_and_approval.md)）

---

## 1. 文件与目录权限基线

| 路径类别 | 典型路径示例（Windows / 通用） | 推荐等级 | 理由 |
| :--- | :--- | :--- | :--- |
| 当前项目源码目录 | `src/`, `Assets/Scripts/`, `tests/`, `docs/` | **L1 沙箱内允许读写** | 核心工作区，有 Git 追溯 |
| 项目内敏感配置文件 | `.env`, `.env.*`, `*.keystore`, `*.jks`, `secrets.*`, `appsettings.Production.json` | **L3 Deny（禁读且禁写）** | 防止密钥进入 LLM 上下文或外泄 |
| 项目内 Agent 治理与 CI 配置 | `.agents/hooks.json`, `.codex/`, `.github/workflows/`, `ProjectSettings/ProjectSettings.asset` | **L2 Ask（写入需审批）** | 防止 Agent 自我提权、关闭门禁或污染发布配置 |
| Unity 元数据与场景二进制 | `*.meta`, `*.unity`, `*.prefab`, `*.asset`（大文件） | **L2 Ask 或专项规则约束** | 禁止凭空删改 GUID/YAML 结构导致资产大面积丢失 |
| 宿主机用户凭据目录 | `~/.ssh`, `~/.aws`, `~/.azure`, `~/.kube`, `~/.git-credentials`, `AppData/Roaming` 凭据 | **L3 Deny（禁读且禁写）** | 最高危资产，沙箱与规则双重封死 |
| 系统目录与项目外其他仓库 | `C:/Windows`, `C:/Program Files`, 其他无关目录 | **L3 禁写 / L2 读需审批** | 控制爆炸半径在单一工作区 |

---

## 2. 终端命令授权基线（Windows PowerShell + 通用）

| 命令分类 | 典型命令模式 | 推荐等级 | 特别提醒（防参数绕过） |
| :--- | :--- | :--- | :--- |
| **只读检索与 Git 观测** | `rg`, `fd`, `git status`, `git diff`, `git log`, `git branch`, `Get-ChildItem`, `Select-String` | **L0 Allow** | 禁止带 `git -c` 覆写配置或命令替换 `$(...)` |
| **本地编译与测试** | `dotnet build`, `dotnet test`, `npm run lint`, `npm run typecheck`, `npm test`, `pytest`, `npx tsc --noEmit` | **L1 Sandbox Allow** | 放在无网沙箱内运行；确保测试不会连接线上数据库 |
| **本地代码格式化** | `npx prettier --write`, `dotnet format`, `eslint --fix` | **L1 Sandbox Allow** | 仅限工作区范围 |
| **依赖安装与版本变更** | `npm install`, `pnpm add`, `pip install`, `dotnet add package`, `winget`, `choco` | **L2 Ask** | 防止引入恶意投毒包或锁定版本漂移；需外网 |
| **Git 写远端与改历史** | `git push`, `git tag`, `gh pr create`, `git rebase`, `git checkout -- .` | **L2 Ask** | 本地 `git add`/`git commit` 可视习惯设为 L1/L2，但推送远端必须 L2 |
| **高危破坏性命令** | `rm -rf`, `Remove-Item -Recurse -Force`, `git push --force`, `git reset --hard`, `git clean -fdx`, `DROP DATABASE`, `sudo` | **L3 Deny** | 即使沙箱内也应拦截，防止误清未提交代码 |
| **远端代码执行 / 外传** | `curl \| sh`, `irm ... \| iex`, `Invoke-WebRequest` 上传, `nc`/`ssh`/`scp` | **L3 Deny** | 杜绝提示词注入触发的数据外泄与木马下载 |

---

## 3. 网络、浏览器与 MCP 授权基线

| 能力域 | 推荐等级 | 均衡落地策略 |
| :--- | :--- | :--- |
| **只读文档型 MCP**（如 Context7 查库文档、只读代码索引） | **L0 Allow（按具体工具白名单）** | 只放行 `mcp(context7/*)` 等确定只读工具，禁止 `mcp(*)` 全局放行 |
| **本地开发型 MCP**（如 Unity MCP 读场景/跑测试、Playwright 访问 `localhost`） | **读操作 L0 Allow / 写场景或删改 L2 Ask** | 区分只读观测工具与写盘/销毁工具，切忌整包放行 |
| **外部写操作 MCP**（GitHub 建 PR/合代码、数据库写、发邮件/钉钉/Slack） | **L2 Force Ask** | 每次对外发声或落库必须人眼确认最终载荷 |
| **网页读取 (`read_url`)** | **官方技术文档白名单 L0 / 其余 L2 Ask** | 可白名单 `docs.unity3d.com`, `learn.microsoft.com`, `developer.mozilla.org`, `nextjs.org`, `github.com` |
| **浏览器自动化 (`execute_url`)** | **`localhost:<dev_port>` L1 / 外网域名 L2 Ask** | 严格隔离开发端口与带登录态的个人/生产网站 |

---

返回：[安全授权心智模型](./security_authorization_model.md) | [Common 目录](../README.md)
