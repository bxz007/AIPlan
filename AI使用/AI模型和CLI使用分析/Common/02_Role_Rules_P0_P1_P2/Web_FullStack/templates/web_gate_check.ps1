<#
.SYNOPSIS
    Web 全栈项目 AI 交付机械化门禁脚本（Windows PowerShell 5.1+ 兼容）
.DESCRIPTION
    对照 Web_FullStack P0 宪法规则，依次执行：
    1. 扫描本次 Git 改动中的反偷懒/高危红线（硬编码密钥线索、新增 @ts-ignore / as any / test.skip / 危险 HTML 注入）
    2. 自动检测并执行 package.json 中定义的 typecheck / lint / test（可按参数跳过 build）
    3. 返回严格退出码（0 = 放行，非 0 = 阻断，可直接作为 Stop Hook 或提交前验收门禁）
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\web_gate_check.ps1 -ProjectRoot "E:\Projects\MyWebApp"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$ProjectRoot = (Get-Location).Path,

    [Parameter(Mandatory = $false)]
    [switch]$RunBuild
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$pkgPath = Join-Path $ProjectRoot 'package.json'
if (-not (Test-Path $pkgPath)) {
    Write-Error "未找到 package.json：$pkgPath（请通过 -ProjectRoot 指定项目根目录）"
    exit 2
}

$pkg = Get-Content -LiteralPath $pkgPath -Raw -Encoding UTF8 | ConvertFrom-Json
$pm = 'npm'
if (Test-Path (Join-Path $ProjectRoot 'pnpm-lock.yaml')) { $pm = 'pnpm' }
elseif (Test-Path (Join-Path $ProjectRoot 'yarn.lock')) { $pm = 'yarn' }
elseif (Test-Path (Join-Path $ProjectRoot 'bun.lockb')) { $pm = 'bun' }

$p0Failures = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

Write-Host "=== [Web 全栈 AI 验收门禁] 目录: $ProjectRoot | 包管理器: $pm ===" -ForegroundColor Cyan

# ------------------------------------------------------------
# 1. 扫描 Git 新增/修改行中的反偷懒与安全红线
# ------------------------------------------------------------
Write-Host "[1/4] 扫描 Git 改动 Diff 中的安全与防偷懒红线..."
$diffLines = git -C $ProjectRoot diff --unified=0 -- . ':!package-lock.json' ':!pnpm-lock.yaml' ':!yarn.lock' 2>$null
$currentFile = ''

$p0Regexes = @(
    @{ Tag = 'WE-P0-2 疑似硬编码私钥/Token'; Regex = '(sk-[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN (RSA |EC )?PRIVATE KEY-----)' },
    @{ Tag = 'WE-P0-4 新增 @ts-ignore'; Regex = '@ts-ignore\b' },
    @{ Tag = 'WQ-P0-2 新增跳过测试 .skip/.only'; Regex = '\b(it|test|describe)\.(skip|only)\s*\(' }
)
$warnRegexes = @(
    @{ Tag = 'WE-P0-4 新增 as any'; Regex = '\bas\s+any\b' },
    @{ Tag = 'WE-P0-2 危险 HTML 注入点'; Regex = '(dangerouslySetInnerHTML|v-html\s*=)' },
    @{ Tag = '待核查 TODO/FIXME'; Regex = '//\s*(TODO|FIXME)\b' }
)

foreach ($line in $diffLines) {
    if ($line -match '^\+\+\+ b/(.+)$') {
        $currentFile = $Matches[1]
        continue
    }
    if ($line -notmatch '^\+(?!\+\+)') { continue }
    $addedContent = $line.Substring(1)

    foreach ($r in $p0Regexes) {
        if ($addedContent -match $r.Regex) {
            $p0Failures.Add("[$($r.Tag)] ${currentFile} -> $($addedContent.Trim())")
        }
    }
    foreach ($w in $warnRegexes) {
        if ($addedContent -match $w.Regex) {
            $warnings.Add("[$($w.Tag)] ${currentFile} -> $($addedContent.Trim())")
        }
    }
}

# 辅助函数：按 package.json scripts 存在性运行检查
function Invoke-ScriptIfExists {
    param([string]$ScriptName, [string]$Label)
    $hasScript = $null -ne $pkg.scripts -and ($pkg.scripts.PSObject.Properties.Name -contains $ScriptName)
    if (-not $hasScript) {
        Write-Host "  [跳过] package.json 未定义 scripts.$ScriptName" -ForegroundColor DarkGray
        return
    }
    Write-Host "  [执行] $pm run $ScriptName ($Label)..." -ForegroundColor White
    Push-Location $ProjectRoot
    try {
        & $pm run $ScriptName
        if ($LASTEXITCODE -ne 0) {
            $p0Failures.Add("[WQ-P0-1 $Label 失败] '$pm run $ScriptName' 返回退出码 $LASTEXITCODE")
        }
    } finally {
        Pop-Location
    }
}

Write-Host "[2/4] 执行类型检查与代码规范检查..."
Invoke-ScriptIfExists -ScriptName 'typecheck' -Label 'TypeScript 类型检查'
Invoke-ScriptIfExists -ScriptName 'lint' -Label 'Lint 静态检查'

Write-Host "[3/4] 执行自动化测试..."
Invoke-ScriptIfExists -ScriptName 'test' -Label '单元测试'

if ($RunBuild) {
    Write-Host "[4/4] 执行生产构建校验..."
    Invoke-ScriptIfExists -ScriptName 'build' -Label '生产构建'
} else {
    Write-Host "[4/4] 生产构建校验未启用（传入 -RunBuild 开启）" -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "================ 验收门禁汇总 ================" -ForegroundColor Cyan
Write-Host "P0 阻断项: $($p0Failures.Count)" -ForegroundColor ($(if ($p0Failures.Count -gt 0) { 'Red' } else { 'Green' }))
Write-Host "警告线索 : $($warnings.Count)" -ForegroundColor ($(if ($warnings.Count -gt 0) { 'Yellow' } else { 'Green' }))

if ($p0Failures.Count -gt 0) {
    Write-Host "`n--- P0 阻断项（禁止放行） ---" -ForegroundColor Red
    $p0Failures | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
}
if ($warnings.Count -gt 0) {
    Write-Host "`n--- 警告线索（请人工核查） ---" -ForegroundColor Yellow
    $warnings | Select-Object -First 20 | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
}

if ($p0Failures.Count -gt 0) { exit 1 }
exit 0
