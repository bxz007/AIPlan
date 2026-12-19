# 纯 Unity 游戏开发 — 品质验收视角 AI 使用规则（P0 / P1 / P2）

> 适用角色：游戏 QA、测试开发（SDET）、主程/技术验收负责人。
> 核心目标：**破解 AI “只看代码逻辑就宣称修好了”的幻觉验收，建立“静态预检 + Unity Test Framework 自动化 + 资产完整性扫描 + 帧率/GC/内存指标红线 + 独立 Verifier 隔离审查”的硬核游戏品质门禁。**

---

## 一、P0 宪法规则（零容忍红线）

| 编号 | 规则名称 | 刚性约束条款 | 验收机械化落地方式 |
| :--- | :--- | :--- | :--- |
| **UQ-P0-1** | **零证据不得签字放行（No Evidence, No Pass）** | 任何开发 Agent 宣称“功能已完成 / Bug 已修复”，若未提供**真实可复现的验证证据**（编译 0 Error 日志、EditMode/PlayMode 测试报告 XML/退出码、或针对性的复现前后对比记录），验收环节直接判定为 **REJECTED**。 | 要求输出真实命令退出码与 `TestResults.xml` 摘要（通过数/失败数/跳过数）。 |
| **UQ-P0-2** | **禁止“同上下文自审”与“放宽测试凑绿灯”** | 负责品质验收的 AI **严禁与写码 Agent 共享充满偏见的推理过程**（应新开独立会话或派发独立 Verifier 子代理审查 `git diff`）；严禁通过删除断言、添加 `[Ignore]`、或调松数值误差阈值让失败用例变绿。 | 验收第一步检查 `git diff` 中 `Assets/Tests/` 是否存在异常删减断言或跳过标记。 |
| **UQ-P0-3** | **编译与 Console 零未预期 Error/Exception 红线** | 交付分支在 Unity Editor（目标平台配置下，如 Android/iOS/Standalone）**必须 0 编译错误、0 新增 `NullReferenceException`/`MissingReferenceException`/`AssertionException`**。 | 通过 Unity MCP 读取 Console 日志，或执行 Unity Batchmode `-quit -batchmode` 编译校验。 |
| **UQ-P0-4** | **资产完整性红线（`.meta` 与 Missing Reference）** | 任何 PR/版本交付前，必须验证：**无孤立 `.meta`、无缺失 `.meta`、无重复 GUID、受影响 Prefab/Scene 无 `Missing Script` 或必填序列化引用为空**。 | 先运行 [unity_precheck.ps1](./templates/unity_precheck.ps1) 静态扫描，再配合 Unity Editor Validator 扫 Prefab/Scene。 |
| **UQ-P0-5** | **核心热路径 GC 与帧耗时不退化红线** | 涉及战斗、主城同屏、高频 UI 或渲染改动，验收必须核查性能预算：**热路径无新增每帧 GC Alloc（目标 0 B/frame）、帧耗时不突破目标平台预算（如 60fps ≤ 16.6ms，30fps ≤ 33.3ms，留足渲染余量）**。 | 审阅改动 Diff 中热路径代码 + 运行 PlayMode 性能测试（`com.unity.test-framework.performance`）或 Profiler 采样对比。 |
| **UQ-P0-6** | **Spec 边界用例 100% 映射核对** | 验收必须回到策划 Spec（[planning_design_rules.md](./planning_design_rules.md)），**逐条对照所有异常分支与边界条件**（如 0 值、溢出、重复点击、技能打断、背包满、中途切场景/退出），严禁只测 Happy Path 就放行。 | 产出 `Spec 条目 ↔ 自动化用例/人工用例` 追踪矩阵，缺失项直接阻断。 |

---

## 二、P1 常规规则（默认作业标准）

