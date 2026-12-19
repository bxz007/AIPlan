<#
.SYNOPSIS
    Antigravity PreToolUse 动态安全守卫脚本（Windows PowerShell 5.1+）
.DESCRIPTION
    配套 .agents/hooks.json 的 PreToolUse 事件使用，补齐静态权限规则无法检查深层参数的盲区：
    - 拦阻高危命令参数（强推、硬重置、递归强删、管道远程执行）
    - 拦阻写入敏感凭据/安全门禁文件（.env、hooks.json）
    - 对直接编辑 Unity .meta / .unity / .prefab 文件触发强制人工确认（force_ask）
    重要契约：按 Antigravity hooks.md 规范，必须 exit 0 并输出严格 camelCase JSON。
#>
$ErrorActionPreference = 'Stop'

$raw = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($raw)) {
    Write-Output '{"decision":"allow"}'
    exit 0
}

try {
    $payload = $raw | ConvertFrom-Json
} catch {
    # 解析异常时直接返回空对象（按官方契约 fail-open 记日志）
    Write-Output '{}'
    exit 0
}

$toolName = ''
$argsObj = $null
if ($null -ne $payload.toolCall) {
    $toolName = [string]$payload.toolCall.name
    $argsObj = $payload.toolCall.args
}

function Emit-Decision {
    param([string]$Decision, [string]$Reason)
    $obj = @{ decision = $Decision; reason = $Reason }
    Write-Output ($obj | ConvertTo-Json -Compress)
    exit 0
}

# 1. 动态审查终端命令参数
if ($toolName -eq 'run_command' -and $null -ne $argsObj) {
    $cmd = [string]$argsObj.CommandLine
    if ($cmd -match '(?i)(git\s+push\s+.*(--force|-f)\b|git\s+reset\s+--hard\b|git\s+clean\s+-fdx\b)') {
        Emit-Decision 'deny' 'PreToolUse 守卫拦截：禁止执行不可逆 Git 强推或硬重置命令。'
    }
    if ($cmd -match '(?i)(rm\s+-rf\b|Remove-Item\s+.*-Recurse.*-Force|Remove-Item\s+.*-Force.*-Recurse)') {
        Emit-Decision 'deny' 'PreToolUse 守卫拦截：禁止递归强制删除命令，请改为精准删除或人工执行。'
    }
    if ($cmd -match '(?i)(Invoke-Expression|\biex\b|curl\s+.*\|\s*(sh|bash|pwsh|powershell))') {
        Emit-Decision 'deny' 'PreToolUse 守卫拦截：禁止直接管道执行远程脚本。'
    }
}

# 2. 动态审查文件写操作路径（防改密钥、防改安全钩子、防误改 Unity 资产元数据）
if (($toolName -eq 'write_file' -or $toolName -eq 'edit_file') -and $null -ne $argsObj) {
    $path = [string]$argsObj.Path
    if ($path -match '(?i)(\\|/)(\.env(\..+)?|secrets\.[^\\/]+)$') {
        Emit-Decision 'deny' 'PreToolUse 守卫拦截：禁止直接修改环境变量密钥或凭据文件。'
    }
    if ($path -match '(?i)(\\|/)\.agents(\\|/)hooks\.json$') {
        Emit-Decision 'force_ask' 'Agent 试图修改安全钩子 hooks.json，需要人工强制复核确认。'
    }
    if ($path -match '(?i)\.(meta|unity|prefab)$') {
        Emit-Decision 'force_ask' '检测到直接文本编辑 Unity 序列化资产或 .meta 文件，请人工确认是否存在 GUID/引用破坏风险。'
    }
}

Write-Output '{"decision":"allow"}'
exit 0
