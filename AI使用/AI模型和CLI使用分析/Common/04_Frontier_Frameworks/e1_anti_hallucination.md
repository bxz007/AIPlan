# e.1 如何系统性减少 AI 幻觉（工程防线与权威证据）

> 对应需求：`1.e.1`。
> **核心真相**：指望靠一句“请不要产生幻觉、务必保证 100% 准确”来消除幻觉，几乎毫无作用。工程界降低幻觉的核心思路是**改变信息供给结构（Grounding）与强制引入外部确定性校验（Verification）**。

---

## 1. 研发场景中 AI 幻觉的 4 类根因

| 幻觉类型 | 典型症状（Unity / Web 真实踩坑） | 底层根因 |
| :--- | :--- | :--- |
| **1. 版本与 API 幻觉** | 在 Unity 6 项目里写 Unity 2019 废弃方法；在 Next.js 15/Tailwind v4 中编造不存在的配置字段或参数名 | 训练语料跨越多代版本，参数记忆混淆且模型不敢承认“我不知道最新签名” |
| **2. 仓库事实幻觉** | 未打开文件就断言 `PlayerController.cs` 里有 `TakeDamage()` 方法，或虚构不存在的字段名与配置路径 | 凭文件名/经验外推，跳过了“先查后说”的工具接地步骤 |
| **3. 需求补全幻觉（讨好型脑补）** | 策划案没写冷却刷新规则、PRD 没写越权返回码，AI 自己默默拍板了一套“合理逻辑” | 模型被训练成“尽可能给出完整顺滑的回答”，遇到模糊处倾向猜测而非提问 |
| **4. 上下文腐化幻觉（Context Rot）** | 长对话聊到第 30 轮后，AI 突然忘记开头的 P0 规则、把之前已改过的旧文件路径当现行代码引用 | 上下文窗口堆满海量旧日志与试错噪音，有效信号被稀释（注意力衰减） |

---

## 2. 六层防幻觉工程防线（从高 ROI 到进阶）

### 防线一：强制“先查后说”与工具接地（Grounding-First）
- **规则落地**：在全局 `AGENTS.md` 写入 P0 铁律——**任何关于代码库符号、配置字段或文件结构的陈述，必须在先调用检索/读取工具拿到原文后才能输出**；回答时附带 `文件路径:行号` 锚点。
- **为什么有效**：把任务从“参数记忆回忆（高幻觉）”降维为“上下文阅读理解（极低幻觉）”。

### 防线二：用实时官方文档 MCP 锁死外部版本真相
- **工具落地**：挂载 **`Context7` MCP**（`@upstash/context7-mcp`），并在宪法规则中规定：“调用第三方框架/引擎近期新特性或不确定签名时，必须先查 `package.json` / `Packages/manifest.json` 版本号，再检索对应版本官方文档，禁止靠记忆盲写。”
- **Unity / Web 实战**：在项目 `AGENTS.md` 顶部用 5 行静态写死精确主版本号（如 `Unity 6000.0.x URP` / `Next.js 15 App Router + Prisma 6`），单这一项就能消灭一半版本幻觉。

### 防线三：Spec-Driven Development（SDD，需求意图左移）
- **核心理念**：模糊的 Prompt 是幻觉温床。在写代码前，先产出一份落盘在仓库里的 `spec.md`（目标、Non-Goals、接口/配表 Schema、边界状态机、可量化验收条件），并显式要求 AI **遇到缺失信息必须标 `[待确认]` 并停下来提问**（如 Antigravity `/plan` + `/grill-me` 流程，或 GitHub `spec-kit` 流程）。
- **证据**：GitHub Spec Kit 与 Thoughtworks/Martin Fowler 关于 SDD 的工程总结一致指出，将非正式口头描述转为版本化结构规格后，Agent 偏离架构假设与凭空造接口的比例大幅下降。

### 防线四：对抗“上下文腐化（Context Rot）”——主动隔离与压缩
- **权威证据**：Anthropic 在 *Effective Context Engineering for AI Agents* 中明确指出，随着上下文 Token 堆叠，LLM 的检索精准度与指令遵循率会呈现非单调退化（Context Rot），且早期失败尝试会像“锚定污染”一样持续误导后续推理。
- **实战动作**：
  1. **阶段边界主动压缩**：每完成一个清晰里程碑（如调研完准备编码、修完一个大 Bug），立即执行 `/compact`（保留关键结论与文件路径，丢弃过程探索噪音）。
  2. **一任务一干净会话**：不相关的两个需求绝不在同一个长会话里连续做；思路走偏 2 轮以上直接 `/rewind` 或新开会话，不要在脏上下文里反复争辩。
  3. **把海量搜索关进只读子代理**：让 Research Subagent 去翻几十个文件，只把精炼后的事实摘要带回主窗口。

### 防线五：确定性外部校验器（把“真假判断”交给编译器而不是 LLM）
- **核心思路**：不要问 LLM“这段代码有没有写错 API？”，直接让它跑 `dotnet build` / `tsc --noEmit` / `pytest` / Unity Batchmode 编译。编译器、类型检查器、Schema 校验器（Zod/JSON Schema）和单元测试是**零幻觉的绝对真相仲裁者**。

### 防线六：跨上下文独立核查（Generator-Verifier 分离）
- **核心原理**：同一个模型在自己刚写完的上下文里做自我检查时，存在极强的确认偏误（Confirmation Bias）。
- **最佳实践**：高风险修改（核心战斗公式、鉴权中间件、DB 迁移）完成后，新开一个**零历史偏见的只读 Verifier 会话/子代理**，只喂给它 `Spec + git diff + 测试输出`，命令它扮演苛刻审计员专门寻找“与 Spec 不符、未验证假设和边界漏洞”。

---

## 3. 可直接复制的防幻觉规则指令片段

```markdown
## 防幻觉强制协议
1. 事实优先：不得引用未在本会话中通过工具实际验证的文件路径、类名、方法签名、配置项或测试结果。
2. 明确承认未知：当信息不足、版本不明确或文档缺失时，必须直说“尚未验证 / 需确认”，严禁编造或猜测补全。
3. 证据锚定：技术结论须附精确来源（`path:line`、真实命令输出或官方文档 URL）。
4. 先查版本：修改框架/引擎相关代码前，先核对 `package.json` / `Packages/manifest.json` 锁定实际版本。
```

---

## 4. 权威参考与证据来源

- Anthropic Engineering — *Effective Context Engineering for AI Agents*（详述 Context Rot、注意力预算与结构化上下文治理）：[https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- GitHub — *Spec Kit (Spec-Driven Development)*：[https://github.com/github/spec-kit](https://github.com/github/spec-kit)
- Context7 MCP（版本精确文档接地）：[https://github.com/upstash/context7](https://github.com/upstash/context7)
- Google Antigravity Docs — *CLI Best Practices*（Explore -> Plan -> Execute 与本地验证闭环）：[https://antigravity.google/docs/cli/best-practices](https://antigravity.google/docs/cli/best-practices)

---

下一章：[e.2 精准提示词、防偷懒与机械化验收闭环](./e2_precision_anti_laziness_qa.md) | 返回：[前沿框架目录](./README.md)
