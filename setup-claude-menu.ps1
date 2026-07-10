# setup-claude-menu.ps1
# VibeLaunch - generate add / remove .reg files for the "Open with Vibe Coding" context menu.
#
# Auto-detects Windows 10 vs Windows 11:
#   - Windows 11: includes the classic-context-menu patch (CLSID {86ca1aa0-...}) so custom
#                 menu items show up directly, bypassing "Show more options".
#   - Windows 10: skips that patch (Win10 already uses the classic menu, so the key would be
#                 a useless leftover - omitted on purpose).
#
# Usage: powershell -ExecutionPolicy Bypass -File .\setup-claude-menu.ps1

# ---- Menu labels. CJK is built from code points so the .ps1 source stays pure ASCII
#      (survives any file encoding / console codepage on Win10+). ----
$openMenu           = [char]0x901A + [char]0x8FC7 + ' Vibe Coding ' + [char]0x6253 + [char]0x5F00
$newSession         = [char]0x65B0 + [char]0x5EFA + [char]0x4F1A + [char]0x8BDD + ' (claude)'
$resumeSession      = [char]0x6062 + [char]0x590D + [char]0x4F1A + [char]0x8BDD + ' (claude -c)'
$newCodexSession    = [char]0x65B0 + [char]0x5EFA + [char]0x4F1A + [char]0x8BDD + ' (codex)'
$resumeCodexSession = [char]0x6062 + [char]0x590D + [char]0x4F1A + [char]0x8BDD + ' (codex resume --last)'

$prefix = 'HKEY_CURRENT_USER\Software\Classes'

# ---- Output dir: next to this script by default (change here if you want elsewhere). ----
$outputDir = $PSScriptRoot
if (-not $outputDir) { $outputDir = Split-Path -Parent $MyInvocation.MyCommand.Path }
$addFile    = Join-Path $outputDir 'add-vibe-coding-menu.reg'
$removeFile = Join-Path $outputDir 'remove-vibe-coding-menu.reg'

# ---- Detect OS version (Win11 build >= 22000; most reliable signal). ----
$osBuild = 0
try {
    $osBuild = [int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuildNumber
} catch {
    $osBuild = [int][System.Environment]::OSVersion.Version.Build
}
$isWin11 = $osBuild -ge 22000
if ($isWin11) {
    Write-Host ("Detected: Windows 11 (Build {0}) - classic-menu patch WILL be included." -f $osBuild) -ForegroundColor Cyan
} else {
    Write-Host ("Detected: Windows 10 (Build {0}) - classic-menu patch SKIPPED (not needed)." -f $osBuild) -ForegroundColor Cyan
}

# ---- Build add .reg content ----
$lines = [System.Collections.ArrayList]@(
    'Windows Registry Editor Version 5.00'
    ''
)

if ($isWin11) {
    $lines.AddRange(@(
        '; ===== Windows 11 only: force classic context menu (skipped on Win10) ====='
        "[$prefix\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]"
        '@=""'
        ''
    ))
}

foreach ($base in @('Directory\Background\shell\ClaudeCode', 'Directory\shell\ClaudeCode')) {
    $fullPath = "$prefix\$base"
    $lines.AddRange(@(
        "[$fullPath]"
        "`"MUIVerb`"=`"$openMenu`""
        "`"subcommands`"=`"`""
        "`"Icon`"=`"cmd.exe`""
        ''
        "[$fullPath\shell\01open]"
        "@=`"$newSession`""
        ''
        "[$fullPath\shell\01open\command]"
        '@="cmd.exe /k \"pushd \"%V\" & claude\""'
        ''
        "[$fullPath\shell\02resume]"
        "@=`"$resumeSession`""
        ''
        "[$fullPath\shell\02resume\command]"
        '@="cmd.exe /k \"pushd \"%V\" & claude -c\""'
        ''
        "[$fullPath\shell\03codex]"
        "@=`"$newCodexSession`""
        ''
        "[$fullPath\shell\03codex\command]"
        '@="cmd.exe /k \"pushd \"%V\" & codex\""'
        ''
        "[$fullPath\shell\04codexresume]"
        "@=`"$resumeCodexSession`""
        ''
        "[$fullPath\shell\04codexresume\command]"
        '@="cmd.exe /k \"pushd \"%V\" & codex resume --last\""'
        ''
    ))
}

[System.IO.File]::WriteAllText($addFile, ($lines -join "`r`n"), [System.Text.Encoding]::Unicode)

# ---- Build remove .reg content (mirrors add, so cleanup is clean) ----
$removeLines = [System.Collections.ArrayList]@(
    'Windows Registry Editor Version 5.00'
    ''
)
if ($isWin11) {
    $removeLines.AddRange(@(
        "[-$prefix\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]"
        "[-$prefix\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}]"
        ''
    ))
}
$removeLines.AddRange(@(
    "[-$prefix\Directory\Background\shell\ClaudeCode]"
    "[-$prefix\Directory\shell\ClaudeCode]"
    ''
))

[System.IO.File]::WriteAllText($removeFile, ($removeLines -join "`r`n"), [System.Text.Encoding]::Unicode)

Write-Host "Generated:" -ForegroundColor Green
Write-Host "  - $addFile"
Write-Host "  - $removeFile"
Write-Host ""
Write-Host "Next: double-click add-vibe-coding-menu.reg to import; remove-vibe-coding-menu.reg to uninstall." -ForegroundColor Yellow
