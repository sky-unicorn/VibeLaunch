# Export current ClaudeCode registry entries to a .reg file with UTF-16LE BOM
$openMenu = [char]0x901A + [char]0x8FC7 + ' Vibe Coding ' + [char]0x6253 + [char]0x5F00
$newSession = [char]0x65B0 + [char]0x5EFA + [char]0x4F1A + [char]0x8BDD + ' (claude)'
$resumeSession = [char]0x6062 + [char]0x590D + [char]0x4F1A + [char]0x8BDD + ' (claude -c)'

$lines = @(
    'Windows Registry Editor Version 5.00'
    ''
    '; === Vibe Coding right-click menu ==='
    ''
    '[HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]'
    '@=""'
    ''
)

foreach ($base in @('Directory\Background\shell\ClaudeCode', 'Directory\shell\ClaudeCode')) {
    $escaped = $base -replace '\\', '\\'
    $lines += @(
        "[$base]"
        "`"MUIVerb`"=`"$openMenu`""
        "`"subcommands`"=`"`""
        "`"Icon`"=`"cmd.exe`""
        ''
        "[$base\shell\01open]"
        "@=`"$newSession`""
        ''
        "[$base\shell\01open\command]"
        '@="cmd.exe /k \"pushd \"%V\" & claude\""'
        ''
        "[$base\shell\02resume]"
        "@=`"$resumeSession`""
        ''
        "[$base\shell\02resume\command]"
        '@="cmd.exe /k \"pushd \"%V\" & claude -c\""'
        ''
    )
}

$content = $lines -join "`r`n"
[System.IO.File]::WriteAllText(
    'C:\Users\liuti\Desktop\222\add-vibe-coding-menu.reg',
    $content,
    [System.Text.Encoding]::Unicode
)
Write-Host 'Reg file generated!'
