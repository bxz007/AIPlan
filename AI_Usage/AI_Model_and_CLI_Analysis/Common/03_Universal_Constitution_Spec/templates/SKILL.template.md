---
name: example-workflow-skill
description: >-
  当用户要求执行【具体触发场景，例如：Unity 战斗技能配置验收 / Web API 接口变更与回归验证】时使用本 Skill。
  用清晰、具体的第三人称描述触发条件，帮助 Codex、DeepSeek Harness 和 Antigravity 准确按需激活。
---

# <Skill 名称：例如 Unity Prefab 与脚本变更验收 SOP>

<!-- 放置路径：<repo>/.agents/skills/<skill-name>/SKILL.md -->
<!-- 渐进披露原则：本文件聚焦步骤与检查门禁，超过 200 行的长规范或对照表放到同目录 references/ 下按需读取 -->

## 适用范围与前置检查
1. 确认本次变更涉及的目标文件与对应 Spec 文档路径（示例引用写法：`[验收规范详情](./references/checklist.md)`，按需将长规范放入同目录 `references/`）。
2. 检查工作区 Git 状态，明确基准提交。

## 标准执行步骤
1. **精准定位**：先使用 `rg` / `fd` 定位关联模块，不要整目录通读。
2. **核心执行**：按约定修改或运行封装脚本（例如 `powershell -ExecutionPolicy Bypass -File ./scripts/verify.ps1`）。
3. **机械验收**：
   - 运行编译/静态检查，确认 0 Error、0 新增 Warning；
   - 运行目标单元测试，截取真实退出码与通过条数；
   - 核对是否存在未清理调试代码、遗留 `TODO` 或无关文件改动。

## 输出与完成判据（Definition of Done）
只有满足以下全部条件时才能宣告任务完成：
- [ ] 所有验收命令退出码为 `0`；
- [ ] 已附上真实命令输出摘要与变更文件列表；
- [ ] 若发现无法自动修复的阻塞项，已明确列出复现路径与建议人工操作。
