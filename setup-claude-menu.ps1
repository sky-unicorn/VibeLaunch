$openMenu = [char]0x901A + [char]0x8FC7 + ' Vibe Coding ' + [char]0x6253 + [char]0x5F00
$newSession = [char]0x65B0 + [char]0x5EFA + [char]0x4F1A + [char]0x8BDD + ' (claude)'
$resumeSession = [char]0x6062 + [char]0x590D + [char]0x4F1A + [char]0x8BDD + ' (claude -c)'
$newCodexSession = [char]0x65B0 + [char]0x5EFA + [char]0x4F1A + [char]0x8BDD + ' (codex)'
$resumeCodexSession = [char]0x6062 + [char]0x590D + [char]0x4F1A + [char]0x8BDD + ' (codex resume --last)'
$prefix = 'HKEY_CURRENT_USER\Software\Classes'

$lines = [System.Collections.ArrayList]@(
    'Windows Registry Editor Version 5.00'
    ''
    "[$prefix\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]"
    '@=""'
    ''
)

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
    ))
}

[System.IO.File]::WriteAllText(
    'C:\Users\liuti\Desktop\222\add-vibe-coding-menu.reg',
    ($lines -join "`r`n"),
    [System.Text.Encoding]::Unicode
)

# Remove file
$removeLines = @(
    'Windows Registry Editor Version 5.00'
    ''
    "[-$prefix\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]"
    "[-$prefix\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}]"
    ''
    "[-$prefix\Directory\Background\shell\ClaudeCode]"
    "[-$prefix\Directory\shell\ClaudeCode]"
    ''
)
[System.IO.File]::WriteAllText(
    'C:\Users\liuti\Desktop\222\remove-vibe-coding-menu.reg',
    ($removeLines -join "`r`n"),
    [System.Text.Encoding]::Unicode
)

Write-Host 'Done!'
