---
name: pane-zellij-manager
description: Zellij 终端多路复用器 Pane 管理工具 - 自动识别当前 Claude Code 所在 pane/tab，向同 tab 下所有 panes 发送命令（启动 Claude、回填输入等）。用于多 Claude 并行协作场景。
---

# Zellij Pane 管理器

## 概述

本 skill 用于管理 Zellij 终端多路复用器中的 panes。

**核心能力**：
1. 自动识别当前 Claude Code 所在的 pane ID
2. 查询该 pane 所属的 tab 及 tab 下所有终端 panes
3. 向指定 pane 或所有 tab panes 发送命令
4. 监控 pane 执行状态，任务完成后发送通知

## 核心 API

| 操作 | 命令 |
|------|------|
| 列出所有 pane（JSON） | `zellij action list-panes --json` |
| 读取 pane 内容 | `zellij action dump-screen --pane-id <ID> --full` |
| 向 pane 粘贴文本 | `zellij action paste --pane-id <ID> "<text>"` |
| 向 pane 发送按键 | `zellij action send-keys --pane-id <ID> "<key>"` |
| 实时订阅 pane 事件 | `zellij subscribe --pane-id <ID> --format json` |
| 聚焦指定 pane | `zellij action focus-pane-id <ID>` |

## 标准操作流程

### 步骤 1：获取当前 pane ID

```bash
echo "当前 pane ID: $ZELLIJ_PANE_ID"
```

### 步骤 2：查询所属 tab

```powershell
$result = & zellij action list-panes --json | ConvertFrom-Json
$myPane = $result | Where-Object { $_.id -eq $env:ZELLIJ_PANE_ID -and -not $_.is_plugin }
$tabId = $myPane.tab_id
$tabName = $myPane.tab_name
Write-Host "pane $env:ZELLIJ_PANE_ID 属于 Tab: [$tabName] (tab_id=$tabId)"
```

### 步骤 3：列出该 tab 下所有终端 panes

```powershell
$result = & zellij action list-panes --json | ConvertFrom-Json
$myPane = $result | Where-Object { $_.id -eq $env:ZELLIJ_PANE_ID -and -not $_.is_plugin }
$tabId = $myPane.tab_id

Write-Host "Tab [$($myPane.tab_name)] 下的所有终端 panes:"
$result | Where-Object { $_.tab_id -eq $tabId -and -not $_.is_plugin } | ForEach-Object {
    $foc = if ($_.is_focused) { "[当前]" } else { "" }
    Write-Host "$foc id=$($_.id) title=$($_.title)"
}
```

## 常用场景

### 场景 1：向同 tab 所有 cmd.exe panes 发送 Claude 启动命令

```bash
# 获取当前 pane 和 tab 信息
MY_PANE_ID=$ZELLIJ_PANE_ID

# 找出同 tab 下所有非 Claude Code 的终端 panes
zellij action list-panes --json | python -c "
import sys, json
data = json.load(sys.stdin)
my_pane = next((p for p in data if p['id'] == $MY_PANE_ID and not p['is_plugin']), None)
if not my_pane:
    print('当前 pane 未找到')
    sys.exit(1)

tab_id = my_pane['tab_id']
for p in data:
    if p['tab_id'] == tab_id and not p['is_plugin'] and 'Claude' not in p['title']:
        print(f\"启动 pane {p['id']}: {p['title']}\")
        # 发送 claude 命令
"
```

### 场景 2：批量启动 Claude（PowerShell）

```powershell
# 1. 获取当前 pane 信息
$result = & zellij action list-panes --json | ConvertFrom-Json
$myPane = $result | Where-Object { $_.id -eq $env:ZELLIJ_PANE_ID -and -not $_.is_plugin }
$tabId = $myPane.tab_id

# 2. 找出需要启动的 panes
$targetPanes = $result | Where-Object {
    $_.tab_id -eq $tabId -and
    -not $_.is_plugin -and
    $_.title -notmatch "Claude"
}

# 3. 发送命令
foreach ($p in $targetPanes) {
    Write-Host "启动 pane $($p.id): $($p.title)"
    & zellij action paste --pane-id $p.id "claude"
    Start-Sleep -Milliseconds 300
    & zellij action send-keys --pane-id $p.id "Enter"
    Start-Sleep -Milliseconds 500
}
```

### 场景 3：监控 pane 执行状态（完成后通知）

```bash
#!/bin/bash
# Zellij Pane 监控脚本
# 用法: bash ~/.zellij_monitor.sh <pane_id>

PANE_ID=${1:-14}

while true; do
    exited=$(zellij action list-panes --json | grep -o "\"id\": $PANE_ID[^\}]*\"exited\": \w*" | grep -o 'exited: \w*')

    if echo "$exited" | grep -q "true"; then
        echo "[$(date)] Pane $PANE_ID 执行完成！"
        break
    elif echo "$exited" | grep -q "not_found"; then
        echo "Pane $PANE_ID 未找到"
        break
    fi
    sleep 3
done
```

### 场景 4：PowerShell 轮询通知（Windows）

```powershell
# 监控 pane 14，完成后弹窗通知
powershell -c "while(1){$p=(zellij action list-panes --json)|ConvertFrom-Json|?{$_.id -eq 14};if($p.exited){Add-Type -AssemblyName System.Windows.Forms;$ni=New-Object System.Windows.Forms.NotifyIcon;$ni.Icon=[System.Drawing.SystemIcons]::Info;$ni.BalloonTipTitle='Zellij';$ni.BalloonTipText='Pane 14 done';$ni.Visible=$true;$ni.ShowBalloonTip(10000);Start-Sleep 11;$ni.Dispose();break}Start-Sleep 3}"
```

## 处理 Claude Code 信任确认

新启动的 Claude Code 会询问是否信任当前目录，需要自动处理：

```powershell
# 等待信任提示出现，然后发送 "1" + Enter
Start-Sleep -Seconds 2
$content = & zellij action dump-screen --pane-id $p.id --full
if ($content -match "trust|I trust|Yes") {
    & zellij action send-keys --pane-id $p.id "1"
    & zellij action send-keys --pane-id $p.id "Enter"
    Write-Host "已确认信任"
}
```

## 最佳实践

1. **识别顺序**：始终先 `$ZELLIJ_PANE_ID` 确认自身位置，再向外扩展
2. **过滤插件**：使用 `-not $_.is_plugin` 排除系统插件 panes
3. **防抖间隔**：批量发送命令时，每次操作间隔 300-500ms
4. **信任确认**：新启动 Claude 后，记得处理首次信任询问
5. **编码处理**：Windows PowerShell 输出中文时，可能需要 `chcp 65001`

## 注意事项

- `$ZELLIJ_PANE_ID` 仅在 Claude Code 运行在 Zellij pane 内时有效
- Zellij JSON 输出中的 pane `id` 可能与 tab 内显示的编号不同，需用 `$ZELLIJ_PANE_ID` 精确匹配
- `is_plugin: true` 的 panes 是 Zellij 内置插件（session manager、link 等），不可发送命令
