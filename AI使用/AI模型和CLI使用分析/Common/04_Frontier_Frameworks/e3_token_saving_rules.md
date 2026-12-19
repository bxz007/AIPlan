# e.3 省 Token 却不影响开发质量的提示与工程规则体系

> 对应需求：`1.e.3`。
> **核心发现**：实测表明，AI 编程会话中 **60%–80% 的 Token 浪费不是花在“写代码”上，而是花在“无效的上下文填充与重复空转”上**——整文件盲读大文件、误扫 `Library/`/`node_modules/`、把过大的常驻规则/十几个 MCP Schema 每轮重复发送、以及长对话不压缩导致每回合把 10 万旧 Token 重算一遍。
> **好消息**：按以下规则治理上下文，不仅能**省下 40%–70% Token（与配额）**，还会因为上下文信噪比提高而**直接提升代码质量与准确率**！

---

## 1. 六大高 ROI 省 Token 规则（零质量折损）

### 规则 1：严格执行“精确搜索 -> 行号定位 -> 切片读取”三步法
- **反模式（极烧 Token）**：让 Agent 一上来 `cat` 整个 1,500 行的 `GameManager.cs` 或把整个目录的文件依次全文读完。
- **正模式（省 70%–90% 读取 Token）**：
  1. **Step 1 定位文件**：先用 `fd` 或路径检索缩小到精确候选文件（自动排除 `Library/`、`Temp/`、`node_modules/`、`dist/`、`*.lock`、`*.meta`、大 JSON/资源表）。
  2. **Step 2 定位行号**：用 `rg -n "SymbolName" <dir>` 或 `ast-grep` 直接拿精确匹配行号与上下文（例如 `rg -n -C 3`）。
  3. **Step 3 切片读取**：对超过 **250–300 行** 的文件，**禁止一次性全文盲读**——只按行范围读取目标函数/类及前 30 行 import/字段定义（如 `StartLine=120, EndLine=220`）；只有当局部上下文不足以判断副作用时，再精确扩展相邻区间。

### 规则 2：严禁“重复空转”与“盲目重试循环”
- **禁止重复读取**：已在当前会话中读过的文件片段和目录树，除非已被修改，不得隔几轮又重新 `Get-ChildItem` / 全文再读一遍。
- **合并只读探测**：能在单轮并行发出的 3–5 次只读搜索/读取调用，尽量一次并行完成，避免“一问一答跑 10 个来回”（每一轮来回都会把整段历史对话重新计费一次输入 Token！）。
- **两错熔断原则**：同一条编译/测试报错连续尝试修复 **2 次仍报完全相同的错误** 时，必须强制停下来重新检查前置假设、查文档或请求人类指示，严禁进入“改一行 -> 跑一遍全量构建 -> 吐 500 行报错 -> 再盲改”的吞金黑洞。
- **裁剪命令输出噪声**：跑构建、测试或日志查询时，只提取失败摘要与最后 50–80 行错误栈（如 PowerShell `| Select-Object -Last 60` 或 `pytest -q --tb=short`），**严禁把几千行成功日志或进度条原样倾倒进上下文**！

### 规则 3：常驻规则瘦身 + 渐进式披露（Progressive Disclosure）
- **算一笔账**：如果你的常驻 `AGENTS.md` + 全局挂载的 10 个 MCP Schema 一共占 25,000 Token，一场 20 轮的对话仅系统前缀就要重复消耗近 50 万输入 Token（未命中缓存时更是天文数字）！
- **治理红线**：
  - 全局 `AGENTS.md` ≤ 3 KB，项目根 `AGENTS.md` ≤ 8 KB（只留 P0/P1 核心事实与命令）；
  - P2 建议、长文档、低频 SOP 全部下沉到 `.agents/skills/<name>/SKILL.md`（常驻仅占 ~50 Token 简介，命中时按需加载）；
  - 项目无关的 MCP Server 全部关闭，保持活跃 MCP ≤ 3 个。

