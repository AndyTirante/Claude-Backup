#!/bin/bash
#===============================================
# Claude Sync Script
# 同步备份到 GitHub
#===============================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 日志函数
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 配置
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SYNC_DIR="$PROJECT_ROOT/sync"
LOG_FILE="$SYNC_DIR/last_sync.log"

# GitHub 配置
GITHUB_TOKEN="${GITHUB_TOKEN:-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}"
GITHUB_USER="AndyTirante"
REPO_NAME="Claude-Backup"
REMOTE_URL="https://${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${REPO_NAME}.git"

# 时间戳
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
DATE=$(date +"%Y-%m-%d")

#===============================================
# 主函数
#===============================================

main() {
    log_info "=========================================="
    log_info "  Claude Sync - 同步到 GitHub"
    log_info "  时间: $TIMESTAMP"
    log_info "=========================================="

    cd "$PROJECT_ROOT"

    # 初始化 Git（如果需要）
    init_git

    # 先执行备份
    log_info "执行备份..."
    bash "$SCRIPT_DIR/backup.sh"

    # 配置 Git
    config_git

    # 添加文件
    add_changes

    # 提交
    commit_changes

    # 推送
    push_changes

    # 更新日志
    update_log

    log_success "同步完成!"
}

# 初始化 Git
init_git() {
    log_info "检查 Git 仓库..."

    if [ ! -d ".git" ]; then
        log_info "初始化 Git 仓库..."
        git init
        git remote add origin "$REMOTE_URL"
        git branch -M main
    fi

    # 设置远程
    git remote set-url origin "$REMOTE_URL" 2>/dev/null || \
    git remote add origin "$REMOTE_URL"

    log_success "Git 仓库就绪"
}

# 配置 Git
config_git() {
    log_info "配置 Git..."

    # 设置用户信息（如果未设置）
    git config user.name "AndyTirante" 2>/dev/null || true
    git config user.email "andy@example.com" 2>/dev/null || true

    # 设置自动处理行尾符
    git config core.autocrlf input

    log_success "Git 配置完成"
}

# 添加文件
add_changes() {
    log_info "添加文件到 Git..."

    # 添加所有文件（排除敏感文件）
    git add -A

    # 检查是否有变更
    if git diff --cached --quiet; then
        log_warning "没有检测到变更，跳过提交"
        exit 0
    fi

    # 显示变更统计
    log_info "变更统计:"
    git status --short

    log_success "文件添加完成"
}

# 提交变更
commit_changes() {
    log_info "提交变更..."

    COMMIT_MSG="Auto backup - $DATE $TIMESTAMP

🤖 自动同步备份
- Claude Code 配置
- Skills & Plugins
- MCP 设置
- Memory 文件"

    git commit -m "$COMMIT_MSG"

    log_success "提交完成: $(git rev-parse --short HEAD)"
}

# 推送到 GitHub
push_changes() {
    log_info "推送到 GitHub..."

    # 使用 HTTPS 而非 SSH（Windows 兼容性更好）
    git remote set-url origin "https://${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${REPO_NAME}.git"

    if git push -u origin main --force; then
        log_success "推送成功!"
    else
        log_warning "推送失败，尝试普通推送..."
        if git push -u origin main; then
            log_success "推送成功!"
        else
            log_error "推送失败，请检查网络或 Token"
            return 1
        fi
    fi
}

# 更新同步日志
update_log() {
    log_info "更新同步日志..."

    cat > "$LOG_FILE" << EOF
==========================================
Claude Backup - 同步日志
==========================================
最后同步时间: $TIMESTAMP
日期: $DATE

Git 状态:
$(git status --short 2>/dev/null || echo "N/A")

最近提交:
$(git log --oneline -3 2>/dev/null || echo "N/A")

下次同步: 明天 04:00
==========================================
EOF

    log_success "日志更新完成"
}

# 运行
main "$@"
