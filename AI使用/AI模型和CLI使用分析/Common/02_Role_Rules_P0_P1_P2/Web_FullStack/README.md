# Web 全栈开发：三角色 AI 协作深度规则手册

> **为什么 Web 全栈项目用 AI 容易出现“界面好看、底层漏风”？**
> 现代 Web 全栈（如 React/Next.js/Vue + TypeScript + Node/Python/Go API + PostgreSQL/Prisma）虽然全文本友好、AI 写得飞快，但极易产生四类隐蔽事故：
> 1. **前端做了校验、后端裸奔**：AI 把权限判断或表单验证写在前端组件里，服务端接口却未做鉴权与 Schema 校验（越权/IDOR 漏洞）。
> 2. **数据库迁移酿成线上事故**：AI 直接改写历史 Migration 文件、或在生产大表上直接 `DROP COLUMN`/锁表变更。
> 3. **前后端类型与契约分裂**：后端改了字段名、前端用 `as any` 糊弄过去，编译绿灯、线上白屏。
> 4. **Mock 验收自欺欺人**：只跑了全 Mock 单测没进真实浏览器验收，结果 Hydration 报错、CORS 失败或移动端布局崩坏。

本目录按**产品/策划设计、全栈程序开发、品质验收**三大角色，给出严格分级的 P0/P1/P2 规则与可直接使用的宪法/PowerShell 验收资产。

---

## 本目录文档与资产索引

| 文件 | 角色 / 用途 | 核心覆盖点 |
| :--- | :--- | :--- |
| [planning_design_rules.md](./planning_design_rules.md) | **策划/产品设计视角** | 全状态交互（Loading/Empty/Error/403）、角色权限矩阵、API 契约与合规前置、Non-Goals 约束 |
| [engineering_dev_rules.md](./engineering_dev_rules.md) | **程序开发视角**（前端 + 后端 + DB） | 服务端权威安全红线（OWASP）、DB 迁移不可逆保护、端到端类型 SSOT、严禁 `any`/吞错、N+1 与渲染边界 |
| [qa_acceptance_rules.md](./qa_acceptance_rules.md) | **品质验收视角**（QA / 契约 / E2E / 安全） | Typecheck+Lint+单测+Playwright 真实浏览器验收、Console/Network 0 报错、边界状态码与安全/性能门禁 |
| [templates/AGENTS.web.snippet.md](./templates/AGENTS.web.snippet.md) | **可直接粘贴的 Web 全栈宪法模板** | 精炼 P0/P1 铁律 + 目录边界 + PowerShell 验证命令 |
| [templates/web_gate_check.ps1](./templates/web_gate_check.ps1) | **Windows PowerShell 机械验收脚本** | 一键串联 Typecheck / Lint / Test + 扫描硬编码密钥、`@ts-ignore`、未完成 `TODO` |

---

返回：[三角色规则总览](../README.md) | 对比阅读：[纯 Unity 游戏开发规则](../Unity_GameDev/README.md)
