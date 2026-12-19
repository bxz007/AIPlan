# 通用完工验收门禁清单与 Stop Gate 脚本框架（Windows PowerShell）

> 对应需求：`1.e.2`（有效检测 AI 未完成与偷懒行为）。
> 可直接将下方脚本接入 **Antigravity `.agents/hooks.json` 的 `Stop` 事件**，或作为手动/CI 提交前的统一终审命令。

---

## 1. 通用 6 项机械验收门禁清单（Stop Gate Checklist）

| 检查项 | 检测目标 | 机械化判定标准 |
| :--- | :--- | :--- |
| **Gate 1：占位符防偷懒扫描** | 拦住 `TODO` / `FIXME` / `NotImplementedException` / `pass # todo` | `git diff` 新增行不得出现未声明豁免的占位符 |
| **Gate 2：测试诚实度审计** | 拦住 `.skip(` / `.only(` / `[Ignore]` / `@ts-ignore` / 空 `catch {}` | `git diff` 新增行检出即直接阻断 |
| **Gate 3：静态类型 / 编译校验** | 拦住语法错、类型错、废弃 API 错 | `tsc --noEmit` / `dotnet build` / 领域预检脚本退出码 `= 0` |
| **Gate 4：自动化测试通过** | 拦住回归破坏与未跑通逻辑 | 目标单测/集成测试退出码 `= 0` 且至少执行了用例（防 0 test 假绿） |
| **Gate 5：敏感信息防泄漏** | 拦住硬编码密钥、私钥块、意外提交 `.env` | 正则扫密钥特征 + 检查 `git status` 未暂存 `.env*` |
| **Gate 6：外部进度账本清空（长任务）** | 拦住改到一半早退宣称完工 | 若存在 `tasks.json` / `feature_list.json`，检查目标项 `passes` 均已为 `true` |

---

## 2. Windows PowerShell 通用 Stop Gate 校验脚本骨架

此脚本演示了如何在 **Antigravity `Stop` Hook** 中接入机械拦截（读取 `stdin` JSON，防止 `continuationActive` 无限循环，检测失败时输出 `{"decision":"continue","reason":"..."}` 强制 Agent 继续修完）：

```powershell
# scripts/stop_gate.ps1 — Windows PowerShell 5.1+ 通用 Stop Hook 验收门禁骨架
# 注意：作为 Antigravity Stop Hook 运行时，必须向 stdout 输出合法的 camelCase JSON！
$ErrorActionPreference = 'Stop'

# 1. 读取 Hook stdin 载荷（若手动运行则为空）
$rawInput = [Console]::In.ReadToEnd()
$hookInput = $null
if (-not [string]::IsNullOrWhiteSpace($rawInput)) {
    try { $hookInput = $rawInput | ConvertFrom-Json } catch { $hookInput = $null }
}

# 2. 熔断防死循环：若本回合已由 Stop Hook 续跑过（或因用户取消/出错终止），直接放行交给人处理
if ($null -ne $hookInput) {
    if ($hookInput.terminationReason -and $hookInput.terminationReason -ne 'NO_TOOL_CALL') {
        Write-Output '{"decision":"allow"}'
        exit 0
    }
    if ($hookInput.executionNum -ge 3) {
        # 最多强制打回 2 次，防止无限死循环烧 Token
        Write-Output '{"decision":"allow"}'
        exit 0
    }
}

$cwd = if ($null -ne $hookInput -and $hookInput.cwd) { $hookInput.cwd } else { (Get-Location).Path }
$issues = New-Object System.Collections.Generic.List[string]

# 3. 检查 Git Diff 中是否新增偷懒占位符或跳过测试标记
$diff = git -C $cwd diff --unified=0 2>$null
foreach ($line in $diff) {
    if ($line -notmatch '^\+(?!\+\+)') { continue }
    $txt = $line.Substring(1)
    if ($txt -match 'NotImplementedException|@ts-ignore\b|\b(it|test|describe)\.(skip|only)\s*\(|\[Ignore\b') {
        $issues.Add("检测到疑似偷懒或绕过检查的新增代码: $($txt.Trim())")
    }
}

# 4. 若项目内存在专属预检脚本（如 Unity 或 Web 门禁），自动调用
$unityCheck = Join-Path $cwd 'scripts\unity_precheck.ps1'
if (Test-Path $unityCheck) {
    $out = & powershell -ExecutionPolicy Bypass -File $unityCheck -ProjectRoot $cwd -OnlyGitChanged 2>&1
    if ($LASTEXITCODE -ne 0) {
        $issues.Add("unity_precheck.ps1 未通过:`n$(($out | Select-Object -Last 20) -join "`n")")
    }
}

$webCheck = Join-Path $cwd 'scripts\web_gate_check.ps1'
if (Test-Path $webCheck) {
    $out = & powershell -ExecutionPolicy Bypass -File $webCheck -ProjectRoot $cwd 2>&1
    if ($LASTEXITCODE -ne 0) {
        $issues.Add("web_gate_check.ps1 未通过:`n$(($out | Select-Object -Last 20) -join "`n")")
    }
}

# 5. 输出 Stop Hook 决策 JSON
if ($issues.Count -gt 0) {
    $reason = "机械验收门禁未通过，请修复以下问题并重新验证后再结束：`n- " + ($issues -join "`n- ")
    $resp = @{ decision = 'continue'; reason = $reason } | ConvertTo-Json -Compress
    Write-Output $resp
    exit 0
}

Write-Output '{"decision":"allow"}'
exit 0
```

> **接入要点**：
> - 在 **Antigravity** 中，将此脚本配置到 `.agents/hooks.json` 的 `Stop` 事件即可（具体写法见 [Antigravity hooks.json 样例](../../../Antigravity_Gemini/templates/hooks.json.example)）。
> - 在 **Codex CLI** 或 **DeepSeek Harness** 中，可将核心检查部分（第 3–4 步）直接作为项目级验证脚本在 `AGENTS.md` 中设为 DoD 必跑命令，或挂载至其原生 Hook/插件生命周期事件。
