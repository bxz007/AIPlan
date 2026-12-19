# 纯 Unity 游戏开发 — 程序开发视角 AI 使用规则（P0 / P1 / P2）

> 适用角色：Unity 客户端程序、主程/架构师、战斗/UI/图形/工具链开发。
> 核心目标：**守住 Unity 引擎最致命的五条红线（序列化与 `.meta` 安全、热路径 0 GC、资源与生命周期防泄漏、编译与线程安全、最小改动面），同时最大化 AI 在纯 C# 逻辑、单元测试、重构和 Editor 工具上的生产力。**

---

## 一、P0 宪法规则（零容忍红线）

> 以下 8 条必须写入 Unity 项目的根 `AGENTS.md`，并尽可能由 [unity_precheck.ps1](./templates/unity_precheck.ps1) 或 Hook 自动拦截。

| 编号 | 规则名称 | 刚性约束条款 | 背后痛点与 Unity 引擎证据 |
| :--- | :--- | :--- | :--- |
| **UE-P0-1** | **`.meta` 与 GUID 绝对保护红线** | **严禁单独删除、重命名、移动 `Assets/` 下的脚本/资源文件而不处理配对 `.meta`；严禁凭空编造/复制粘贴已有 GUID；严禁直接手工大幅修改 `.unity` 场景或 `.prefab` YAML 文本。** 涉及资产增删改移必须通过 Unity Editor / Unity MCP 执行，或在必须文本改动时仅限明确审阅的小范围字段。 | Unity 通过 `.meta` 内 `guid` 维持全局引用。丢失或重复 GUID 会导致全项目 `Missing Script` / 材质与预制体引用大面积崩坏，且极难从合并冲突中恢复。 |
| **UE-P0-2** | **序列化字段兼容红线** | 严禁直接重命名已挂载在 Prefab / Scene / ScriptableObject 上的 `public` 或 `[SerializeField]` 字段；若必须重命名，**必须同步添加 `using UnityEngine.Serialization;` 与 `[FormerlySerializedAs("oldName")]`**，并在交付说明中提示策划/程序执行资产重序列化。 | 直接改字段名会让 Unity 在下次加载 Prefab 时静默丢失所有已配置数据，且不会产生任何编译错误！ |
| **UE-P0-3** | **热路径零隐性 GC Alloc 红线** | 严禁在每帧或高频执行路径（`Update`、`FixedUpdate`、`LateUpdate`、`OnGUI`、高频物理/网络/动画回调）中使用：**LINQ（`System.Linq`）、闭包 Lambda 捕获、字符串 `+` 拼接与插值、装箱（值类型转 `object`/接口）、`GetComponent`/`Find`/`FindObjectOfType`/`Camera.main`（老版本）、`new WaitForSeconds`、每次调用 `new List/Array` 或非 `NonAlloc` 物理查询**。引用必须在 `Awake`/`Start` 缓存，物理检测使用 `Physics.RaycastNonAlloc` / `OverlapSphereNonAlloc`。 | Unity C# 使用 Boehm/Incremental GC，每帧哪怕产生几 KB 垃圾也会在移动端/主机端触发 GC Spike 掉帧卡顿；AI 默认非常喜欢在循环里写 LINQ 和 `GetComponent`。 |
| **UE-P0-4** | **主线程与生命周期安全红线** | 严禁在后台线程（`Task.Run`、`Thread`、网络回调线程）调用任何 `UnityEngine.Object` API（`Transform`、`GameObject`、`Debug.Log` 等极少数外均非线程安全）。严禁对 `UnityEngine.Object` 使用 C# 空合并运算符 `?.` 或 `??` 替代显式判空（因已销毁 Unity 对象的伪空语义 `== null` 与 C# 引用判空不同）。 | AI 按普通 .NET 经验写 `target?.transform.position` 会在对象被 `Destroy` 后抛出 `MissingReferenceException`，这是 Unity 中最经典的 AI 隐蔽 Bug。 |
| **UE-P0-5** | **资源句柄成对释放与禁滥用 `Resources`** | 生产环境**严禁新增 `Resources.Load`** 承载大型/热更新资源（除非项目宪法明确豁免极少数启动前轻量资产）；凡通过 `Addressables.LoadAssetAsync`、`InstantiateAsync`、`Texture2D`、`RenderTexture`、`Mesh`、`Material`、`NativeArray` 动态创建或加载的资源，**必须成对编写明确的 `Release`/`Destroy`/`Dispose` 释放路径**（覆盖对象销毁与异常取消分支）。 | `Resources/` 会打入主包且膨胀启动索引表；Addressables 忘记 `Release` 会导致切场景后显存/内存只涨不跌直至 OOM 闪退。 |
| **UE-P0-6** | **运行时与 `UnityEditor` 严格隔离** | 任何位于非 `Editor/` 目录（且无 Editor-only `asmdef`）的脚本，**严禁在未包裹 `#if UNITY_EDITOR ... #endif` 的情况下引入 `using UnityEditor;` 或调用任何编辑器 API**。 | 在 Unity Editor 里 Play 一切正常，一到打 Android/iOS/PC 正式包（IL2CPP/BuildPlayer）立刻编译失败！ |
| **UE-P0-7** | **严禁幻觉 API 与版本混用** | 在编写 Unity 渲染、输入、物理、异步、UI Toolkit 或插件代码前，必须核对项目 `Packages/manifest.json` 与当前 Unity 版本（借助 `Context7` MCP 或本地脚本核验）；**严禁混用已废弃 API**（如 Unity 6 中应区分 `Object.FindFirstObjectByType` vs 已废弃的 `FindObjectOfType`、刚体 `linearVelocity` vs 旧 `velocity`、URP RenderGraph vs 旧 `Execute` 路径）。 | 模型训练语料里混杂了 Unity 2019 / 2022 / Unity 6 多个时代的 API，极易生成在目标版本直接报错或触发废弃警告的代码。 |
| **UE-P0-8** | **编译绿灯与测试诚实红线** | 修改 C# 代码后必须经过编译验证（Unity MCP Console / `dotnet build` / Batchmode 编译）及对应 EditMode/PlayMode 测试；**严禁通过注释报错代码、加空 `catch {}` 吞异常、删除或放宽断言来伪装通过**。 | AI 在遇到复杂编译错误或测试不通过时，存在“把测试改松”的偷懒倾向。 |

