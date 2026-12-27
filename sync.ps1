#requires -Version 5.1
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '全局个人偏好.md'
$targets = [ordered]@{
    Codex      = '.codex/AGENTS.md'
    ZCode      = '.zcode/AGENTS.md'
    DeepSeek   = '.dsh/AGENTS.md'
    WorkBuddy  = '.workbuddy/rules/全局个人偏好.md'
}

function Get-ContentHash([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "需要普通文件：$Path"
    }
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Set-VerifiedCopy($Entry, [string]$From, [string]$Expected, $Current) {
    # Stage beside the destination so replacement stays on the same volume.
    $path = $Entry.Path
    $staging = "$path.$([guid]::NewGuid()).tmp"
    try {
        [IO.File]::Copy($From, $staging)
        if ((Get-ContentHash $staging) -ne $Expected) { throw "复制校验失败：$From" }
        if ((Get-ContentHash $path) -ne $Current) { throw "目标已被其他程序修改：$path" }
        if ($Current) {
            [IO.File]::Replace($staging, $path, [System.Management.Automation.Language.NullString]::Value)
        } else {
            [IO.File]::Move($staging, $path)
        }
    } finally {
        if ([IO.File]::Exists($staging)) { [IO.File]::Delete($staging) }
    }
}

function Invoke-PreferenceSync {
    $hash = Get-ContentHash $source
    if (-not $hash -or (Get-Item -LiteralPath $source).Length -eq 0) {
        throw "母版缺失或为空：$source"
    }
    $changes = @()
    foreach ($name in $targets.Keys) {
        $path = Join-Path $env:USERPROFILE $targets[$name]
        $parent = Split-Path -Parent $path
        if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
            Write-Output "[$name] 跳过，未找到 $parent"
            continue
        }
        $before = Get-ContentHash $path
        if ($before -eq $hash) {
            Write-Output "[$name] 一致  $path"
            continue
        }
        $action = if ($before) { '待更新' } else { '待创建' }
        Write-Output "[$name] $action  $path"
        $changes += [pscustomobject]@{ Name = $name; Path = $path; Before = $before; Backup = $null }
    }
    Write-Output "待同步数量：$($changes.Count)"
    if ($Check -or $changes.Count -eq 0) { return }

    # Complete and verify all backups before changing any target.
    $backupDir = Join-Path $PSScriptRoot ('backups/' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    foreach ($entry in $changes) {
        if (-not $entry.Before) { continue }
        [void][IO.Directory]::CreateDirectory($backupDir)
        $entry.Backup = Join-Path $backupDir "$($entry.Name).md.bak"
        [IO.File]::Copy($entry.Path, $entry.Backup)
        if ((Get-ContentHash $entry.Backup) -ne $entry.Before) { throw "备份校验失败：$($entry.Path)" }
        Write-Output "已备份：$($entry.Backup)"
    }

    $written = [Collections.Stack]::new()
    try {
        foreach ($entry in $changes) {
            Set-VerifiedCopy $entry $source $hash $entry.Before
            $written.Push($entry)
            if ((Get-ContentHash $entry.Path) -ne $hash) { throw "写入校验失败：$($entry.Path)" }
        }
        if ((Get-ContentHash $source) -ne $hash) { throw '同步期间母版已变化。' }
        Write-Output "同步完成，已校验 $($written.Count) 份。SHA256 $hash"
    } catch {
        $failure = $_
        foreach ($entry in $written) {
            try {
                if ($entry.Before) {
                    Set-VerifiedCopy $entry $entry.Backup $entry.Before $hash
                } elseif ((Get-ContentHash $entry.Path) -eq $hash) {
                    [IO.File]::Delete($entry.Path)
                }
                if ((Get-ContentHash $entry.Path) -ne $entry.Before) { throw '请检查文件内容' }
                Write-Warning "已回滚：$($entry.Path)"
            } catch {
                Write-Warning "回滚需人工核实：$($entry.Path)  $_"
            }
        }
        throw $failure
    }
}

$mutex = [Threading.Mutex]::new($false, 'Local\PersonalPreferenceSyncV2')
$locked = $false
try {
    try { $locked = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $locked = $true }
    if (-not $locked) { throw '另一份同步脚本正在运行。' }
    Invoke-PreferenceSync
} finally {
    if ($locked) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
