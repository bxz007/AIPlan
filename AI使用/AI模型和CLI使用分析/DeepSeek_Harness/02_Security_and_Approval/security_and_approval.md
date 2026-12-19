# DeepSeek Harness (`dsh`) 安全授权与插件边界治理

> 对应需求：`1.b.2`（DeepSeek - `dsh` 专属落地）。通用四级安全心智（L0–L3）请先阅读 [Common 安全授权心智模型](../../Common/01_Security_Philosophy/security_authorization_model.md)。

---

## 1. DSH 特有的双重安全风险面（比普通 CLI 多一层！）

在 Codex 或 Antigravity 中，你主要防范“Agent 调壳命令/工具越权”。而在 **DeepSeek Harness (`dsh`)** 中，因为采用“万物皆插件”架构，你必须同时守住**两道安全闸门**：

1. **运行时执行闸门（Agent 动作边界）**：由权限预设插件（如 `@deepseek-ai/dsh-permission-presets`）和沙箱插件控制模型能否读写工作区外文件、执行高危终端命令或调用外部 MCP。
2. **插件供应链闸门（Cordis 宿主代码边界）**：**官方明确警示——安装并启用任何第三方 Cordis 插件都会直接以当前本机用户权限执行本地 TypeScript/JS 代码**（可直接访问文件系统、环境变量与网络），**它处于 Agent 沙箱之外**！

---

## 2. 均衡授权配置：`@deepseek-ai/dsh-permission-presets` 推荐策略

`dsh` 通过模块化插件配置将 **Sandbox（物理边界）** 与 **Approval（审批频率）** 封装为可切换的预设（完整可参考 YAML 见 [cordis.patch.yml.example](../templates/cordis.patch.yml.example)）：

| 预设名称 | 沙箱级别 (`sandbox`) | 审批级别 (`approval`) | 适用场景与均衡评价 |
| :--- | :--- | :--- | :--- |
| **`read-only-audit`**（推荐自建） | `read-only` | `ask` | 陌生仓库调研、安全审查、独立 Verifier 验收 |
| **`workspace-write`**（**强烈推荐设为 `defaultPreset`**） | `workspace-write` | `ask` | **日常主力均衡模式**：文件修改严格锁定在当前项目目录内，高危或跨边界命令触发人工确认，既防误伤系统又不陷入全弹窗地狱 |
| **`danger-full-access`**（高危，严禁设为默认！） | `danger-full-access` | `never` | **仅限完全隔离的临时容器 / 一次性虚拟机**内无人值守实验；严禁在有个人凭据和正式 Unity/Web 工程的宿主机开启 |

---

## 3. 第三方插件与 Creator Mode 审核红线（5 步防供应链投毒）

在安装社区 `dsh-plugin` 或接受 Creator Mode 自动生成的本地插件前，务必执行 5 项快速核查：

1. **优先官方命名空间**：日常基础能力尽量只用 `@deepseek-ai/dsh-*` 官方维护包；
2. **先读源码再挂载**：社区插件或 Creator Mode 写出的 `src/*.ts` 在写入 `cordis.patch.yml` 前，重点扫一遍是否包含 `child_process`、`fs` 访问 `$HOME`/`.env`、以及向陌生域名发起的 `fetch`/`http` 请求；
3. **凭据最小化隔离**：不要把生产数据库密码、云厂商主 Key 或个人 SSH 私钥放进启动 `dsh` 的默认 shell 环境变量中；仅注入当前模型 API Key 与非敏感开发变量；
4. **外挂 MCP 同样遵循读写分离**：通过插件接入 Unity MCP / Playwright / GitHub MCP 时，只读查询可设为低摩擦，凡写盘/发 PR/执行变更一律保留审批；
5. **Meta-Orchestration 子 Agent 权限不得高于宿主**：当用 `dsh` 调度 Codex 或 Claude Code 作为子代理时，**严禁给子代理传递跳过审批/全放行参数（如 `--dangerously-skip-permissions`）**，子代理必须仍处于各自沙箱与受限 Profile 之下！

---

## 4. 配合 Git 与 Windows PowerShell 构建物理兜底

由于开源运行时插件迭代快，建议在 Windows 宿主机养成两条铁律习惯：
- 每次启动大型自动化任务前确保工作区 `git status` 干净或单开独立特性分支（`git checkout -b ai/<task>`）；
- 将 [unity_precheck.ps1](../../Common/02_Role_Rules_P0_P1_P2/Unity_GameDev/templates/unity_precheck.ps1) 或 [web_gate_check.ps1](../../Common/02_Role_Rules_P0_P1_P2/Web_FullStack/templates/web_gate_check.ps1) 设为改动后的必跑检查门禁，防止逻辑越权或 `.meta`/Migration 误损。

---

## 5. 证据与参考来源

- DeepSeek Harness GitHub 仓库（`@deepseek-ai/dsh-permission-presets` 配置范式与第三方插件本地执行安全警示）：[https://github.com/deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)

---

配套模板：[cordis.patch.yml.example](../templates/cordis.patch.yml.example) | 下一章：[DSH 全局与项目宪法及 Skills 配置](../03_Constitution_and_Skills/global_and_project_rules.md)