---

## 二、P1 常规规则（默认作业标准）

| 编号 | 规则名称 | 执行规范 |
| :--- | :--- | :--- |
| **UE-P1-1** | **Pure C# 逻辑与 `MonoBehaviour` 视图解耦** | 核心业务规则（战斗结算、数值计算、背包状态、任务状态机、寻路数据）优先抽离为**不依赖 `UnityEngine` 的 Pure C# 类/结构体**，`MonoBehaviour` 仅作薄胶水与表现层。收益：可直接在 EditMode 秒级跑完几百个单测，且极大降低 AI 改码复杂度。 |
| **UE-P1-2** | **事件订阅与异步取消严格对称** | `OnEnable` 订阅的事件必须在 `OnDisable` 退订；`Start`/`Awake` 订阅的必须在 `OnDestroy` 退订。使用 `UniTask` / `Awaitable` / `async` 时，**必须传入 `this.GetCancellationTokenOnDestroy()`（或 `destroyCancellationToken`）**，严禁 `async void`（除极少数顶层框架回调外且须完整 `try-catch`）。 |
| **UE-P1-3** | **ScriptableObject 运行时只读契约** | 作为静态配置表的 `ScriptableObject`，运行时代码**严禁直接修改其序列化字段**（在 Unity Editor 中退出 Play Mode 后修改会持久化污染磁盘 `.asset` 文件！）。需要运行时可变状态时，必须拷贝到独立 Runtime Data 实例。 |
| **UE-P1-4** | **序列化与封装规范** | 需要给策划在 Inspector 配置的字段统一使用 `[SerializeField] private T _field;` 搭配只读属性暴露，避免滥用 `public` 裸字段破坏封装；明确使用 `[Header]`、`[Tooltip]`、`[Min]`/`[Range]` 提升防呆性，并在 `OnValidate()` 中补充参数合法性兜底。 |
| **UE-P1-5** | **Assembly Definition (`asmdef`) 边界守护** | 遵守项目既有 `asmdef` 分层依赖方向（如 `Core -> Gameplay -> UI`，底层严禁反向依赖上层）；新建模块或测试目录时检查对应 `.asmdef` 引用声明，禁止制造循环引用。 |
| **UE-P1-6** | **UGUI / Canvas 性能默认习惯** | 频繁变动的 UI 元素（血条、倒计时、飘字）与静态背景分属独立子 `Canvas` 避免整屏 Rebuild；纯展示 `Image`/`TMP_Text` 默认关闭 `raycastTarget`；优先使用 `TextMeshPro` 而非旧版 `UnityEngine.UI.Text`。 |
| **UE-P1-7** | **禁止 `SendMessage` 与字符串驱动反射** | 禁止使用 `SendMessage`、`BroadcastMessage`、字符串形式 `Invoke("MethodName")` 或 `StartCoroutine("Name")`；统一用强类型委托/事件、`Animator.StringToHash`、Shader `Shader.PropertyToID` 缓存 ID。 |
| **UE-P1-8** | **禁止扫描噪音目录与最小 Diff** | 搜索代码仅限 `Assets/Scripts/`、`Assets/Tests/`、`Packages/` 等目标目录，严禁触碰 `Library/`、`Temp/`、`ThirdParty/`；每次修改严守任务边界，不顺手重排无关代码或批量改缩进导致大面积合并冲突。 |

