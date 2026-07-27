# VibeLaunch

> 在 Windows 资源管理器右键菜单中一键启动 AI 编码助手（Claude Code / Codex）。

VibeLaunch 通过修改 Windows 注册表，为资源管理器添加一个名为「**通过 Vibe Coding 打开**」的级联（子）菜单。右键文件夹的空白处或右键某个文件夹，即可在当前目录下打开命令行并直接运行 Claude Code 或 Codex，无需手动 `cd` 切换目录。

适用于 Windows 10 / Windows 11。

---

## ✨ 功能特性

- 🖱️ **右键即用**：在任意文件夹的空白处或文件夹本身上右键，展开菜单即可启动。
- 🧠 **双引擎支持**：
  - **Claude Code**（Anthropic）—— 新建会话 / 恢复上次会话（`claude -c`）
  - **Codex**（OpenAI）—— 新建会话 / 恢复上次会话（`codex resume --last`）
- 🔍 **按需生成菜单项**：生成脚本会检测 `claude` 和 `codex` 是否在 PATH 中，**只为已安装的工具生成对应子菜单**。只装 Claude 就只出现 Claude 的菜单项，只装 Codex 同理；两者都未安装则直接报错退出，不生成任何菜单。
- 🖥️ **智能终端**：右键启动时**优先用 PowerShell 打开**——先找 `pwsh.exe`（PowerShell 7+），再找 `powershell.exe`（Windows PowerShell 5.1，Win10/11 自带），两者都不可用时才回退到 `cmd.exe`。PowerShell 下用 `Set-Location -LiteralPath '%V'` 定位目录，对含空格/特殊字符的路径更稳。
- 🪟 **强制经典菜单**：自动应用 Windows 11 经典右键菜单补丁（CLSID `{86ca1aa0-...}`），绕过「显示更多选项」，让自定义菜单默认可见。
- 🔁 **一键卸载**：附带 `remove` 脚本，干净还原所有注册表项。
- 🔧 **脚本化生成**：所有 `.reg` 文件均由 PowerShell 脚本动态生成，便于按需定制菜单项。

---

## 📦 项目结构

```
VibeLaunch/
├── add-vibe-coding-menu.reg     # 【安装】添加「Vibe Coding」级联右键菜单（Claude + Codex）
├── remove-vibe-coding-menu.reg  # 【卸载】移除上述菜单并还原经典菜单补丁
├── setup-claude-menu.ps1        # 生成完整版 add 菜单（Claude + Codex，4 个子项）★ 主脚本
├── gen-reg.ps1                  # 生成精简版 add / remove 菜单（仅 Claude，2 个子项）
├── gen-reg-backup.ps1           # 生成精简版 add 菜单（仅 Claude）
├── gen-remove.ps1               # 生成精简版 remove 菜单（仅 Claude）
└── README.md
```

> 注：仓库中已提交的 `add-vibe-coding-menu.reg` 与 `setup-claude-menu.ps1` 生成结果一致，为**完整版**（含 Codex）。
> `gen-reg*.ps1` 系列脚本生成的是**精简版**（仅 Claude），保留作历史/备选方案。

---

## 🚀 快速开始

### 方式一：直接导入 `.reg`（推荐，最简单）

