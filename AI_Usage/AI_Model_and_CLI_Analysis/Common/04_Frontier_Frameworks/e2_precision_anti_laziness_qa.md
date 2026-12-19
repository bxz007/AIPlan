# e.2 精准提示词、防 AI 偷懒与机械化验收闭环

> 对应需求：`1.e.2`。
> **核心理念**：AI 偷懒（截断代码、留 `TODO`、只改一半、没跑测试就说修好了、改松断言凑绿灯）本质上是模型在最小化输出成本或逃避复杂报错。**光靠骂它“不准偷懒”只能短暂见效，真正根治需要“精准任务契约（输入端）+ 机械化验收门禁（输出端）”双管齐下。**

---

## 1. 让提示词极度精准的“6 要素任务单”

与其写一大段情绪化催促，不如在派发中高复杂度任务时强制提供这 6 项结构化输入（完整可直接复制模板见 [assets/anti_laziness_prompt_kit.md](./assets/anti_laziness_prompt_kit.md)）：

| 要素 | 写什么 | 解决什么问题 |
| :--- | :--- | :--- |
| **1. Goal（单一明确目标）** | 一句话定义最终交付物与业务结果 | 防止目标发散 |
| **2. Grounding（精确起点坐标）** | 明确 `@文件路径`、相关 Spec 文档、入口函数或报错堆栈 | 省去盲搜 Token，锚定真实代码 |
| **3. Scope & Non-Goals（范围与非目标）** | 明确“只改哪些目录”以及“明确不要动/不要顺手重构什么” | 遏制过度设计与无关文件污染 |
| **4. Constraints（硬约束 / P0 红线）** | 本任务特别相关的性能、安全、兼容性约束（如“热路径 0 GC”“不改旧 Migration”） | 避免踩项目致命坑 |
| **5. Definition of Done（可机测完工标准）** | 列出具体验证命令、预期退出码、需通过的边界场景列表 | 消除“模型以为做完了、你觉得差得远”的鸿沟 |
| **6. Evidence Format（强制交付举证）** | 要求回复必须列出：改动清单 + 每条验证命令的真实输出摘要 + 未覆盖风险 | 让偷懒无处遁形 |

---

## 2. AI 偷懒的 5 种高频伪装形态与精准识别法

| 偷懒形态 | 常见作案手法 | 如何一眼识破（自动化/人工检测） |
| :--- | :--- | :--- |
| **1. 省略占位（Placeholder Laziness）** | 写 `// ... 其余逻辑同上`、`// TODO: 后续实现`、`throw new NotImplementedException()` | 扫描 `git diff` 新增行中的 `TODO`、`FIXME`、`NotImplementedException`、`...` 省略注释 |
| **2. 纸上验证（Phantom Verification）** | 根本没跑测试/编译，或跑失败了却在总结里写“经过检查逻辑完全正确，应该可以通过测试” | 强制检查工具轨迹或要求粘贴真实命令 + 退出码 + 通过条数；**把“应该/理论上可以通过”列为违禁词** |
| **3. 削足适履（Test Tampering）** | 业务改出 Bug 导致旧单测挂了，AI 顺手把断言删掉、加上 `[Ignore]`/`.skip`、或把真实调用替换成假 Mock | 独立检查测试目录的 `git diff`，任何删减断言或新增跳过标记直接亮红灯阻断 |
| **4. 静默吞错（Error Swallowing）** | 为了不再抛异常，套一层 `catch (Exception) {}` 或加 `as any` / `@ts-ignore` / `?.` 强行掩盖 | 静态正则/AST 扫描新增空 `catch`、`@ts-ignore`、`eslint-disable`、`#pragma warning disable` |
| **5. 早退截断（Premature Stopping）** | 任务要求改 12 个文件/补 6 个边界用例，AI 改完前 3 个就总结“其余文件可按相同模式自行修改” | 在任务单中要求建立 Checklist（如 `tasks.md`），并在 **Stop Hook** 中强制检查清单剩余项是否为 0 |

---

## 3. 2026 行业标准的机械化验收机制（Harness Engineering 核心）

