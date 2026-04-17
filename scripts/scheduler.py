#!/usr/bin/env python3
#===============================================
# Claude Backup - Windows 任务计划程序设置
# 设置每天 04:00 自动执行备份
#===============================================

import os
import sys
import subprocess
import xml.etree.ElementTree as ET
from datetime import datetime

# 配置
BACKUP_SCRIPT = r"D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge\04-系统文档\工具指南\Claude 使用\Claude-Backup\scripts\sync.sh"
GIT_BASH_PATH = r"D:\Software\Git\bin\bash.exe"  # 根据实际安装路径调整
TASK_NAME = "ClaudeBackup_Daily"

def create_task_xml():
    """创建任务计划 XML"""
    # 创建任务定义
    task = ET.Element("Task")
    task.set("version", "1.2")
    task.set("xmlns", "http://schemas.microsoft.com/windows/2004/02/mit/task")

    # 注册信息
    registration = ET.SubElement(task, "RegistrationInfo")
    ET.SubElement(registration, "Description").text = "Claude Code 配置每日备份"
    ET.SubElement(registration, "Author").text = "Claude Backup System"

    # 触发器 - 每天 04:00
    triggers = ET.SubElement(task, "Triggers")
    calendar = ET.SubElement(triggers, "CalendarTrigger")
    ET.SubElement(calendar, "StartBoundary").text = f"{datetime.now().strftime('%Y-%m-%d')}T04:00:00"
    ET.SubElement(calendar, "Enabled").text = "true"
    schedule = ET.SubElement(calendar, "ScheduleByDay")
    ET.SubElement(schedule, "DaysInterval").text = "1"

    # 操作 - 执行 bash 脚本
    actions = ET.SubElement(task, "Actions")
    exec_action = ET.SubElement(actions, "Exec")
    ET.SubElement(exec_action, "Command").text = GIT_BASH_PATH
    ET.SubElement(exec_action, "Arguments").text = f'--login -i "{BACKUP_SCRIPT}"'

    # 设置
    settings = ET.SubElement(task, "Settings")
    ET.SubElement(settings, "MultipleInstancesPolicy").text = "IgnoreNew"
    ET.SubElement(settings, "DisallowStartIfOnBatteries").text = "false"
    ET.SubElement(settings, "StopIfGoingOnBatteries").text = "false"
    ET.SubElement(settings, "AllowHardTerminate").text = "true"
    ET.SubElement(settings, "StartWhenAvailable").text = "true"
    ET.SubElement(settings, "RunOnlyIfNetworkAvailable").text = "false"
    ET.SubElement(settings, "IdleSettings").text = ""
    ET.SubElement(settings, "AllowStartOnDemand").text = "true"
    ET.SubElement(settings, "Enabled").text = "true"
    ET.SubElement(settings, "Hidden").text = "false"
    ET.SubElement(settings, "RunOnlyIfIdle").text = "false"
    ET.SubElement(settings, "WakeToRun").text = "false"
    ET.SubElement(settings, "ExecutionTimeLimit").text = "PT1H"
    ET.SubElement(settings, "Priority").text = "7"

    return task

def setup_scheduled_task():
    """设置 Windows 任务计划"""
    print("=" * 50)
    print("  Claude Backup - 任务计划设置")
    print("=" * 50)

    # 检查 Git Bash 是否存在
    if not os.path.exists(GIT_BASH_PATH):
        print(f"[警告] Git Bash 未找到: {GIT_BASH_PATH}")
        print("请安装 Git 或修改脚本中的 GIT_BASH_PATH")

        # 尝试查找 Git Bash
        common_paths = [
            r"C:\Program Files\Git\bin\bash.exe",
            r"C:\Program Files (x86)\Git\bin\bash.exe",
        ]
        for path in common_paths:
            if os.path.exists(path):
                print(f"找到 Git Bash: {path}")
                global GIT_BASH_PATH
                GIT_BASH_PATH = path
                break

    # 检查备份脚本
    if not os.path.exists(BACKUP_SCRIPT):
        print(f"[错误] 备份脚本不存在: {BACKUP_SCRIPT}")
        return False

    print(f"\n[配置]")
    print(f"  任务名称: {TASK_NAME}")
    print(f"  执行时间: 每天 04:00")
    print(f"  脚本路径: {BACKUP_SCRIPT}")
    print(f"  Git Bash: {GIT_BASH_PATH}")

    # 创建任务
    print(f"\n[1/3] 删除旧任务...")
    subprocess.run(
        f'schtasks /Delete /TN "{TASK_NAME}" /F',
        shell=True,
        capture_output=True
    )

    print(f"[2/3] 创建新任务...")
    # 使用 schtasks 命令创建任务
    cmd = f'''
    schtasks /Create /SC DAILY /ST 04:00 /TN "{TASK_NAME}" /TR "\\"{GIT_BASH_PATH}\\" --login -i \\"{BACKUP_SCRIPT}\\"" /F
    '''
    result = subprocess.run(cmd, shell=True, capture_output=True, text=True)

    if result.returncode == 0:
        print(f"[3/3] 任务创建成功!")
        print("\n[完成] 定时备份任务已设置")
        print(f"  每天 04:00 自动执行备份")
        return True
    else:
        print(f"[错误] 任务创建失败: {result.stderr}")
        return False

def show_task_info():
    """显示任务信息"""
    print("\n" + "=" * 50)
    print("  当前任务状态")
    print("=" * 50)

    result = subprocess.run(
        f'schtasks /Query /TN "{TASK_NAME}" /FO LIST',
        shell=True,
        capture_output=True,
        text=True
    )

    if result.returncode == 0:
        print(result.stdout)
    else:
        print("[提示] 任务未创建或不存在")

def main():
    if "--show" in sys.argv:
        show_task_info()
    elif "--setup" in sys.argv or "--install" in sys.argv:
        setup_scheduled_task()
    elif "--remove" in sys.argv or "--uninstall" in sys.argv:
        print(f"删除任务: {TASK_NAME}")
        subprocess.run(
            f'schtasks /Delete /TN "{TASK_NAME}" /F',
            shell=True
        )
        print("任务已删除")
    else:
        print("Claude Backup - 任务计划管理")
        print("\n用法:")
        print("  python scheduler.py --setup    # 设置定时任务")
        print("  python scheduler.py --show     # 查看任务状态")
        print("  python scheduler.py --remove  # 删除定时任务")

if __name__ == "__main__":
    main()
