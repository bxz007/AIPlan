# 纯 Unity 游戏开发：三角色 AI 协作深度规则手册（重点专题）

> **为什么纯 Unity 项目比普通软件项目更容易被 AI 搞炸？**
> 传统 Web/后端项目几乎 100% 是纯文本源码，AI 改坏了看 `git diff` 一目了然。而 **Unity 项目是“C# 源码 + YAML 序列化资产（`.unity`/`.prefab`/`.asset`）+ GUID 元数据（`.meta`）+ 强实时帧率/内存约束 + 编辑器生命周期”的五维耦合体**：
> - 改错一个字段名没加 `[FormerlySerializedAs]` -> 全项目几十个 Prefab 策划配好的参数静默归零！
> - 误删或伪造一个 `.meta` 文件 -> 场景里上百个引用瞬间变成 `Missing Script`！
> - 在 `Update()` 里随手写了一句 LINQ 或 `string` 拼接 -> 编辑器里跑着挺顺，上真机每 3 秒卡顿掉帧一次！
> - 策划用大白话提战斗技能需求 -> AI 自己脑补了一套打断优先级和冷却计时逻辑，和项目既有技能框架格格不入！

本专题针对**纯 Unity 游戏开发**的独特工程痛点，从策划设计、程序开发、品质验收三大视角给出可直接落地的 P0/P1/P2 规则体系与自动化预检资产。

---

## 本目录文档与资产索引

| 文件 | 角色 / 用途 | 核心覆盖点 |
| :--- | :--- | :--- |
| [planning_design_rules.md](./planning_design_rules.md) | **策划设计视角**（系统 / 数值 / 关卡 / 配置） | 规则状态机完备性、配表 Schema 契约（Luban/SO/CSV）、防 AI 脑补数值与边界、设计-程序交接单 |
| [engineering_dev_rules.md](./engineering_dev_rules.md) | **程序开发视角**（Unity C# / 架构 / 性能 / 资源） | `.meta` 与序列化铁律、热路径 0 GC、Addressables 句柄生命周期、Pure C# 逻辑剥离、`asmdef` 与编辑器隔离 |
| [qa_acceptance_rules.md](./qa_acceptance_rules.md) | **品质验收视角**（QA / 性能 / 资产完整性） | Batchmode EditMode/PlayMode 自动化、Missing Script 扫描、GC/帧耗/内存预算门禁、多端/弱网/异常态验收 |
| [templates/AGENTS.unity.snippet.md](./templates/AGENTS.unity.snippet.md) | **可直接粘贴的 Unity 项目宪法模板** | 精炼版 P0/P1 条款 + Unity 专属目录避坑地图（禁扫 `Library/`/`Temp/`）+ PowerShell 验证命令 |
| [templates/unity_precheck.ps1](./templates/unity_precheck.ps1) | **Windows PowerShell 机械预检脚本** | 一键检查 `.meta` 成对性、`UnityEditor` 泄漏、高危序列化字段变动、热路径常见反模式、遗留 `TODO`/临时调试日志 |

---

## Unity 项目 AI 上手前的 3 个前置动作（零废话清单）

1. **在项目根目录建立 `.aiignore` / 明确排除重型目录**：在 `AGENTS.md` 与搜索工具配置中**强制排除** `Library/`、`Temp/`、`Obj/`、`Logs/`、`Builds/`、`UserSettings/`、`Assets/TextMesh Pro/`、`Assets/ThirdParty/`。一次误扫 `Library/` 就足以耗光数万 Token 甚至拖死会话。
2. **明确项目 Unity 事实元数据**：在 `AGENTS.md` 第一屏写死 `Unity 版本（如 6000.0.x LTS）`、`渲染管线（URP/HDRP/Built-in）`、`输入系统（New Input System / Legacy）`、`异步方案（UniTask / Coroutine / Awaitable）`、`资源方案（Addressables / YooAsset）`、`配表工具（Luban / ScriptableObject）`——彻底根除 AI 混用老旧 API 的幻觉。
3. **打通一条机械化验收入口**：优先接入 [CoplayDev/unity-mcp](https://github.com/CoplayDev/unity-mcp) 或 [IvanMurzak/Unity-MCP](https://github.com/IvanMurzak/Unity-MCP) 获取实时 Console 编译状态，并配置好 `unity_precheck.ps1` + Unity Batchmode `runTests` 命令作为提交前硬门禁。

---

返回：[三角色规则总览](../README.md) | [Common 目录](../../README.md)
