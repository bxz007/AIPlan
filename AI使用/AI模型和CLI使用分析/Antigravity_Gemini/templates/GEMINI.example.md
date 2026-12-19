# Project GEMINI.md（Antigravity 薄补充层样例）
<!-- 放置路径：<repo-root>/GEMINI.md（仅在需要补充 Antigravity 独有能力时使用！） -->
<!-- 重要原则：所有跨 CLI 通用规则请统一写在同目录 AGENTS.md 中，本文件保持 <= 2 KB，绝不重复粘贴 AGENTS.md 以免浪费 20,000 Token 规则总预算！ -->

## Antigravity 专属协作指引
1. **模型与探索分工**：
   - 涉及跨 3 个以上目录的代码调研，优先派发只读 `research` 子代理完成探索并只带回 `file:line` 结论，保护主会话上下文清洁。
2. **Web UI 验收优先内置浏览器**：
   - 若本仓库为 Web 全栈项目且涉及页面/接口联调，开发完成后优先使用内置 `browser` 子代理打开本地开发端口（如 `localhost:3000`），核实 Console 0 Error 且核心交互路径正常。
3. **复杂改造先规划与纠偏沉淀**：
   - 架构级变动先产出可审阅实施计划再改代码；会话中每次因项目特有坑点被纠正后，提醒用户可使用 `/learn` 将教训沉淀至 `.agents/skills/` 或 `AGENTS.md`。
4. **生命周期门禁说明**：
   - 本项目已在 `.agents/hooks.json` 启用 `PreToolUse` 安全守卫与 `Stop` 机械验收门禁；若 `Stop` 门禁打回继续修复，必须直接解决具体报错根因，严禁绕过检查脚本。
