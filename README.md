# Claude Backup - AI工具配置备份中心

> 统一管理多主机、多AI工具的配置备份，支持定时同步

## 仓库地址

**GitHub**: https://github.com/AndyTirante/Claude-Backup

---

## 项目结构

```
Claude-Backup/
├── README.md                    # 本文件
├── PROJECT_CONFIG.md            # 项目配置文件
│
├── hosts/                       # 主机配置备份
│   └── DESKTOP-ANDY/           # 主机名
│       └── .claude/            # Claude Code 配置
│           ├── skills/         # 自定义 Skills
│           ├── plugins/        # 插件配置
│           │   ├── installed_plugins.json
│           │   ├── user-plugins/
│           │   └── claude-code-builder/
│           ├── agents/         # 自定义 Agents
│           └── memory/         # 记忆文件
│       └── mcp/               # MCP 配置 (config.json)
│
├── ai-tools/                   # AI工具配置
│   ├── claude/                 # Claude 系列
│   ├── openclaw/               # OpenClaw
│   └── harness/                # Harness
│
├── scripts/                    # 备份脚本
│   ├── backup.sh              # 备份脚本
│   ├── sync.sh                # 同步脚本
│   ├── scheduler.py           # Windows定时任务
│   └── install_deps.sh         # 依赖安装
│
├── sync/                       # 同步配置
│   ├── crontab.conf           # 定时任务配置
│   └── last_sync.log          # 最后同步记录
│
└── .claude/                   # 本仓库的 Claude 配置
    └── memory/                # 仓库记忆
```

---

## 主机列表

| 主机名 | 系统 | AI工具 | 最后同步 |
|--------|------|--------|----------|
| DESKTOP-ANDY | Windows 11 | Claude Code, OpenClaw, Harness | 2026-04-17 |

---

## AI工具支持

### Claude Code
- 配置文件: `~/.claude/`
- Skills: `~/.claude/skills/`
- Plugins: `~/.claude/plugins/`
- Agents: `~/.claude/agents/`
- Memory: `~/.claude/agent-memory/`

### OpenClaw
- 配置文件: `~/.openclaw/`
- 插件: `~/.openclaw/plugins/`

### Harness
- 配置文件: `~/.harness/`
- 扩展: `~/.harness/extensions/`

---

## 快速开始

### 1. 克隆仓库

```bash
git clone https://github.com/AndyTirante/Claude-Backup.git
cd Claude-Backup
```

### 2. 配置备份

编辑 `PROJECT_CONFIG.md` 中的 `BACKUP_HOSTS` 列表，添加你的主机信息。

### 3. 执行备份

```bash
# 单次备份
bash scripts/backup.sh

# 同步到 GitHub
bash scripts/sync.sh
```

### 4. 设置定时任务

```bash
# Windows - 使用任务计划程序
python scripts/scheduler.py --setup

# 或直接在 WSL/Linux 上
crontab sync/crontab.conf
```

---

## 定时同步

### 当前配置

每天 **04:00** 自动执行备份并推送到 GitHub

### 查看定时任务

```bash
schtasks /query /tn "ClaudeBackup_Daily"
```

### 手动触发

```bash
python scripts/scheduler.py --show
```

---

## 添加新主机

1. 在 `hosts/` 下创建主机目录
2. 添加对应的配置文件
3. 更新 `PROJECT_CONFIG.md`
4. 提交到 GitHub

---

## 常见问题

### Q: 如何在多台机器间同步配置？
A: 使用 GitHub 作为中转，每台机器 pull 即可。

### Q: 敏感信息如何处理？
A: 不备份包含 Token 的配置文件，使用环境变量。

### Q: 备份失败怎么办？
A: 查看 `sync/last_sync.log` 获取详细日志。

---

## 维护指南

- **每日**: 自动同步（04:00）
- **每周**: 检查备份完整性
- **每月**: 清理旧备份，整理文档
- **每季度**: 审查 Token 有效性

---

*最后更新: 2026-04-17*
