# DeepSeek Harness (`dsh`) 全局与项目宪法规则及 Skills 配置指南

> 对应需求：`1.b.3`（DeepSeek - `dsh` 专属落地）。跨 CLI 单源维护方案与 Windows HardLink 同步脚本见 [跨 CLI 统一宪法架构](../../Common/03_Universal_Constitution_Spec/cross_cli_constitution_guide.md)。

---

## 1. DSH 宪法与技能加载插件体系

在 `dsh` 中，连“读取宪法”和“按需加载 Skill”本身都是由官方插件承载的——这意味着你需要确认对应插件已在当前 Profile 中启用：

| 能力模块 | 承载插件（参考官方包名） | 全局路径 | 项目路径 | 工作机制 |
| :--- | :--- | :--- | :--- | :--- |
| **运行时与安全配置** | Cordis 核心 + `@deepseek-ai/dsh-permission-presets` | `$DSH_HOME/cordis.patch.yml` | 项目特定 overlay/配置 | 决定加载哪些插件、模型端点与默认安全预设 |
| **常驻宪法指令** | `@deepseek-ai/dsh-agent-instructions` | `~/.dsh/AGENTS.md` | `<repo>/AGENTS.md`（从 CWD 向上遍历目录树动态发现） | 自动扫描并注入会话系统提示，治理沟通纪律、反讨好（Anti-Sycophancy）与安全红线 |
| **按需渐进技能** | `@deepseek-ai/dsh-skill` + `dsh-skill-filesystem` | `~/.agents/skills/` 与 `~/.dsh/skills/` | `<repo>/.agents/skills/<name>/SKILL.md` | **分层提供者合并 + 渐进式披露**：启动仅注入 Skill 元信息，命中任务时按需读取正文，极大保护 DeepSeek Prefix Cache 与上下文预算 |

---

## 2. 针对 DeepSeek 模型特性的宪法编写要点

除了通用三角色 P0/P1/P2 规则外，在编写供 DeepSeek 模型执行的 `AGENTS.md` 时，有三点经实战检验的高收益调优技巧：

1. **显式写明“反讨好 + 直接纠错（Anti-Sycophancy）”**：
   - 与 `dsh-agent-instructions` 倡导的沟通卫生一致：在全局 `~/.dsh/AGENTS.md` 中明确指令“发现需求矛盾、Unity 性能隐患或架构漏洞时直接反驳并给出依据，不顺着错误假设硬写代码”。
2. **为长上下文设定主动聚焦纪律（避免“窗口大就全读”）**：
   - DeepSeek 高上下文窗口 + 低廉缓存容易诱发新手（和模型自己）产生“反正便宜，把 30 个文件全塞进去读”的坏习惯——**上下文一脏，即使便宜也会触发 Context Rot 导致幻觉与漏改**！
   - 务必将 [省 Token 检索纪律](../../Common/04_Frontier_Frameworks/assets/token_discipline_rules.md) 写进 `~/.dsh/AGENTS.md`，强制 `rg` 定位 + 切片读取，省钱的同时显著提升代码精准度。
3. **最大化兼容 Codex / Antigravity 单源复用**：
   - 直接将 `~/.dsh/AGENTS.md` 硬链接到唯一事实源 `~/.agents/AGENTS.md`（Windows PowerShell 脚本见 [单源同步脚本](../../Common/03_Universal_Constitution_Spec/cross_cli_constitution_guide.md#3-windows-powershell-一键建立全局宪法单源同步)）；
   - 项目内统一使用 `<repo>/AGENTS.md` 与 `<repo>/.agents/skills/<name>/SKILL.md`——`dsh-skill-filesystem` 原生扫描 `.agents/skills`，**零额外转换成本**！

---

## 3. Skill 分层覆盖策略（个人 vs 团队）

当全局 `~/.agents/skills/` 与项目 `<repo>/.agents/skills/` 存在同名 Skill 时，遵循“**项目局部优先覆盖全局**”原则。合理分工如下：
- **放进全局 `~/.agents/skills/`**：你跨所有项目都要用的通用能力（如 `git-commit-hygiene`、`independent-diff-review`、`powershell-diagnostics`）。
- **放进项目 `<repo>/.agents/skills/`（提交 Git）**：与具体业务强绑定的重型流程（如 `unity-combat-spec-review`、`unity-release-asset-audit`、`web-prisma-migration-review`）。

---

配套模板：[AGENTS.dsh.example.md](../templates/AGENTS.dsh.example.md) | 下一章：[DSH 推荐插件、Creator Mode 与元编排生态](../04_Tools_Plugins_Skills/recommended_ecosystem.md)