### 规则 4：善用 Prompt Prefix Cache（提示词前缀缓存红利）
- **底层机制（Codex / DeepSeek / Gemini 均支持）**：服务端对**完全相同的前缀 Token** 提供大幅缓存折扣（如 DeepSeek 缓存命中成本可降至未命中的 1/10 左右，OpenAI/Gemini 亦有显著 Prefix Caching 优惠与首字延迟加速）。
- **如何保住缓存命中率**：
  - **不要在每轮动态修改系统规则或频繁开关工具/MCP**（修改前缀任意一个字节都会导致整条 Prefix Cache 失效重算）；
  - **把动态变化的提示内容放在消息末尾**，把静态背景、项目宪法、参考规范稳定放在前部；
  - 同一相关任务链尽量在同会话中推进，但跨越到完全不同功能模块时及时切换干净新会话。

### 规则 5：重型探索放进子代理（Context Isolation）
- **为什么极省主上下文 Token**：假设你要搞清“战斗技能伤害计算链涉及哪 12 个文件”。如果主代理亲自搜索+读取 12 个文件，这 30,000 Token 的原始探索废料会永久留在主会话里，后面每改一行代码都要带着它们反复计费。
- **正确做法**：派一个轻量/快速模型（如 Gemini Helium / Flash）的只读 **Research Subagent** 去把 12 个文件翻透，最后只向主代理返回一份 **500 Token 的“关键文件 + 行号 + 调用链结论”**！主代理干净又省钱。

### 规则 6：按难度分层路由模型与思考档位（Model & Effort Routing）
不要拿最贵的旗舰最高思考档位（如 `Gemini Neon xhigh` / 顶配推理模型）去干“改变量名、补 boilerplate、查文件在哪”的杂活：

| 任务类型 | 推荐档位策略 | 代表组合 |
| :--- | :--- | :--- |
| **架构规划、疑难并发/渲染 Bug、复杂重构审查** | 高推理主力模型（High / XHigh） | Gemini Neon (High/XHigh) / Codex 旗舰高推理 / DeepSeek 深度思考 |
| **常规功能开发与多文件实现** | **规划-执行双模协同** 或 中档均衡模型 | Antigravity **Orchestrator**（Neon 规划 + Helium/Hydrogen 执行）/ Codex 中档 / DeepSeek 主力 |
| **批量样板代码、简单单测、文档整理、初步搜索** | 快速低成本模型（Low / Medium） | Gemini Helium / Hydrogen / Codex 轻量档 / DeepSeek 常规档 |

---

## 2. 主动会话生命周期管理（黄金压缩节点）

| 时机 | 动作 | 省 Token 效果 |
| :--- | :--- | :--- |
| 探索完代码、已确认实现计划 | 立刻执行 `/compact`（保留计划与关键文件行号） | 清理探索期 60%+ 冗余读文件记录 |
| 跑完一个大型报错排查并已修复 | 立刻 `/compact` 丢弃长报错栈 | 避免几千行堆栈在后续每轮重复计费 |
| 切换到下一个独立需求/Ticket | 开新会话（`/clear` / `/new`） | 重置上下文至最小基线，零历史包袱 |
| 发现 AI 搜索跑偏方向 | 立刻按 `Esc` 打断，别等它把 20 个无关文件全读完再纠偏 | 当场止损 |

---

## 3. 可直接复制的“省 Token 提示规则模块”

已整理为开箱即用的纯 Markdown 片段，直接复制粘贴进你的 `~/.agents/AGENTS.md` 或项目 `AGENTS.md` 即可生效：
- 👉 **[assets/token_discipline_rules.md](./assets/token_discipline_rules.md)**

---

## 4. 权威参考与证据来源

- Anthropic Engineering — *Effective Context Engineering for AI Agents*（渐进披露、Compaction 与 Sub-agent 上下文隔离）：[https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- Google Antigravity Docs — *Choose a Model & Orchestrator*（规划-执行分工降 Token 消耗）与 *Context & `/compact`*：[https://antigravity.google/docs/models](https://antigravity.google/docs/models) / [https://antigravity.google/docs/cli/best-practices](https://antigravity.google/docs/cli/best-practices)
- DeepSeek API Docs — *Context Caching on Disk*（前缀缓存命中机制与前缀稳定性原则）：[https://api-docs.deepseek.com/guides/kv_cache](https://api-docs.deepseek.com/guides/kv_cache)

---

下一章：[e.4 多 Agent 指挥与协作方案（含原方案与链接）](./e4_multi_agent_orchestration.md) | 返回：[前沿框架目录](./README.md)