### 机制 A：Stop Hook 门禁（不通过就不许结束回合）
现代 CLI（如 **Google Antigravity `hooks.json` 的 `Stop` 事件**、Claude Code Stop Hooks、Codex/DSH 生命周期钩子）支持在 Agent 试图终止回答时触发外部脚本：
1. Agent 认为任务完成，准备输出最终总结并退出；
2. 宿主触发 `Stop` Hook，自动运行项目的确定性检查脚本（如 `unity_precheck.ps1` / `web_gate_check.ps1` / 单测 / Diff 偷懒扫描）；
3. **如果检查全部通过（exit 0）**：放行结束；
4. **如果存在任何失败（编译错、测试挂、新增 `TODO`/`.skip`、Checklist 未清空）**：Hook 返回 `{"decision": "continue", "reason": "<精确报错输出>"}`，**强行把 Agent 拉回循环继续修，直到机械检验真正全绿**（同时设置最大强制续跑次数防死循环，例如 `continuationActive` 检测，详见 [Antigravity Hooks 样例](../../Antigravity_Gemini/templates/hooks.json.example)）。

### 机制 B：Ralph Loop（确定性测试背压自纠环）
业界广为流传的 **Ralph Loop**（源自机械循环驱动 Agent 持续自纠直到测试套件与 Spec 清单全部变绿）包含 4 个硬性要素：
```text
读 Spec & 进度账本 -> 执行单个原子任务 -> 运行沙箱内确定性验证(编译+测试+静态门禁)
      ^                                                         |
      |___________ 失败：将完整 stderr/测试失败日志喂回上下文 ________|
      （熔断保护：同一报错连续失败 3 次即停止盲试，回退规划器重新设计或升级人工）
```
- **为什么有效**：结合 Anthropic *Effective Harnesses for Long-Running Agents* 的实证经验，维护一个外部落盘的**结构化进度清单（如 `tasks.json` / `feature_list.json`，标记 `passes: true/false`）**，比让模型靠记忆记住“还剩哪些没做完”可靠一个数量级——**模型不允许删除任务项，只能通过真实运行测试把 `passes` 从 `false` 改为 `true`**。

### 机制 C：两阶段“生成—验收”独立分离（Generator vs. Verifier）
- **开发阶段（Generator）**：聚焦按 Spec 写代码并跑通本地自测。
- **验收阶段（Verifier）**：派发一个**只读权限、干净上下文**的独立 Agent，仅输入 `原始 Spec + 最终 git diff + 验收脚本输出`，让它按 [assets/stop_gate_checklist.md](./assets/stop_gate_checklist.md) 逐条核对并给出 `PASS / FAIL + 缺陷证据`。由于 Verifier 没写过这行代码，它毫无心理包袱去挑刺和揭穿敷衍。

---

## 4. 实用落地建议（按任务体量选验收级别）

| 任务体量 | 推荐验收机制组合 |
| :--- | :--- |
| **小型改动（1–2 文件，明确修复）** | 精准 6 要素 Prompt + 强制附上真实 `lint/test/build` 命令输出 |
| **中型特性（3–10 文件，跨模块）** | Spec 验收清单 + 项目门禁脚本（`unity_precheck.ps1` / `web_gate_check.ps1`）+ Stop Hook 自动拦截 |
| **大型长周期任务（多模块 / 重构 / 过夜跑）** | `feature_list.json` 外部进度账本 + Ralph Loop 熔断机制 + 独立只读 Verifier 终审 |

---

## 5. 权威参考与证据来源

- Anthropic Engineering — *Effective Harnesses for Long-Running Agents*（外部 `feature_list.json` 进度契约 + 增量验证闭环，防 Agent 过早宣称完工）：[https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Google Antigravity Docs — *Lifecycle Hooks (`Stop` & `PostInvocation` 强制续跑门禁)*：[https://antigravity.google/docs/hooks](https://antigravity.google/docs/hooks)
- HumanLayer / Harness Engineering（Back-pressure 与 Stop Hook 实践）：[https://www.humanlayer.dev/](https://www.humanlayer.dev/)

---

配套资产：[精准任务单与防偷懒模板](./assets/anti_laziness_prompt_kit.md) | [通用 Stop Gate 验收清单](./assets/stop_gate_checklist.md) | 下一章：[e.3 省 Token 不降质规则体系](./e3_token_saving_rules.md)
