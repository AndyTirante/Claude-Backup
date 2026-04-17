---
name: claude-hook-notifier-fix
description: Claude Code Windows推送通知Hook修复工具 - 当用户提到hook不工作、推送不出来、通知没收到等问题时自动触发。提供问题诊断步骤、修复脚本和配置说明，快速恢复Windows通知推送功能。
---

# Claude Code Windows通知Hook修复

## 问题诊断步骤

### 1. 检查Hook配置文件

检查 `C:\Users\andys\.claude\settings.json` 中的hooks配置：

```json
"hooks": {
  "Stop": [...],
  "PermissionRequest": [...],
  "PreToolUse": [...]
}
```

### 2. 检查Hook脚本是否存在

检查以下文件是否存在：
- `C:\Users\andys\.claude\hooks\claude-notifier-on-stop.ps1`
- `C:\Users\andys\.claude\hooks\claude-notifier-on-permission.ps1`
- `C:\Users\andys\.claude\hooks\claude-notifier-on-question.ps1`

### 3. 检查配置文件

检查 `C:\Users\andys\.claude\hooks\claude-notifier-config.json`：

```json
{
  "taskCompleted": { "level": "sound+popup", "sound": "tada" },
  "needsPermission": { "level": "sound+popup", "sound": "notify" },
  "asksQuestion": { "level": "sound+popup", "sound": "chimes" }
}
```

### 4. 检查mute标志

检查是否存在 `C:\Users\andys\.claude\hooks\claude-notifier-muted` 文件，如果存在则删除。

### 5. 手动测试脚本

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Users\andys\.claude\hooks\claude-notifier-on-stop.ps1"
```

## 常见问题与修复

### 问题1：音效文件不存在

**症状**：配置了不存在的音效名称（如Hero/Glass/Funk）

**修复**：使用Windows系统存在的音效：
- `tada` - 任务完成
- `notify` - 需要权限
- `chimes` - 询问问题
- `ding` - 其他提示

### 问题2：stdin数据读取失败

**症状**：Hook脚本依赖stdin传递JSON数据，但PowerShell执行方式导致数据丢失

**修复**：使用简化版脚本，不依赖stdin，直接按配置发送通知

### 问题3：编码问题

**症状**：PowerShell解析报错，提示字符串引号问题

**修复**：确保脚本使用UTF-8编码，避免中文注释和特殊字符

## 修复后的脚本模板

### claude-notifier-on-stop.ps1 (v4)

```powershell
# Claude Notifier - Stop hook (PowerShell, v4)
$ErrorActionPreference = 'SilentlyContinue'

$hooksDir = Join-Path ($env:USERPROFILE) '.claude' 'hooks'
$muteFlag = Join-Path $hooksDir 'claude-notifier-muted'
$configFile = Join-Path $hooksDir 'claude-notifier-config.json'

if (Test-Path $muteFlag) { exit 0 }

$config = $null
try { $config = Get-Content $configFile -Raw | ConvertFrom-Json } catch {}

$level = 'sound+popup'
if ($config -and $config.taskCompleted) {
    $level = $config.taskCompleted.level
}
if (-not $level) { $level = 'sound+popup' }

$soundName = 'tada'
if ($config -and $config.taskCompleted -and $config.taskCompleted.sound) {
    $soundName = $config.taskCompleted.sound
}

if ($level -eq 'off') { exit 0 }

$winSounds = @{
    'tada' = 'C:\Windows\Media\tada.wav'
    'chimes' = 'C:\Windows\Media\chimes.wav'
    'notify' = 'C:\Windows\Media\notify.wav'
    'ding' = 'C:\Windows\Media\ding.wav'
    'chord' = 'C:\Windows\Media\chord.wav'
}

$soundPath = 'C:\Windows\Media\tada.wav'
if ($winSounds.ContainsKey($soundName)) {
    $soundPath = $winSounds[$soundName]
}

$message = 'Claude done'
$playSound = ($level -eq 'sound+popup') -or ($level -eq 'sound')
$showPopup = ($level -eq 'sound+popup') -or ($level -eq 'popup')

if ($playSound) {
    try {
        if (Test-Path $soundPath) {
            (New-Object Media.SoundPlayer $soundPath).PlaySync()
        } else {
            [console]::Beep(800, 300)
        }
    } catch {}
}

if ($showPopup) {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $n = New-Object System.Windows.Forms.NotifyIcon
        $n.Icon = [System.Drawing.SystemIcons]::Information
        $n.Visible = $true
        $n.ShowBalloonTip(3000, 'Claude Notifier', $message, [System.Windows.Forms.ToolTipIcon]::None)
        Start-Sleep -Milliseconds 500
        $n.Dispose()
    } catch {}
}

try {
    $sigFile = Join-Path $hooksDir 'claude-signal'
    Set-Content -Path $sigFile -Value "done" -NoNewline
} catch {}
```

### claude-notifier-config.json

```json
{
  "taskCompleted": {
    "level": "sound+popup",
    "sound": "tada"
  },
  "needsPermission": {
    "level": "sound+popup",
    "sound": "notify"
  },
  "asksQuestion": {
    "level": "sound+popup",
    "sound": "chimes"
  }
}
```

## 配置说明

### 通知级别

- `off` - 关闭通知
- `sound` - 只播放音效
- `popup` - 只显示气泡通知
- `sound+popup` - 两者都启用

### 可用音效

| 名称 | 路径 |
|------|------|
| tada | C:\Windows\Media\tada.wav |
| chimes | C:\Windows\Media\chimes.wav |
| notify | C:\Windows\Media\notify.wav |
| ding | C:\Windows\Media\ding.wav |
| chord | C:\Windows\Media\chord.wav |

### Hook触发条件

- **Stop**: Claude完成任务时触发
- **PermissionRequest**: 需要用户授权时触发
- **PreToolUse (AskUserQuestion)**: Claude询问用户问题时触发

## 快速修复命令

如果问题仍然存在，按顺序执行：

1. 删除mute标志：`Remove-Item C:\Users\andys\.claude\hooks\claude-notifier-muted -ErrorAction SilentlyContinue`

2. 重新加载配置：重启Claude Code

3. 测试脚本：`powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Users\andys\.claude\hooks\claude-notifier-on-stop.ps1"`