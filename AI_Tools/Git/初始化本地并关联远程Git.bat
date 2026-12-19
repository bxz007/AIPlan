@echo off
setlocal
set "GIT_INIT_TARGET=%~1"
set "GIT_INIT_CWD=%CD%"
set "GIT_INIT_SELF=%~f0"
where pwsh >nul 2>nul && goto :run_pwsh
start %SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$l=[IO.File]::ReadAllLines($env:GIT_INIT_SELF,[Text.Encoding]::UTF8); $i=[Array]::IndexOf($l,'###PS_START###'); & ([ScriptBlock]::Create(($l[($i+1)..($l.Length-1)] -join [Environment]::NewLine)))"
endlocal
exit /b

:run_pwsh
start "" pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$l=[IO.File]::ReadAllLines($env:GIT_INIT_SELF,[Text.Encoding]::UTF8); $i=[Array]::IndexOf($l,'###PS_START###'); & ([ScriptBlock]::Create(($l[($i+1)..($l.Length-1)] -join [Environment]::NewLine)))"
endlocal
exit /b
###PS_START###
$ErrorActionPreference = 'Stop'

try { $Host.UI.RawUI.WindowTitle = 'Git 初始化并关联远程 (PowerShell)' } catch {}

function Clean-Path([string]$raw) {
    $p = $raw.Trim()
    if ($p -match '^&\s+(.+)$') { $p = $Matches[1].Trim() }
    if ($p.Length -ge 2 -and (($p.StartsWith('"') -and $p.EndsWith('"')) -or ($p.StartsWith("'") -and $p.EndsWith("'")))) {
        $p = $p.Substring(1, $p.Length - 2).Replace("''", "'")
    }
    $p = $p.Trim()
    if ($p.Length -gt 3) { $p = $p.TrimEnd('\', '/') }
    return $p
}

function Run-Git([string[]]$gitArgs) {
    $old = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & git @gitArgs | Out-Host
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $old
    }
    if ($code -ne 0) { throw "git $($gitArgs -join ' ') 执行失败 (退出码: $code)" }
}

$defaultDir = if (-not [string]::IsNullOrWhiteSpace($env:GIT_INIT_TARGET)) {
    Clean-Path $env:GIT_INIT_TARGET
} elseif (-not [string]::IsNullOrWhiteSpace($env:GIT_INIT_CWD)) {
    Clean-Path $env:GIT_INIT_CWD
} else {
    (Get-Location).Path
}
$env:GIT_INIT_TARGET = $null
$env:GIT_INIT_CWD = $null
$env:GIT_INIT_SELF = $null

$pushed = $false
try {
    Write-Host "=== Git 本地初始化 & 关联远程仓库 (PowerShell $($PSVersionTable.PSVersion)) ===" -ForegroundColor Cyan

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw '未检测到 git 命令，请先安装 Git 并配置环境变量。'
    }

    # 1. 确认目标目录（默认为当前执行目录或拖入的目录，直接回车继续）
    $targetDir = ''
    while ($true) {
        Write-Host ''
        Write-Host "当前目标目录：$defaultDir" -ForegroundColor Green
        Write-Host '该目录如果是初始的git目录，直接enter继续' -ForegroundColor Yellow
        $inputDir = Read-Host '不是则拖入对应根目录后按 Enter'

        $candidate = if ([string]::IsNullOrWhiteSpace($inputDir)) { $defaultDir } else { Clean-Path $inputDir }
        if (Test-Path -LiteralPath $candidate -PathType Container) {
            $targetDir = (Get-Item -LiteralPath $candidate).FullName
            break
        }
        Write-Host "[错误] 目录不存在或不是文件夹：$candidate" -ForegroundColor Red
    }

    Push-Location -LiteralPath $targetDir
    $pushed = $true
    Write-Host "已确定目录：$targetDir" -ForegroundColor Green

    # 2. 输入远程 Git 地址
    $remoteUrl = ''
    while ([string]::IsNullOrWhiteSpace($remoteUrl)) {
        Write-Host ''
        $rawUrl = Read-Host '请输入远程 Git 地址（右键或 Ctrl+V 快速粘贴）'
        $remoteUrl = if ($null -eq $rawUrl) { '' } else { $rawUrl.Trim().Trim('"', "'") }
        if ([string]::IsNullOrWhiteSpace($remoteUrl)) {
            Write-Host '[错误] 远程 Git 地址不能为空，请重新输入。' -ForegroundColor Red
        }
    }

    # 3. 执行 git init
    Write-Host ''
    if (-not (Test-Path -LiteralPath (Join-Path $targetDir '.git'))) {
        Write-Host '>>> git init' -ForegroundColor Cyan
        Run-Git @('init')
    } else {
        Write-Host '[提示] 该目录已存在 .git，跳过 git init。' -ForegroundColor Yellow
    }

    # 4. 绑定远程 origin 地址
    $old = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $existOrigin = (& git remote get-url origin 2>$null | Out-String).Trim()
    $hasOrigin = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = $old

    if ($hasOrigin) {
        Write-Host ">>> 更新远程 origin：$existOrigin -> $remoteUrl" -ForegroundColor Yellow
        Run-Git @('remote', 'set-url', 'origin', $remoteUrl)
    } else {
        Write-Host ">>> 关联远程 origin：$remoteUrl" -ForegroundColor Cyan
        Run-Git @('remote', 'add', 'origin', $remoteUrl)
    }

    Write-Host ''
    Write-Host '[完成] 本地初始化与远程仓库关联成功！' -ForegroundColor Green
    Run-Git @('remote', '-v')
} catch {
    Write-Host ''
    Write-Host "[错误] $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if ($pushed) { Pop-Location }
    Write-Host ''
    try { [void](Read-Host '按 Enter 键关闭窗口') } catch {}
}
