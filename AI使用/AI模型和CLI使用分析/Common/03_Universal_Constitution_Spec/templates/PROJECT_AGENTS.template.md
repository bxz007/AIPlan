# Project Agent Constitution（项目级宪法模板）
<!-- 建议放置路径：<repo-root>/AGENTS.md（提交到 Git 与团队共享） -->
<!-- 体积控制：建议 ≤ 180 行（~8 KB），远低于 Antigravity 24 KB 和 Codex 32 KiB 截断上限 -->
<!-- 复杂多步流程与长文档请放入 .agents/skills/<name>/SKILL.md，不要塞进本文件！ -->

## 1. 项目概览与技术栈事实（禁止猜测版本）
- **项目类型**：`<例如：Unity 6 (6000.0.x) URP 3D 动作游戏 / Next.js 15 + TypeScript + Prisma Web 全栈>`
- **核心语言与运行时**：`<例如：C# 9 (.NET Standard 2.1) / Node.js 22 + pnpm 10 + TypeScript 5.x>`
- **目录地图（仅关键路径）**：
  - `<src/ 或 Assets/Scripts/Core/>`：核心框架（修改需极度谨慎）
  - `<src/features/ 或 Assets/Scripts/Gameplay/>`：业务/玩法模块
  - `<tests/ 或 Assets/Tests/>`：自动化测试
  - `<docs/specs/>`：需求与策划 Spec（唯一设计真相源）

## 2. 权威构建、检查与测试命令（Verification Commands）
<!-- 让 Agent 直接知道机械化验收入口，禁止瞎猜命令 -->
- **静态检查 / Lint**：`<例如：pnpm run lint && pnpm run typecheck>`
- **单元测试**：`<例如：pnpm test -- --run / Unity -batchmode -runTests -testPlatform EditMode ...>`
- **构建校验**：`<例如：pnpm run build / dotnet build Assembly-CSharp.csproj>`

## 3. [P0] 项目级零容忍宪法规则（可直接从 Common/02_Role_Rules 挑选粘贴）
1. **Spec 先行**：未核对 `<docs/specs/>` 中对应设计规格前，禁止自行脑补业务规则、数值公式或接口字段。
2. **禁止破坏高危资产**：`<例如：严禁直接文本编辑 .unity/.prefab 或手动修改 .meta GUID / 严禁直接修改已落地的生产 Migration 文件>`。
3. **验证闭环**：任何代码改动在未通过第 2 节对应的检查与测试前，不得宣称完成；禁止通过删减断言或跳过测试换取绿灯。
4. **隔离禁区**：严禁改动 `<legacy/ 或 ThirdParty/ 或 Plugins/>` 目录下的第三方与冻结模块。

## 4. [P1] 项目日常约定（架构、风格、命名）
- **架构分层**：`<例如：UI 层禁止直接访问数据库/网络底层，必须经 Service/Controller；Unity View 层禁止直接修改纯数据 Model>`
- **错误处理**：`<例如：统一使用 Result<T> 或全局 ErrorBoundary，禁止空 catch 块吞掉异常>`
- **提交与变更粒度**：单次任务只解决一个清晰目标；附带受影响测试与必要的 Spec 同步更新。

## 5. [P2] 按需加载的专项 Skills 索引
<!-- 引导 Agent 遇到特定场景主动启用对应 Skill，而不是把规则全塞在这里 -->
- 策划/需求评审与拆解：见 `.agents/skills/spec-review/SKILL.md`
- 专项验收与回归检查：见 `.agents/skills/qa-verification/SKILL.md`
- 领域专项手册（Unity 性能剖析 / Web 数据库迁移等）：见 `.agents/skills/<domain-skill>/SKILL.md`
