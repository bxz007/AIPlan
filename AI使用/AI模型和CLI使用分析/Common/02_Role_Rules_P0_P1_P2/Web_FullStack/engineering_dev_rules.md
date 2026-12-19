# Web 全栈开发 — 程序开发视角 AI 使用规则（P0 / P1 / P2）

> 适用角色：前端工程师、后端工程师、全栈工程师、技术负责人。
> 核心目标：**严守 Web 安全与数据完整性红线，保证端到端强类型契约一致，防止 AI 制造“看似能跑实则满是漏洞、脏迁移与隐性性能坑”的技术债。**

---

## 一、P0 宪法规则（零容忍红线）

| 编号 | 规则名称 | 刚性约束条款 | 背后痛点与工程证据 |
| :--- | :--- | :--- | :--- |
| **WE-P0-1** | **服务端权威校验与鉴权红线（Never Trust Client）** | 所有写接口与敏感读接口**必须在服务端独立执行身份认证（AuthN）、资源归属/角色鉴权（AuthZ）与运行时入参校验（如 Zod / Pydantic / Bean Validation）**；严禁仅依赖前端隐藏按钮、客户端传入的 `userId`/`role`/`price` 字段或前端表单校验。 | AI 写全栈 demo 时极易把 `userId` 从 `req.body` 直接拿来查改数据库，导致灾难性水平越权（IDOR）。 |
| **WE-P0-2** | **零注入、零 XSS、零硬编码密钥红线** | 1) 数据库查询**必须参数化/使用安全 ORM 绑定**，严禁字符串拼接 SQL；2) 严禁未消毒使用 `dangerouslySetInnerHTML`/`v-html`/`innerHTML`；3) 严禁在源码、前端环境变量（`NEXT_PUBLIC_*`/`VITE_*`）或日志中硬编码/泄漏私钥、API Key、JWT Secret、数据库密码。 | LLM 偶尔为图省事拼原生 SQL 或把服务端环境变量错放到 `NEXT_PUBLIC_` 导致私钥暴露在浏览器 bundle 中。 |
| **WE-P0-3** | **数据库迁移安全红线（严禁篡改历史与毁灭性操作）** | **严禁直接修改已提交/已应用的旧 Migration 文件**；严禁在未获人工明确书面批准前生成 `DROP TABLE`、`DROP COLUMN`、`TRUNCATE` 或清空数据脚本；破坏性字段变更须遵循 **Expand-and-Contract（先增新字段双写/迁移，下版本再删旧字段）**。 | 篡改历史迁移文件会导致团队其他成员与生产环境迁移历史校验失败（Checksum Mismatch），甚至清空线上表数据。 |
| **WE-P0-4** | **端到端类型单一真相源（禁止 `any` 掩盖错误）** | 前后端接口、数据库模型与表单校验应共享或自动生成单一类型源（Prisma/Drizzle + Zod / OpenAPI / tRPC）；**严禁使用 `as any`、`@ts-ignore`、`@ts-expect-error`（无充分注释）、`eslint-disable` 或空 `catch {}` 来强行消除报错**。 | AI 在类型推导卡壳时最常见的偷懒行为就是加 `as any` 或 `@ts-ignore`，把编译期可发现的 Bug 拖到线上白屏。 |
| **WE-P0-5** | **版本事实核对（严禁幻觉 API 与错代写法）** | 引入或修改框架核心特性（如 Next.js App Router vs Pages Router、React 19 Actions、Tailwind v4 vs v3、Prisma/SQLAlchemy 版本 API）前，**必须先读 `package.json` / `pyproject.toml` 并通过 `Context7` MCP 或官方文档核对当前主版本语法**，严禁混用过期写法。 | Web 框架大版本迭代极快，模型混写不同版本的配置与 Hook 是头号返工源。 |
| **WE-P0-6** | **机械验证通过前严禁宣称完工** | 改动完成后必须运行项目真实 `typecheck`、`lint`、`unit/integration tests` 与 `build`（如 `web_gate_check.ps1`），**严禁删除/跳过既有测试或造假通过**。 | 保障最基本的代码可编译与回归防线。 |

---

## 二、P1 常规规则（默认作业标准）

| 编号 | 规则名称 | 执行规范 |
| :--- | :--- | :--- |
| **WE-P1-1** | **严格分层与关注点分离** | 后端遵守 `Route/Controller（入参解析与响应） -> Service（业务逻辑） -> Repository/DB（数据访问）` 分层；前端将 UI 展示组件、数据获取/状态管理、纯业务格式化函数分离，杜绝千行巨型组件。 |
| **WE-P1-2** | **服务端/客户端边界与 Hydration 一致性** | 使用 SSR/RSC 框架（Next.js/Nuxt 等）时，明确标注 `"use client"` 最小边界，禁止在服务端组件引用 `window`/`document`，禁止在首屏渲染直接依赖非确定性值（`Date.now()`/`Math.random()`）引发 Hydration Mismatch。 |
| **WE-P1-3** | **消除 N+1 查询与无界列表拉取** | 任何列表接口**必须强制分页上限（如 `limit <= 100`）**；关联数据查询须用 `JOIN`/批量 `IN`/DataLoader，严禁在循环内逐条查库或调用外部 HTTP。 |
| **WE-P1-4** | **明确错误处理与结构化日志** | 统一返回规范化的错误响应结构（含 `code`、`message`、`requestId`），**生产环境严禁把内部堆栈、SQL 报错原样吐给前端**；外部 API 调用必须配置超时（Timeout）与合理重试退避。 |
| **WE-P1-5** | **敏感写操作事务化与幂等保护** | 涉及多表更新、扣款、库存扣减等操作必须包裹在数据库事务（Transaction）中，并使用条件更新/悲观或乐观锁防止并发超卖或双写。 |
| **WE-P1-6** | **最小依赖引入原则** | 禁止为了一个小工具函数随意 `npm install` 未知/重型第三方包；若确需新依赖，必须先说明理由、检查包体体积与维护活跃度，并经人工确认安装（L2 审批）。 |
| **WE-P1-7** | **最小改动面与精确搜索** | 优先使用 `rg`/`fd`/`ast-grep` 定位目标模块，严禁扫描 `node_modules/`、`.next/`、`dist/`、`coverage/`；不顺手重排无关代码格式。 |

---

## 三、P2 建议规则（进阶提质，建议封装为 Skill）

- **WE-P2-1（性能与 Core Web Vitals 意识）**：大型第三方库（图表、富文本、地图）使用动态导入（Dynamic Import / Code Splitting）；图片统一声明宽高防 CLS 抖动；高频输入（搜索框）加 Debounce 与请求取消（`AbortController`）防竞态覆写。
- **WE-P2-2（限流与防刷护栏）**：登录、短信/邮件验证码、搜索、AI 调用与注册等公开接口，默认配置 Rate Limiting 与防滥用策略。
- **WE-P2-3（可逆发布与种子数据）**：为新模块配套幂等的本地开发 Seed 脚本，确保新成员或测试环境一键拉起完整可演示数据。

---

下一章：[Web 全栈品质验收视角规则](./qa_acceptance_rules.md) | 可直接复制资产：[Web 宪法片段](./templates/AGENTS.web.snippet.md) / [PowerShell 验收脚本](./templates/web_gate_check.ps1)