1. 确保已安装 Claude Code 和 / 或 Codex CLI（见 [前置要求](#-前置要求)）。
2. 双击 `add-vibe-coding-menu.reg`，在弹出的确认框中点击「是」。
3. 在任意文件夹空白处右键 → 展开「**通过 Vibe Coding 打开**」→ 选择要启动的工具。

卸载时双击 `remove-vibe-coding-menu.reg` 即可。

### 方式二：通过 PowerShell 脚本生成（可定制）

```powershell
# 生成完整版菜单（Claude + Codex）
powershell -ExecutionPolicy Bypass -File .\setup-claude-menu.ps1
```

脚本会**自动识别当前系统**：
- **操作系统**：
  - **Windows 11**：生成的 `.reg` 包含经典右键菜单补丁（CLSID `{86ca1aa0-…}`），让自定义菜单默认可见。
  - **Windows 10**：自动**跳过**该补丁（Win10 本就是经典菜单，无需此键），生成的 `.reg` 干净无残留。
- **已安装工具**：检测 `claude` / `codex` 是否在 PATH 中，只为已安装的工具生成对应子项；两者都未安装时报错退出。
- **启动终端**：优先 `pwsh.exe`（PowerShell 7+），其次 `powershell.exe`（5.1），都没有时才用 `cmd.exe`；选中的终端决定菜单命令的写法与图标。

输出文件位于脚本同级目录（`add-vibe-coding-menu.reg` / `remove-vibe-coding-menu.reg`），随后按方式一导入即可。默认输出路径写在脚本里的 `$outputDir`，如需修改请改那里。

---

## 📋 菜单项说明

展开「通过 Vibe Coding 打开」后，出现的子项**取决于本机已安装哪些工具**。下表列出了完整情况；实际只会看到其中已安装工具对应的那几行：

| 菜单项 | 实际执行的命令（PowerShell 优先） | 需要安装 |
| --- | --- | --- |
| 新建会话 (claude) | `powershell.exe -NoExit -Command "Set-Location -LiteralPath '%V'; claude"` | Claude Code |
| 恢复会话 (claude -c) | `powershell.exe -NoExit -Command "Set-Location -LiteralPath '%V'; claude -c"` | Claude Code |
| 新建会话 (codex) | `powershell.exe -NoExit -Command "Set-Location -LiteralPath '%V'; codex"` | Codex CLI |
| 恢复会话 (codex resume --last) | `powershell.exe -NoExit -Command "Set-Location -LiteralPath '%V'; codex resume --last"` | Codex CLI |

> 上表为检测到 **PowerShell** 时的命令形式。命令前缀会随终端探测结果变化：
> - **PowerShell 7+（`pwsh.exe`）**：`pwsh.exe -NoExit -Command "Set-Location -LiteralPath '%V'; <工具>"`
> - **Windows PowerShell 5.1（`powershell.exe`）**：`powershell.exe -NoExit -Command "Set-Location -LiteralPath '%V'; <工具>"`
> - **无 PowerShell 时回退到 CMD**：`cmd.exe /k "pushd "%V" & <工具>"`

> 子菜单项的序号（`01`、`02`…）由生成脚本按检测到的工具**自动从 01 连续递增**，因此只装一个工具时不会出现跳号。

> `%V` 会被 Windows 替换为右键目标文件夹的路径；PowerShell 下由 `Set-Location -LiteralPath` 切到该目录，CMD 下由 `pushd` 切换。

菜单通过注册表注册到两个位置，覆盖两种右键场景：
- `Directory\Background\shell\ClaudeCode` —— 右键**文件夹空白处**
- `Directory\shell\ClaudeCode` —— 右键**文件夹本身**

---

## 🔧 前置要求

| 依赖 | 说明 | 安装方式 |
| --- | --- | --- |
| **操作系统** | Windows 10 / Windows 11 | — |
| **PowerShell** | 既是右键启动的**首选终端**（缺失时自动回退到 `cmd.exe`），也用于运行 `.ps1` 生成脚本 | Win10/11 自带 5.1 |
| **Claude Code CLI** | 命令 `claude` 需在 `PATH` 中 | `npm install -g @anthropic-ai/claude-code` |
| **Codex CLI** | 命令 `codex` 需在 `PATH` 中 | `npm install -g @openai/codex` |

> 只安装其中一个工具时，生成脚本会**只生成已安装工具对应的菜单项**；另一个工具的菜单项不会出现在注册表中，右键时也不可见。
> 两个工具都未安装时，脚本不会生成任何 `.reg`，而是直接输出错误提示并退出。

---

## 🧹 卸载

- **完整还原**：双击 `remove-vibe-coding-menu.reg`，将删除 `ClaudeCode` 菜单项并移除经典菜单补丁（恢复 Windows 11 默认精简右键）。
- **仅删菜单、保留经典右键**：编辑 `remove-vibe-coding-menu.reg`，删除其中针对 CLSID `{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}` 的两行 `-` 删除项后导入即可。

---

## ⚠️ 注意事项

- **修改注册表有风险**，导入前建议了解 `.reg` 文件内容。本项目仅写入上述明确的几个键，可随时通过 `remove` 脚本完整还原。
- 经典菜单补丁（CLSID `{86ca1aa0-...}`）会影响**所有**右键菜单的展示样式（全局生效），这是 Windows 11 社区广泛采用的方案；卸载脚本会一并还原。
- 生成脚本默认输出到**脚本同级目录**（不再是旧的 `Desktop\222\`）；如需更换，修改 `.ps1` 中的 `$outputDir` 变量即可。

---

## 📄 许可证

本项目仅供个人使用与学习交流。
