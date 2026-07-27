# setup-claude-menu.ps1
# VibeLaunch - generate add / remove .reg files for the "Open with Vibe Coding" context menu.
#
# Auto-detects:
#   - Windows 10 vs Windows 11 (Win11 gets classic-menu patch)
#   - Whether `claude` (Claude Code) and/or `codex` (Codex CLI) are on PATH.
#     Only menu items for installed tools are generated.
#     If neither is found, the script exits with an error.
#   - Which terminal to launch: prefers PowerShell 7+ (pwsh.exe), then
#     Windows PowerShell 5.1 (powershell.exe), and only falls back to
#     cmd.exe when no PowerShell is available.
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

# ---- Detect installed tools ----
$hasClaude = $null -ne (Get-Command 'claude' -ErrorAction SilentlyContinue)
$hasCodex  = $null -ne (Get-Command 'codex'  -ErrorAction SilentlyContinue)

Write-Host ''
if ($hasClaude) {
    Write-Host '[OK]  claude  (Claude Code) - detected on PATH' -ForegroundColor Green
} else {
    Write-Host '[--]  claude  (Claude Code) - NOT found on PATH, skipping' -ForegroundColor Yellow
}
if ($hasCodex) {
    Write-Host '[OK]  codex   (Codex CLI)   - detected on PATH' -ForegroundColor Green
} else {
    Write-Host '[--]  codex   (Codex CLI)   - NOT found on PATH, skipping' -ForegroundColor Yellow
}
Write-Host ''

if (-not $hasClaude -and -not $hasCodex) {
    Write-Host 'ERROR: Neither claude nor codex was found on PATH.' -ForegroundColor Red
    Write-Host 'Please install at least one of:' -ForegroundColor Red
    Write-Host '  - Claude Code:  npm install -g @anthropic-ai/claude-code' -ForegroundColor Red
    Write-Host '  - Codex CLI:    npm install -g @openai/codex' -ForegroundColor Red
    Write-Host ''
    Write-Host 'No .reg files generated.' -ForegroundColor Red
    exit 1
}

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

# ---- Detect terminal: prefer PowerShell 7+ (pwsh), then Windows PowerShell 5.1
#      (powershell.exe, built into Win10/11), fall back to cmd.exe only when
#      neither PowerShell is present. ----
$pwshCmd  = Get-Command 'pwsh'       -ErrorAction SilentlyContinue
$winPsCmd = Get-Command 'powershell' -ErrorAction SilentlyContinue

if ($pwshCmd) {
    $termExe  = 'pwsh.exe'
    $termKind = 'pwsh'        # PowerShell 7+ style
} elseif ($winPsCmd) {
    $termExe  = 'powershell.exe'
    $termKind = 'powershell'  # Windows PowerShell 5.1 style (same CLI flags)
} else {
    $termExe  = 'cmd.exe'
    $termKind = 'cmd'
}

switch ($termKind) {
    'pwsh'       { $termLabel = 'PowerShell 7+ (pwsh.exe)' }
    'powershell' { $termLabel = 'Windows PowerShell 5.1 (powershell.exe)' }
    'cmd'        { $termLabel = 'Command Prompt (cmd.exe) - PowerShell NOT found' }
}
Write-Host ("Terminal: {0}" -f $termLabel) -ForegroundColor Cyan

# ---- Build the menu command line for a given tool, using the detected terminal. ----
#   CMD : cmd.exe /k "pushd "%V" & <tool>"
#   PS  : <exe> -NoExit -Command "Set-Location -LiteralPath '%V'; <tool>"
# The raw command is then escaped for .reg (backslash -> \\, double-quote -> \").
function New-ToolCommand([string]$tool) {
    if ($termKind -eq 'cmd') {
        $raw = "cmd.exe /k `"pushd `"%V`" & $tool`""
    } else {
        $raw = "$termExe -NoExit -Command `"Set-Location -LiteralPath '%V'; $tool`""
    }
    $esc = $raw -replace '\\', '\\' -replace '"', '\"'
    return '@="' + $esc + '"'
}

# ---- Build the list of sub-menu items based on what is installed ----
$subItems = [System.Collections.ArrayList]@()
$seq = 1

if ($hasClaude) {
    $key = '{0:D2}open' -f $seq
    $subItems.AddRange(@(
        @{ Key = $key; Label = $newSession;         Command = (New-ToolCommand 'claude') }
    ))
    $seq++
    $key = '{0:D2}resume' -f $seq
    $subItems.AddRange(@(
        @{ Key = $key; Label = $resumeSession;      Command = (New-ToolCommand 'claude -c') }
    ))
    $seq++
}

if ($hasCodex) {
    $key = '{0:D2}codex' -f $seq
    $subItems.AddRange(@(
        @{ Key = $key; Label = $newCodexSession;     Command = (New-ToolCommand 'codex') }
    ))
    $seq++
    $key = '{0:D2}codexresume' -f $seq
    $subItems.AddRange(@(
        @{ Key = $key; Label = $resumeCodexSession;  Command = (New-ToolCommand 'codex resume --last') }
    ))
    $seq++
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
        "`"Icon`"=`"$termExe`""
        ''
    ))

    foreach ($item in $subItems) {
        $lines.AddRange(@(
            "[$fullPath\shell\$($item.Key)]"
            "@=`"$($item.Label)`""
            ''
            "[$fullPath\shell\$($item.Key)\command]"
            $item.Command
            ''
        ))
    }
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

# ---- Summary ----
Write-Host ''
Write-Host 'Generated:' -ForegroundColor Green
Write-Host "  - $addFile"
Write-Host "  - $removeFile"
Write-Host ''
Write-Host 'Menu items included:' -ForegroundColor Green
foreach ($item in $subItems) {
    Write-Host "  - $($item.Label)"
}
Write-Host ''
Write-Host 'Next: double-click add-vibe-coding-menu.reg to import; remove-vibe-coding-menu.reg to uninstall.' -ForegroundColor Yellow