---

## 三、P2 建议规则（进阶提质，建议按需封装为 Skill）

- **UE-P2-1（对象池与预热策略）**：子弹、特效、伤害飘字、高频列表 Item 一律使用对象池（如 `UnityEngine.Pool.ObjectPool<T>`），并在进战斗/切场景加载阶段预热，避免战斗首帧尖峰卡顿。
- **UE-P2-2（Data-Oriented / Burst / Jobs）**：海量单位更新（弹幕、群体 AI、草地/粒子自定义模拟）优先评估 `IJobParallelFor` + `BurstCompile` + `NativeArray`，并注意 `Allocator.TempJob` 生命周期（超过 4 帧会报错）与 `Dispose`。
- **UE-P2-3（渲染与 Shader 治理）**：修改材质属性优先用 `MaterialPropertyBlock`（或 SRP Batcher 兼容的 `CBUFFER_START(UnityPerMaterial)`），避免直接访问 `renderer.material` 隐式实例化材质打断合批并泄漏材质对象；严格控制 `shader_feature` vs `multi_compile` 防止 Shader 变体爆炸。
- **UE-P2-4（用 AI 生成项目专属 Editor 校验工具）**：让 AI 在 `Assets/Editor/Validators/` 下编写 `MenuItem` 检查器（如一键扫描所有 Prefab 缺失脚本、检查纹理 MaxSize 与压缩格式、校验配置表引用完整性），把一次性排查沉淀为团队永久资产。
- **UE-P2-5（IL2CPP / AOT 兼容提醒）**：面向 iOS/主机/WebGL（IL2CPP）项目，提示 AI 警惕泛型动态反射、`System.Reflection.Emit` 与代码裁剪（`link.xml` / `[Preserve]`）。

---

## 四、Unity C# 高危代码正反例速查（可直接放入审查 Skill）

```csharp
// ❌ 典型 AI 反例：每帧 GetComponent + LINQ + 伪空运算符 + 字符串拼接 + 无取消令牌
void Update() {
    var enemies = FindObjectsOfType<Enemy>().Where(e => e.Hp > 0).ToList();
    label?.SetText("Count: " + enemies.Count);
}

// ✅ 遵循 P0/P1 的正例：缓存引用 + 零分配遍历 + Unity 显式判空 + 仅在变化时刷新 UI
private int _lastAliveCount = -1;
private void Update() {
    int alive = _enemyRegistry.CountAlive(); // 零分配计数器
    if (alive != _lastAliveCount && _label != null) {
        _lastAliveCount = alive;
        _label.SetText("Count: {0}", alive); // TMP 零 GC 格式化重载
    }
}
```

---

下一章：[纯 Unity 品质验收视角规则](./qa_acceptance_rules.md) | 可直接复制资产：[Unity 项目宪法片段](./templates/AGENTS.unity.snippet.md) / [PowerShell 预检脚本](./templates/unity_precheck.ps1)
