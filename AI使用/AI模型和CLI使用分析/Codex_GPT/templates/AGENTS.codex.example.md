# Project AGENTS.md（Codex CLI 适配样例）
<!-- 放置路径：<repo-root>/AGENTS.md（全仓库层级合并总预算 32 KiB，本文件请控制在 8 KiB 内） -->
<!-- 提示：本文件与 DeepSeek Harness / Antigravity 完全兼容，维护一份即可三端复用！ -->

## 1. 项目技术栈与目录事实
- **项目类型与精确版本**：`<Unity 6000.0.x LTS URP / Next.js 15 + TypeScript 5 + Prisma 6>`
- **核心代码目录**：`<Assets/Scripts/ 或 src/>`
- **测试目录**：`<Assets/Tests/ 或 tests/>`
- **设计规格（唯一需求真相）**：`docs/specs/`
- **严禁扫描目录**：`Library/`、`Temp/`、`Obj/`、`Builds/`、`node_modules/`、`.next/`、`dist/`、`coverage/`

## 2. 权威构建与机械验收命令（Windows PowerShell）
- **静态/红线预检**：`powershell -ExecutionPolicy Bypass -File ./scripts/<unity_precheck.ps1 或 web_gate_check.ps1>`
- **单元测试**：`<精确命令>`
- **构建校验**：`<精确命令>`

## 3. [P0] 项目宪法红线（违背即判任务失败）
1. **先查后改，零幻觉**：未读取真实文件或核对版本文档前不得臆测 API 与符号；不确定处标 `[待确认]` 并停下询问。
2. **领域安全红线**：
   - *(Unity)* 严禁破坏 `.meta`/GUID、严禁热路径 GC Alloc、严禁非主线程调 Unity API、严禁未保护改名序列化字段、严禁运行时泄漏 `UnityEditor`。
   - *(Web)* 严禁绕过服务端鉴权/入参校验、严禁篡改历史 DB Migration、严禁硬编码密钥、严禁 `as any`/`@ts-ignore`。
3. **测试诚实**：未提供真实验证命令输出与退出码前严禁宣称完工；严禁删除/跳过测试或放宽断言凑绿灯。

## 4. [P1] 省 Token 与 Codex 协作纪律
- 优先使用 `rg -n` / `fd` / `ast-grep` 定位精确行号，再分段切片读取；禁止无脑通读 >300 行大文件。
- 涉及大范围多目录只读调研时，优先使用 `spawn_agent` 隔离探索上下文，仅向主会话回传 `file:line` 结论摘要。
- 同一报错连续 2 次同因失败即熔断停止盲试，回溯根因或升级人工。

## 5. [P2] 项目按需技能索引（`.agents/skills/`）
- 专项验收流程：`.agents/skills/qa-gate/SKILL.md`
- 需求与 Spec 评审：`.agents/skills/spec-review/SKILL.md`
