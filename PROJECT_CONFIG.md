# 项目配置文件
# Claude Backup Project Configuration

## 基本信息

```yaml
project:
  name: Claude-Backup
  version: 1.0.0
  owner: AndyTirante
  repo: https://github.com/AndyTirante/Claude-Backup
```

## 主机配置

```yaml
BACKUP_HOSTS:
  - name: DESKTOP-ANDY
    hostname: DESKTOP-ANDY
    os: Windows 11
    os_type: windows
    host_path: hosts/DESKTOP-ANDY
    enabled: true

    # Claude Code 配置
    claude:
      config_path: "%APPDATA%/Claude/config.json"
      home_path: "~/.claude"
      backup_paths:
        - skills
        - plugins
        - agents
        - agent-memory

    # MCP 配置
    mcp:
      config_path: "%APPDATA%/Claude/config.json"
      servers:
        - github
        - filesystem

    # AI 工具配置
    ai_tools:
      - name: claude-code
        config_paths:
          - "~/.claude"
        enabled: true
      - name: openclaw
        config_paths:
          - "~/.openclaw"
        enabled: false
      - name: harness
        config_paths:
          - "~/.harness"
        enabled: false

    # 排除规则（不备份的文件/目录）
    exclude:
      - "*.log"
      - "cache/*"
      - "*.tmp"
      - "__pycache__/*"
      - "node_modules/*"
      - ".git/*"
```

## 备份策略

```yaml
backup:
  # 备份频率
  schedule: "0 4 * * *"  # 每天 04:00

  # 保留版本数
  keep_versions: 30

  # 压缩设置
  compress: false  # 暂不压缩，保持可读性

  # Git 设置
  git:
    auto_commit: true
    commit_message: "Auto backup - {date}"
    push_after_commit: true
```

## 同步设置

```yaml
sync:
  # GitHub Token (使用环境变量或 GitHub CLI)
  use_gh_cli: true  # 推荐使用 gh CLI

  # 冲突处理
  conflict_resolution: "local_wins"  # local_wins / remote_wins / ask

  # 通知设置
  notify:
    on_success: false
    on_failure: true
    email: ""
```

## 存储规划

```yaml
# 按主机和工具类型分类存储
storage_structure:
  by_host: true      # 按主机分目录
  by_tool: true      # 按工具分目录
  by_type: true      # 按类型分（skills/plugins/agents等）

# 示例结构:
# hosts/DESKTOP-ANDY/.claude/skills/
# hosts/DESKTOP-ANDY/.claude/plugins/
# hosts/DESKTOP-ANDY/mcp/config.json
```

## 性能设置

```yaml
performance:
  # 并行备份
  parallel: true
  max_workers: 4

  # 增量备份
  incremental: true
  track_changes: true

  # 超时设置
  timeout:
    backup: 300      # 5分钟
    sync: 600        # 10分钟
```

## 安全设置

```yaml
security:
  # 排除的敏感文件
  sensitive_patterns:
    - "*.key"
    - "*.pem"
    - "credentials.json"
    - "*token*"
    - "*password*"
    - "*secret*"

  # Token 处理
  token_handling:
    # 不备份包含 token 的配置文件
    skip_token_files: true

    # 替换为占位符
    replace_with_placeholder: true
    placeholder: "***REDACTED***"
```

## 未来扩展

```yaml
# 计划支持的功能
planned:
  - name: 多设备同步
    status: planned
  - name: 配置版本对比
    status: planned
  - name: 自动恢复
    status: planned
  - name: Web 管理界面
    status: planned
  - name: OpenClaw 支持
    status: planned
  - name: Harness 支持
    status: planned
```

---

## 使用说明

1. 编辑 `BACKUP_HOSTS` 添加新主机
2. 配置 `backup.schedule` 调整备份频率
3. 运行 `scripts/backup.sh` 执行备份
4. 运行 `scripts/sync.sh` 同步到 GitHub
