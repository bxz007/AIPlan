# Web 全栈开发 — 品质验收视角 AI 使用规则（P0 / P1 / P2）

> 适用角色：全栈 QA、测试开发（SDET）、前端/后端 Code Reviewer。
> 核心目标：**杜绝“只跑全 Mock 单测就上线”的伪验收，用“静态检查 + 接口契约集成测试 + 真实浏览器 E2E（Playwright/Chrome DevTools）+ 安全越权核查”构成硬核放行闭环。**

---

## 一、P0 宪法规则（零容忍红线）

| 编号 | 规则名称 | 刚性约束条款 | 机械化验证手段 |
| :--- | :--- | :--- | :--- |
| **WQ-P0-1** | **构建、类型与测试全绿红线** | 交付前必须真实执行 `typecheck`、`lint`、`unit/integration test` 与生产 `build`，**全部退出码必须为 `0`**；任何未附真实命令输出的“已验证”陈述直接拒收。 | 运行 [web_gate_check.ps1](./templates/web_gate_check.ps1) 或项目 CI 等价命令。 |
| **WQ-P0-2** | **独立上下文审查与严禁篡改断言** | 验收必须核查 `git diff` 中测试文件变动，**严禁接受通过删用例、加 `.skip`/`.only`、或把真实接口全 Mock 掉来掩盖集成故障的提交**；优先使用独立 Verifier Agent 审阅 Diff。 | Diff 审计检测 `.skip(` / `test.only` / `@ts-ignore` 新增项。 |
| **WQ-P0-3** | **真实浏览器 0 Console Error & 0 未预期 5xx** | 任何涉及前端页面或前后端联调的改动，必须启动本地服务并用 **Playwright MCP / 浏览器子代理**走完核心用户路径，验证：**浏览器 Console 无未捕获 JS 异常、无 React/Vue Hydration 警告、Network 无未预期 4xx/5xx 报错**。 | Playwright MCP 检查 `console_messages` 与 `network_requests`，并留存关键页面截图/Snapshot 证据。 |
| **WQ-P0-4** | **权限边界与异常状态码实测红线** | 涉及鉴权与写接口的功能，验收用例必须包含**负向安全测试**：未登录请求（预期 401）、跨用户/低权限越权访问他人资源（预期 403/404）、畸形/超长/缺失入参（预期 400/422），绝不能只测管理员账号正常操作。 | 自动化接口集成测试（Supertest / Vitest / Pytest）针对真实测试库跑通负向矩阵。 |
| **WQ-P0-5** | **数据库迁移可重复执行与回滚验证** | 包含 DB Migration 的改动，必须在干净测试库执行“从零迁移 + 增量迁移 + 关键 CRUD 冒烟”，确认无语法错、无约束冲突且存量数据不丢。 | 本地临时库/Docker 测试库跑通 `migrate deploy` / `alembic upgrade head`。 |

---

## 二、P1 常规规则（默认作业标准）

| 编号 | 规则名称 | 执行规范 |
| :--- | :--- | :--- |
| **WQ-P1-1** | **五态与响应式布局全抽检** | 逐一核查 Spec 定义的五态（正常/加载/空态/报错重试/无权限），并在桌面端（如 `1440×900`）与移动端（如 `375×812`）视口下验证无横向溢出、按钮不被遮挡、文案不截断错乱。 |
| **WQ-P1-2** | **竞态与重复提交测试** | 对关键写按钮执行快速连点（Double-Click）及弱网节流测试，确认不会产生重复订单/重复记录；对异步搜索框快速输入切换，确认旧请求晚返回不会覆盖新结果。 |
| **WQ-P1-3** | **依赖与敏感信息 Diff 审计** | 审查 `package.json` / lockfile 是否有非预期新增依赖；全局扫描改动中是否存在意外写入的密钥、测试 Token、调试 `console.log` 或写死的 `localhost` URL。 |
| **WQ-P1-4** | **接口契约向后兼容核查** | 改动已有 API 响应或请求结构时，确认是否破坏既有调用方或前端缓存，必要时验证版本化路由或默认值兜底。 |
| **WQ-P1-5** | **可复现缺陷单结构** | 验收不通过时，输出包含 `严重级别 / 复现 URL 与步骤 / 请求载荷与响应码 / Console 错误原文 / 预期 vs 实际` 的结构化缺陷单直接喂回开发 Agent 修复。 |

---

## 三、P2 建议规则（进阶提质，建议封装为 Skill）

- **WQ-P2-1（Lighthouse / Core Web Vitals 抽检）**：关键公开落地页或大改版后，抽测 LCP / CLS / INP 及首屏 JS Bundle 体积增量，防止引入巨型依赖拖垮首屏。
- **WQ-P2-2（基础无障碍 a11y 自动化扫描）**：在 Playwright 流程中接入 `@axe-core/playwright`，自动捕捉缺失 `aria-label`、对比度不足、表单无绑定 `label` 等问题。
- **WQ-P2-3（视觉回归快照对比）**：核心公共组件库改动后，使用 Playwright `toHaveScreenshot()` 检测意外样式偏移。

---

## 四、Web 全栈验收签核清单

- [ ] `web_gate_check.ps1` 全绿（Typecheck / Lint / Test / 静态反偷懒扫描均通过）。
- [ ] 生产构建（`build`）通过，无隐藏 SSR/打包报错。
- [ ] 真实浏览器核心路径 + 移动端视口通过，Console 0 Error、Network 0 异常 5xx。
- [ ] 负向鉴权（401/403）与非法入参（400/422）实测通过。
- [ ] 如涉 DB 变更，测试库迁移与读写冒烟通过。

---

配套落盘资产：[Web 全栈宪法模板片段](./templates/AGENTS.web.snippet.md) | [Windows PowerShell 验收脚本](./templates/web_gate_check.ps1) | 返回：[Web 全栈首页](./README.md)
