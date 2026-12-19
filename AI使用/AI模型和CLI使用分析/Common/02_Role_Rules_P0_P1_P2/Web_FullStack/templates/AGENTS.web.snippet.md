# Web 全栈项目 AI 宪法片段（可直接合并进 `<WebProject>/AGENTS.md`）
<!-- 适用于 Codex CLI / DeepSeek Harness (dsh) / Google Antigravity (agy) -->
<!-- 使用前请把尖括号 <...> 替换为项目真实配置 -->

## 1. 技术栈事实（严禁猜测框架版本）
- **前端**：`<例如：Next.js 15 (App Router) + React 19 + TypeScript 5.x + Tailwind CSS v4>`
- **后端 / ORM / 数据库**：`<例如：Node.js 22 + Hono/NestJS/Route Handlers + Prisma + PostgreSQL 16>`
- **包管理器**：`<pnpm / npm / bun>`（严格保持唯一，禁止混用 lockfile）
- **严禁扫描目录**：`node_modules/`、`.next/`、`dist/`、`build/`、`coverage/`、`.turbo/`

## 2. 权威机械验证命令（Windows PowerShell）
- **一键门禁脚本**：`powershell -ExecutionPolicy Bypass -File ./scripts/web_gate_check.ps1`
- **单项命令**：`<pnpm run typecheck>` / `<pnpm run lint>` / `<pnpm test>` / `<pnpm run build>`

## 3. [P0] Web 全栈零容忍宪法规则
1. **服务端权威安全**：所有写接口与敏感读接口必须在服务端独立执行认证（AuthN）、资源归属鉴权（AuthZ）与 Schema 入参校验（Zod/Pydantic）；永不信任前端传入的 `userId`/`role`/`price`。
2. **零注入与零泄密**：数据库查询必须参数化；禁止未消毒的 `dangerouslySetInnerHTML`/`v-html`；禁止硬编码密钥或将私钥暴露给客户端环境变量（`NEXT_PUBLIC_*`/`VITE_*`）。
3. **迁移不可篡改**：严禁修改已应用的历史 DB Migration 文件；未经明确书面批准严禁生成 `DROP/TRUNCATE` 破坏性变更。
4. **类型与测试诚实**：严禁使用 `as any`、`@ts-ignore`、空 `catch {}`、`.skip` 或放宽断言来凑绿灯；未执行真实构建/测试命令并给出真实输出前，严禁宣称完成。
5. **五态与版本核对**：前端交互须覆盖正常/加载/空态/报错/无权限五态；涉及框架新版本 API 必须先查 `package.json` 及 `Context7` 或官方文档。

## 4. [P1] 日常工程规范
- 列表查询必加分页上限，杜绝循环内 N+1 查库；多表核心写操作必加事务保护。
- 优先使用 `rg`/`fd`/`ast-grep` 精确定位，禁止整文件盲读大文件；不经确认不擅自安装新依赖。
- 涉及前端/联调变更，需通过 Playwright MCP 或浏览器验证核心流程，确保 Console 0 Error 且无异常 5xx。