| 编号 | 规则名称 | 执行规范 |
| :--- | :--- | :--- |
| **UQ-P1-1** | **测试金字塔分层执行（EditMode 优先，PlayMode 补关键链路）** | 纯 C# 规则/数值/状态机逻辑优先由 **EditMode Tests** 毫秒级全覆盖；涉及协程/物理/UI 交互/场景加载的核心链路使用 **PlayMode Tests** 验证，避免全部堆成脆弱慢速 PlayMode 测试。 |
| **UQ-P1-2** | **内存泄漏与场景切换往返测试** | 涉及 Addressables、动态加载 UI、粒子特效或对象池的功能，验收标准必须包含“**重复进出战斗/开关界面 10–20 次后，常驻内存、托管堆、纹理/Mesh 数量与引用计数回到基线**”。 |
| **UQ-P1-3** | **多分辨率、安全区（Safe Area）与本地化验收** | 涉及 UI 改动时，至少核查 3 种屏幕比例（如 16:9 标准屏、20:9 刘海全面屏、4:3 平板屏）与极限长文本/超大数字（`999,999,999`），确保无遮挡、无穿帮、无折行错位。 |
| **UQ-P1-4** | **存档兼容性与版本升级回归** | 任何涉及玩家本地存档或配置表结构变更的改动，必须用**上一版本的真实旧存档**执行加载测试，验证反序列化不崩溃且默认值正确迁移。 |
| **UQ-P1-5** | **网络异常与中断恢复（联机/弱网项目）** | 涉及客户端-服务端交互的功能，必须验证：弱网延迟（双击防重发）、断线重连状态同步、切后台 30 秒切回时间补偿、服务端返回错误码时的客户端兜底表现。 |
| **UQ-P1-6** | **缺陷报告标准化（可直接喂回给开发 Agent 修复）** | AI 辅助整理或输出的缺陷单必须包含：`严重度(S0-S3)`、`最小复现步骤`、`预期 vs 实际结果`、`精确堆栈/日志片段`、`涉及文件/Asset 路径`、`首次出现 Commit`——杜绝模糊描述。 |

---

## 三、P2 建议规则（进阶质控自动化，建议封装为 Skill）

- **UQ-P2-1（Windows PowerShell Batchmode 自动跑测流水线）**：利用 Unity 命令行参数在本地或 CI 无头运行 EditMode / PlayMode 测试，并解析 NUnit XML 报告自动判定通过率：
  ```powershell
  # 示例：Windows PowerShell 下通过 Unity Batchmode 执行 EditMode 自动化测试
  $unityExe = "C:\Program Files\Unity\Hub\Editor\6000.0.x\Editor\Unity.exe"
  $projectPath = "E:\Projects\MyUnityGame"
  $resultXml = Join-Path $projectPath "Logs\editmode-results.xml"
  $logFile = Join-Path $projectPath "Logs\editmode-run.log"

  & $unityExe -batchmode -nographics -projectPath $projectPath `
      -runTests -testPlatform EditMode `
      -testResults $resultXml -logFile $logFile
  $exitCode = $LASTEXITCODE
  Write-Output "Unity Test ExitCode: $exitCode"
  if (Test-Path $resultXml) {
      [xml]$xml = Get-Content $resultXml
      $run = $xml.'test-run'
      Write-Output "Total=$($run.total) Passed=$($run.passed) Failed=$($run.failed) Skipped=$($run.skipped)"
  }
  if ($exitCode -ne 0) { exit $exitCode }
  ```
- **UQ-P2-2（真机/目标包体构建烟雾验证）**：不要只在 Editor 里验收完毕就结束，定期（至少每里程碑）用 IL2CPP 构建目标平台包体，验证无代码裁剪（Stripping）丢失反射类、无 Shader 变体缺失粉屏（Pink Shader）。
- **UQ-P2-3（AI 生成边界 Fuzz 用例）**：让 QA Agent 针对数值公式或输入解析器自动生成等价类 + 边界值 + 随机异常组合测试用例（如 `NaN`、`Infinity`、`int.MaxValue`、空列表、重复 ID），专门抓人工容易漏掉的崩溃点。
- **UQ-P2-4（回归影响面自动分析）**：在验收大型改动前，让独立 Verifier Agent 根据 `git diff` 与 `rg` 调用链反推“受本次改动间接波及的 3–5 个关联玩法模块”，输出给人工 QA 做重点回归抽测。

---

## 四、Unity 交付验收签核清单（可直接贴入 PR 或 Stop Gate）

- [ ] **静态预检通过**：`unity_precheck.ps1` 返回 0 个 P0 错误（`.meta` 完整、无 `UnityEditor` 泄漏、无未保护序列化字段改名）。
- [ ] **编译与测试绿灯**：Unity Console 0 Error，受影响模块 EditMode/PlayMode 测试全部通过且无删减断言。
- [ ] **Spec 与边界闭环**：策划 Spec 全部验收项及异常分支已逐一核验。
- [ ] **性能与内存底线**：热路径无新增 GC Alloc，资源加载/释放成对，无显著帧率/内存退化。
- [ ] **真机/包体风险评估**：已核查 IL2CPP、Shader、UI 多分辨率与存档兼容性风险。

---

配套落盘资产：[Unity 项目宪法模板片段](./templates/AGENTS.unity.snippet.md) | [Windows PowerShell 预检脚本](./templates/unity_precheck.ps1) | 返回：[Unity 专题首页](./README.md)
