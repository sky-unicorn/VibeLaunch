$content = @"
Windows Registry Editor Version 5.00

; 移除右键菜单
[-HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]
[-HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}]
[-HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\ClaudeCode]
[-HKEY_CURRENT_USER\Software\Classes\Directory\shell\ClaudeCode]
"@
[System.IO.File]::WriteAllText("C:\Users\liuti\Desktop\222\remove-vibe-coding-menu.reg", $content, [System.Text.Encoding]::Unicode)
Write-Output "remove-reg Done"
