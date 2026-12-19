<#
.SYNOPSIS
    Unity 项目 AI 改动机械化预检脚本（Windows PowerShell 5.1+ 兼容）
.DESCRIPTION
    对照 Unity_GameDev P0 宪法规则，对指定 Unity 工程执行快速静态检查：
    1. 检查 Assets/ 下孤立 .meta 与缺失 .meta（UE-P0-1）
    2. 检查非 Editor 目录是否泄漏未加 #if UNITY_EDITOR 保护的 using UnityEditor（UE-P0-6）
    3. 检查新增/改动 C# 脚本中是否出现高危反模式（Resources.Load、FindObjectOfType、热路径 LINQ 线索等）
    4. 检查是否存在新增未解决的 TODO/FIXME 占位符（防 AI 偷懒）
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\unity_precheck.ps1 -ProjectRoot "E:\Projects\MyUnityGame"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$ProjectRoot = (Get-Location).Path,

    [Parameter(Mandatory = $false)]
    [switch]$OnlyGitChanged
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$assetsDir = Join-Path $ProjectRoot 'Assets'
if (-not (Test-Path $assetsDir)) {
    Write-Error "未找到 Assets 目录：$assetsDir（请通过 -ProjectRoot 指定 Unity 工程根目录）"
    exit 2
}

$p0Errors = New-Object System.Collections.Generic.List[string]
$p1Warnings = New-Object System.Collections.Generic.List[string]

Write-Host "=== [Unity AI 预检] 工程目录: $ProjectRoot ===" -ForegroundColor Cyan

# ------------------------------------------------------------
# 1. 检查 Assets/ 下 .meta 成对完整性 (UE-P0-1)
# ------------------------------------------------------------
Write-Host "[1/4] 检查 .meta 文件成对性..."
$allItems = Get-ChildItem -Path $assetsDir -Recurse -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -notmatch '^\.' -and $_.Name -notmatch '~$' }

foreach ($item in $allItems) {
    if ($item.Extension -eq '.meta') {
        $targetPath = $item.FullName.Substring(0, $item.FullName.Length - 5)
        if (-not (Test-Path -LiteralPath $targetPath)) {
            $p0Errors.Add("[UE-P0-1 孤立 .meta] 对应资产已不存在: $($item.FullName)")
        }
    } else {
        $metaPath = "$($item.FullName).meta"
        if (-not (Test-Path -LiteralPath $metaPath)) {
            $p0Errors.Add("[UE-P0-1 缺失 .meta] 资产缺少 .meta 文件: $($item.FullName)")
        }
    }
}

# 收集待检查的 C# 文件
$csFiles = New-Object System.Collections.Generic.List[string]
if ($OnlyGitChanged) {
    $gitStatus = git -C $ProjectRoot status --porcelain 2>$null
    foreach ($line in $gitStatus) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $rel = $line.Substring(3).Trim().Trim('"')
        if ($rel -like 'Assets*.cs') {
            $full = Join-Path $ProjectRoot $rel
            if (Test-Path -LiteralPath $full) { $csFiles.Add($full) }
        }
    }
} else {
    $found = Get-ChildItem -Path $assetsDir -Filter '*.cs' -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\(ThirdParty|Plugins|TextMesh Pro)\\' }
    foreach ($f in $found) { $csFiles.Add($f.FullName) }
}

Write-Host "[2/4] 检查运行时脚本 UnityEditor 泄漏 (共 $($csFiles.Count) 个 .cs)..."
foreach ($file in $csFiles) {
    # 位于 Editor 目录下的脚本天然为编辑器程序集，跳过
    if ($file -match '\\Editor(\\|$)') { continue }

    $lines = Get-Content -LiteralPath $file -Encoding UTF8 -ErrorAction SilentlyContinue
    if ($null -eq $lines) { continue }

    $inEditorGuard = $false
    $guardDepth = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*#\s*if\b.*UNITY_EDITOR') {
            $inEditorGuard = $true
            $guardDepth++
        } elseif ($inEditorGuard -and $line -match '^\s*#\s*if\b') {
            $guardDepth++
        } elseif ($inEditorGuard -and $line -match '^\s*#\s*endif\b') {
            $guardDepth--
            if ($guardDepth -le 0) {
                $inEditorGuard = $false
                $guardDepth = 0
            }
        }

        if (-not $inEditorGuard -and $line -match '^\s*using\s+UnityEditor(\.|;)') {
            $p0Errors.Add("[UE-P0-6 Editor泄漏] ${file}:$($i + 1) 未包裹 #if UNITY_EDITOR -> $($line.Trim())")
        }
    }
}

Write-Host "[3/4] 扫描常见性能/资源高危线索 (UE-P0-3 / UE-P0-5 / UE-P0-7)..."
$warnPatterns = @(
    @{ Tag = 'UE-P0-5 Resources.Load'; Regex = '\bResources\.Load\w*\s*\(' },
    @{ Tag = 'UE-P0-7 废弃API FindObjectOfType'; Regex = '\bFindObjectOfType\s*[<(]' },
    @{ Tag = 'UE-P1-7 SendMessage反射'; Regex = '\b(SendMessage|BroadcastMessage)\s*\(' },
    @{ Tag = 'UE-P0-3 热路径线索 new WaitForSeconds'; Regex = 'new\s+WaitForSeconds\s*\(' }
)

foreach ($file in $csFiles) {
    if ($file -match '\\(Editor|Tests)(\\|$)') { continue }
    $lines = Get-Content -LiteralPath $file -Encoding UTF8 -ErrorAction SilentlyContinue
    if ($null -eq $lines) { continue }
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*//') { continue }
        foreach ($p in $warnPatterns) {
            if ($line -match $p.Regex) {
                $p1Warnings.Add("[$($p.Tag)] ${file}:$($i + 1) -> $($line.Trim())")
            }
        }
    }
}

Write-Host "[4/4] 扫描未完成 TODO/NotImplementedException 占位符 (防偷懒)..."
foreach ($file in $csFiles) {
    $lines = Get-Content -LiteralPath $file -Encoding UTF8 -ErrorAction SilentlyContinue
    if ($null -eq $lines) { continue }
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match 'NotImplementedException|//\s*(TODO|FIXME)\b') {
            $p1Warnings.Add("[待核查占位符] ${file}:$($i + 1) -> $($line.Trim())")
        }
    }
}

Write-Host ""
Write-Host "================ 检查汇总 ================" -ForegroundColor Cyan
Write-Host "P0 阻断错误数: $($p0Errors.Count)" -ForegroundColor ($(if ($p0Errors.Count -gt 0) { 'Red' } else { 'Green' }))
Write-Host "P1 预警线索数: $($p1Warnings.Count)" -ForegroundColor ($(if ($p1Warnings.Count -gt 0) { 'Yellow' } else { 'Green' }))

if ($p0Errors.Count -gt 0) {
    Write-Host "`n--- P0 阻断错误（必须修复） ---" -ForegroundColor Red
    $p0Errors | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
}

if ($p1Warnings.Count -gt 0) {
    Write-Host "`n--- P1 预警线索（请结合上下文人工核查） ---" -ForegroundColor Yellow
    $p1Warnings | Select-Object -First 30 | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
    if ($p1Warnings.Count -gt 30) {
        Write-Host "  ... 其余 $($p1Warnings.Count - 30) 条已折叠" -ForegroundColor Yellow
    }
}

if ($p0Errors.Count -gt 0) {
    exit 1
}
exit 0
