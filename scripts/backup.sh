#!/bin/bash
#===============================================
# Claude Backup Script
# AI工具配置备份脚本
#===============================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 配置
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$PROJECT_ROOT/hosts/DESKTOP-ANDY"
CONFIG_FILE="$PROJECT_ROOT/PROJECT_CONFIG.md"

# GitHub 配置
GITHUB_TOKEN="${GITHUB_TOKEN:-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}"
GITHUB_USER="AndyTirante"
REPO_NAME="Claude-Backup"

# 时间戳
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
DATE=$(date +"%Y-%m-%d")

#===============================================
# 主函数
#===============================================

main() {
    log_info "=========================================="
    log_info "  Claude Backup - 开始备份"
    log_info "  时间: $TIMESTAMP"
    log_info "=========================================="

    # 检查备份目录
    check_directories

    # 备份 Claude Code 配置
    backup_claude

    # 备份 MCP 配置
    backup_mcp

    # 记录备份信息
    record_backup

    log_success "备份完成!"
    log_info "备份目录: $BACKUP_DIR"
}

# 检查目录
check_directories() {
    log_info "检查目录结构..."

    mkdir -p "$BACKUP_DIR/.claude/skills"
    mkdir -p "$BACKUP_DIR/.claude/plugins/user-plugins"
    mkdir -p "$BACKUP_DIR/.claude/agents"
    mkdir -p "$BACKUP_DIR/.claude/memory"
    mkdir -p "$BACKUP_DIR/mcp"

    log_success "目录检查完成"
}

# 备份 Claude Code
backup_claude() {
    log_info "备份 Claude Code 配置..."

    HOME_DIR="$USERPROFILE/.claude"
    APPDATA_DIR="$APPDATA"

    # 备份 Skills
    if [ -d "$HOME_DIR/skills" ]; then
        log_info "  - 备份 Skills..."
        rm -rf "$BACKUP_DIR/.claude/skills"/*
        cp -r "$HOME_DIR/skills/"* "$BACKUP_DIR/.claude/skills/" 2>/dev/null || true
        log_success "  - Skills 备份完成 ($(ls -1 "$HOME_DIR/skills" | wc -l) 个)"
    fi

    # 备份 Plugins 配置
    if [ -f "$HOME_DIR/plugins/installed_plugins.json" ]; then
        log_info "  - 备份 Plugins 配置..."
        cp "$HOME_DIR/plugins/installed_plugins.json" "$BACKUP_DIR/.claude/plugins/"
    fi

    # 备份用户插件
    if [ -d "$HOME_DIR/plugins/user-plugins" ]; then
        log_info "  - 备份用户插件..."
        rm -rf "$BACKUP_DIR/.claude/plugins/user-plugins"/*
        cp -r "$HOME_DIR/plugins/user-plugins/"* "$BACKUP_DIR/.claude/plugins/user-plugins/" 2>/dev/null || true
    fi

    # 备份 claude-code-builder
    if [ -d "$HOME_DIR/plugins/claude-code-builder" ]; then
        log_info "  - 备份 claude-code-builder..."
        rm -rf "$BACKUP_DIR/.claude/plugins/claude-code-builder"
        cp -r "$HOME_DIR/plugins/claude-code-builder" "$BACKUP_DIR/.claude/plugins/"
    fi

    # 备份 Agents
    if [ -d "$HOME_DIR/agents" ]; then
        log_info "  - 备份 Agents..."
        rm -rf "$BACKUP_DIR/.claude/agents"/*
        cp -r "$HOME_DIR/agents/"* "$BACKUP_DIR/.claude/agents/" 2>/dev/null || true
        log_success "  - Agents 备份完成 ($(ls -1 "$HOME_DIR/agents" | wc -l) 个)"
    fi

    # 备份 Memory
    if [ -d "$HOME_DIR/agent-memory" ]; then
        log_info "  - 备份 Memory..."
        rm -rf "$BACKUP_DIR/.claude/memory"/*
        cp -r "$HOME_DIR/agent-memory/"* "$BACKUP_DIR/.claude/memory/" 2>/dev/null || true
    fi

    log_success "Claude Code 备份完成"
}

# 备份 MCP 配置
backup_mcp() {
    log_info "备份 MCP 配置..."

    MCP_CONFIG="$APPDATA_DIR/Claude/config.json"
    MCP_CONFIG_LOCAL="$APPDATA_DIR/Claude/claude_desktop_config.json"

    if [ -f "$MCP_CONFIG" ]; then
        log_info "  - 备份 MCP config.json..."
        cp "$MCP_CONFIG" "$BACKUP_DIR/mcp/config.json"

        # 脱敏处理 - 移除 Token
        if grep -q "GITHUB_PERSONAL_ACCESS_TOKEN" "$BACKUP_DIR/mcp/config.json"; then
            sed -i 's/"GITHUB_PERSONAL_ACCESS_TOKEN": "[^"]*"/"GITHUB_PERSONAL_ACCESS_TOKEN": "***REDACTED***"/g' "$BACKUP_DIR/mcp/config.json"
            log_warning "  - Token 已脱敏处理"
        fi
    fi

    if [ -f "$MCP_CONFIG_LOCAL" ]; then
        cp "$MCP_CONFIG_LOCAL" "$BACKUP_DIR/mcp/claude_desktop_config.json"

        # 脱敏处理
        if grep -q "GITHUB_PERSONAL_ACCESS_TOKEN" "$BACKUP_DIR/mcp/claude_desktop_config.json"; then
            sed -i 's/"GITHUB_PERSONAL_ACCESS_TOKEN": "[^"]*"/"GITHUB_PERSONAL_ACCESS_TOKEN": "***REDACTED***"/g' "$BACKUP_DIR/mcp/claude_desktop_config.json"
        fi
    fi

    log_success "MCP 配置备份完成"
}

# 记录备份信息
record_backup() {
    log_info "记录备份信息..."

    # 更新主机信息
    cat > "$BACKUP_DIR/HOST_INFO.md" << EOF
# 主机信息

## 基本信息

- **主机名**: DESKTOP-ANDY
- **操作系统**: Windows 11
- **备份时间**: $TIMESTAMP
- **备份工具**: Claude-Backup

## 已备份内容

### Claude Code
- Skills: $([ -d "$BACKUP_DIR/.claude/skills" ] && ls -1 "$BACKUP_DIR/.claude/skills" | wc -l || echo 0) 个
- Plugins: $([ -f "$BACKUP_DIR/.claude/plugins/installed_plugins.json" ] && echo "已备份" || echo "未备份")
- Agents: $([ -d "$BACKUP_DIR/.claude/agents" ] && ls -1 "$BACKUP_DIR/.claude/agents" | wc -l || echo 0) 个
- Memory: $([ -d "$BACKUP_DIR/.claude/memory" ] && ls -1 "$BACKUP_DIR/.claude/memory" 2>/dev/null | head -5 || echo "空")

### MCP
- config.json: $([ -f "$BACKUP_DIR/mcp/config.json" ] && echo "已备份" || echo "未备份")

## 备份统计

- 备份日期: $DATE
- 备份时间: $TIMESTAMP
EOF

    log_success "备份信息记录完成"
}

# 运行
main "$@"
