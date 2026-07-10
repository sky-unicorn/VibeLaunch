$content = @'
Windows Registry Editor Version 5.00

; 清理旧的单级菜单项
[-HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode]
[-HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode]

; 恢复 Win11 经典右键菜单
[HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]
@=""

; ========== 文件夹空白处右键 ==========
[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode]
"MUIVerb"="通过 Vibe Coding 打开"
"subcommands"=""
"Icon"="cmd.exe"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell]

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\01open]
@="新建会话 (claude)"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\01open\command]
@="cmd.exe /k \"pushd \"%V\" & claude\""

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\02resume]
@="恢复会话 (claude -c)"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\02resume\command]
@="cmd.exe /k \"pushd \"%V\" & claude -c\""
[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\03codex]
@="新建会话 (codex)"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\03codex\command]
@="cmd.exe /k \"pushd \"%V\" & codex\""

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\04codexresume]
@="恢复会话 (codex resume --last)"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode\shell\04codexresume\command]
@="cmd.exe /k \"pushd \"%V\" & codex resume --last\""

; ========== 文件夹上右键 ==========
[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode]
"MUIVerb"="通过 Vibe Coding 打开"
"subcommands"=""
"Icon"="cmd.exe"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell]

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\01open]
@="新建会话 (claude)"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\01open\command]
@="cmd.exe /k \"pushd \"%V\" & claude\""

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\02resume]
@="恢复会话 (claude -c)"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\02resume\command]
@="cmd.exe /k \"pushd \"%V\" & claude -c\""
[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\03codex]
@="新建会话 (codex)"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\03codex\command]
@="cmd.exe /k \"pushd \"%V\" & codex\""

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\04codexresume]
@="恢复会话 (codex resume --last)"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode\shell\04codexresume\command]
@="cmd.exe /k \"pushd \"%V\" & codex resume --last\""
'@
[System.IO.File]::WriteAllText("C:\Users\liuti\Desktop\222\add-vibe-coding-menu.reg", $content, [System.Text.Encoding]::Unicode)
Write-Output "Done"
