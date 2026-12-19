# 精准任务下发与防偷懒验收契约模板

> 用法：派发中高复杂度需求给 Codex / DeepSeek Harness / Antigravity 前，复制下方模板并填好对应项，可同时大幅降低幻觉、杜绝偷懒与减少返工。

---

## 一、通用 6 要素任务单模板

```markdown
### 1. 任务目标 (Goal)
<一句话说明要达成的具体业务/工程结果>

### 2. 精确起点与依据 (Grounding)
- 相关 Spec / 设计文档：`@docs/specs/<spec>.md`
- 已知相关入口文件：`@<path/to/file>`
- 现象/报错日志（若是修 Bug）：<粘贴精确报错堆栈>

### 3. 修改范围与非目标 (Scope & Non-Goals)
- 允许修改范围：<精确目录或模块>
- 明确禁止（Non-Goals）：<例如：不要重构无关旧代码、不要新增外部依赖、不要改动数据库既有 Migration>

### 4. 本任务硬约束 (Constraints)
- <例如：遵循项目 AGENTS.md 中全部 P0 红线>
- <例如：纯 Unity 热路径 0 GC / Web 服务端必须做归属鉴权>

### 5. 验收标准 (Definition of Done — 全部满足方可结束)
1. 必须满足的边界场景：<列 3–5 条关键边界，如空值、并发双击、无权限、满上限>
2. 必须真实执行并通过以下验证命令（退出码为 0）：
   - `<命令 1：静态预检 / Lint / Typecheck>`
   - `<命令 2：单元测试 / 集成测试>`
3. 严禁出现 `TODO`/`NotImplementedException`/新增 `.skip`/`@ts-ignore` 或放宽既有断言。

### 6. 交付举证要求 (Evidence Required)
结束前请按以下结构汇报（缺一不可）：
- **变更清单**：每个修改文件及改动原因；
- **真实核验输出**：每条验收命令的真实退出码与关键结果摘要（严禁写“理论上可通过”）；
- **残余风险/待确认项**：未覆盖边界或需人工复核点。
```

---

## 二、纯 Unity 游戏开发填表示例

```markdown
### 1. 任务目标
实现肉鸽战斗中的“连击增伤 Buff（ComboDamageBuff）”，按策划 Spec 计算叠层与超时重置。

### 2. 精确起点与依据
- 策划 Spec：`@docs/specs/combat_combo_buff.md`
- 现有 Buff 基类：`@Assets/Scripts/Gameplay/Combat/BuffBase.cs`
- 现有战斗测试目录：`@Assets/Tests/EditMode/Combat/`

### 3. 修改范围与非目标
- 允许修改：`Assets/Scripts/Gameplay/Combat/`、`Assets/Tests/EditMode/Combat/`
- Non-Goals：本期不做特效/音效表现层，不修改任何 `.unity` 场景或 `.prefab`，不修改 `BuffBase.cs` 已有公开签名。

### 4. 本任务硬约束
- 逻辑写成 Pure C# 可脱离 MonoBehaviour 测；`OnTick(float dt)` 必须 0 GC Alloc（无 LINQ/闭包/字符串拼接）。
- 不允许凭空补全 Spec 未写的叠加公式；如有歧义先标 `[待策划确认]` 并暂停。

### 5. 验收标准 (DoD)
1. 覆盖边界测试：0 层、达到最大层数不溢出、超时清零、同一帧连续触发、目标死亡自动清理。
2. 执行 `powershell -ExecutionPolicy Bypass -File ./scripts/unity_precheck.ps1 -OnlyGitChanged` 返回退出码 0。
3. 执行 EditMode 战斗单测全部通过且无新增跳过/放宽断言。

### 6. 交付举证要求
列出修改文件路径、附上 `unity_precheck.ps1` 与 EditMode 测试真实结果摘要，并确认 `OnTick` 无堆分配。
```

---

## 三、独立 Verifier（防自证清白）审查提示词模板

当开发 Agent 宣称完工后，新开干净会话或派一只读子代理执行以下审查：

```markdown
你是独立品质验收官（只读模式，不要修改代码）。请审查当前工作区相对于基准分支的 `git diff`，对照 Spec `@docs/specs/<spec>.md` 逐项证伪：
1. 是否完整实现了 Spec 的全部要求与异常边界？有无偷懒省略、TODO 占位或未落地分支？
2. 是否违背了项目 `AGENTS.md` 中的任何 P0 宪法规则？
3. 测试改动中是否存在删除/放宽断言、添加 `.skip`/`[Ignore]` 或伪造通过的迹象？
4. 是否存在隐藏的并发、空引用、安全越权或性能退化风险？

输出格式：先给明确结论 `PASS` 或 `FAIL`，若为 `FAIL` 则按严重级别列出精确 `file:line`、问题事实与修复要求。
```
