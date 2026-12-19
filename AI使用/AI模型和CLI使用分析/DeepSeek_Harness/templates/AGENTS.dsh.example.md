# Project AGENTS.md（DeepSeek Harness `dsh` 适配样例）
<!-- 放置路径：<repo-root>/AGENTS.md（由 @deepseek-ai/dsh-agent-instructions 自动发现注入） -->
<!-- 提示：与 Codex CLI / Antigravity 保持单源兼容，不在此处堆叠超过 8 KB 的长文档 -->

## 1. 项目事实与技术栈
- **项目类型与精确版本**：`<Unity 6000.0.x LTS URP / Next.js 15 + TypeScript 5 + Prisma 6>`
- **核心代码与测试路径**：`<Assets/Scripts/ & Assets/Tests/ 或 src/ & tests/>`
- **需求与策划规格目录**：`docs/specs/`
- **严禁扫描噪音目录**：`Library/`、`Temp/`、`Obj/`、`Builds/`、`node_modules/`、`.next/`、`dist/`

## 2. 权威机械验证命令（Windows PowerShell）
- **预检与门禁**：`powershell -ExecutionPolicy Bypass -File ./scripts/<unity_precheck.ps1 或 web_gate_check.ps1>`
- **测试命令**：`<精确测试命令>`
- **构建命令**：`<精确构建命令>`

## 3. [P0] 零容忍宪法红线
1. **反讨好与防幻觉**：发现需求歧义、数值缺失或架构风险必须直说并标 `[待确认]`，严禁顺着错误前提硬写代码或编造未验证 API。
2. **领域硬红线**：
   - *(Unity)* 严禁破损 `.meta`/GUID、严禁热路径 GC Alloc、严禁非主线程调 Unity API、严禁未保护改名序列化字段、严禁运行时泄漏 `UnityEditor`。
   - *(Web)* 严禁绕过服务端鉴权/入参校验、严禁修改已应用 DB Migration、严禁硬编码密钥、严禁新增 `as any`/`@ts-ignore`。
3. **证据驱动验收**：未贴出真实命令输出与退出码前严禁宣称完工；严禁删除或跳过测试用例凑通过。

## 4. [P1] 检索纪律与 Prefix Cache 保鲜原则
- 即使上下文窗口充裕，也必须遵守“先 `rg -n`/`fd` 定位行号，再分段切片读取”纪律，禁止整文件盲读 >300 行大文件，防止 Context Rot 稀释注意力。
- 避免中途无故反复修改插件/工具集导致 DeepSeek Prefix Cache 失效；两轮相同报错未推进时立即熔断停下分析根因。
- 通过 Creator Mode 生成任何本地插件代码时，仅输出源码供人工审阅，严禁未经明确许可自动写入持久化 `cordis.patch.yml`。

## 5. [P2] 项目按需 Skills（由 `dsh-skill-filesystem` 渐进加载）
- 位于 `.agents/skills/`：按需激活专项验收、Spec 评审或跨工具编排流程。
