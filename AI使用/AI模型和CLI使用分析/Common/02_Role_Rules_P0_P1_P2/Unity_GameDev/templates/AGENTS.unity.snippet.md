# Unity 项目 AI 宪法片段（可直接合并进 `<UnityProject>/AGENTS.md`）
<!-- 适用于 Codex CLI / DeepSeek Harness (dsh) / Google Antigravity (agy) -->
<!-- 使用前请把尖括号 <...> 替换为你的项目真实版本与命令 -->

## 1. 项目技术栈事实（禁止猜测与混用旧版 API）
- **Unity 版本**：`<例如：Unity 6000.0.x LTS>`
- **渲染管线**：`<URP / HDRP / Built-in>`
- **输入 / 异步 / 资源 / 配表**：`<New Input System / UniTask / Addressables / Luban 或 ScriptableObject>`
- **脚本根目录**：`Assets/Scripts/`（测试目录：`Assets/Tests/`，策划 Spec：`docs/specs/`）
- **严禁扫描与盲读目录**：`Library/`、`Temp/`、`Obj/`、`Logs/`、`Builds/`、`UserSettings/`、`Assets/ThirdParty/`

## 2. 权威验证与预检命令（Windows PowerShell）
- **静态红线预检**：`powershell -ExecutionPolicy Bypass -File ./scripts/unity_precheck.ps1`
- **EditMode 自动化测试**：`<若接入 Unity MCP 则优先调用 MCP run_tests；无头执行则调用项目 Batchmode 测试脚本>`
- **编译检查**：`<优先通过 Unity MCP 检查 Console Error，或运行项目 dotnet build 校验脚本编译>`

## 3. [P0] Unity 零容忍宪法规则（违背即失败）
1. **保护 `.meta` 与资产结构**：严禁增删移改 `Assets/` 资源却破坏配对 `.meta`；严禁编造/复制 GUID；严禁直接手工大改 `.unity`/`.prefab` YAML。
2. **序列化兼容**：严禁直接重命名已序列化的 `public` / `[SerializeField]` 字段；必须重命名时同步加 `[FormerlySerializedAs("oldName")]`。
3. **热路径 0 GC**：`Update` / `FixedUpdate` / `LateUpdate` 及高频回调中，严禁 LINQ、闭包、字符串拼接、`GetComponent`/`Find`、`new WaitForSeconds`、临时集合分配及非 `NonAlloc` 物理查询。
4. **线程与伪空安全**：严禁后台线程调用 Unity Engine API；严禁对 `UnityEngine.Object` 使用 `?.` / `??` 替代显式 `== null` 判空。
5. **资源成对释放**：严禁新增 `Resources.Load` 承载生产资产；凡 `Addressables`/动态 `Texture`/`Material`/`NativeArray` 必须写明成对 `Release`/`Destroy`/`Dispose`。
6. **运行时隔离 Editor**：非 Editor 程序集中调用 `UnityEditor` 必须完整包裹 `#if UNITY_EDITOR ... #endif`。
7. **策划 Spec 与验收诚实**：Spec 未定义规则/数值必须标 `[待策划确认]`，严禁脑补；严禁通过删测试、放宽断言或空 `catch` 伪装通过；未提供真实编译/测试输出不得宣称完成。

## 4. [P1] 日常工程规范
- 核心玩法与数值逻辑优先写成 **Pure C#**（脱离 `MonoBehaviour`），便于 EditMode 单测。
- 事件订阅严格对称（`OnEnable`/`OnDisable`）；异步任务必传 `destroyCancellationToken`；禁止运行时修改作为静态配置的 `ScriptableObject` 字段。
- Inspector 字段用 `[SerializeField] private` + 属性暴露；遵守 `asmdef` 单向依赖；优先用 `rg` 精确定位，禁止整文件盲读。
