#!/bin/bash

# Git Remote URL 切换脚本
# 用于在 GitLab 和 GitHub 之间切换 remote URL

set -e

# 脚本所在目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Git remote URL 配置
GITLAB_URL="git@gitlab.sh.sensetime.com:doc/skills.git"
GITHUB_URL="git@github.com:xiaocaipi/skills.git"

# 显示帮助信息
show_help() {
    cat << EOF
用法: $0 <命令> [选项]

命令:
    gitlab              切换到 GitLab remote URL
    github              切换到 GitHub remote URL
    status              显示当前 remote 状态

选项:
    -h, --help          显示此帮助信息
    -n, --dry-run       模拟运行，不实际执行操作

示例:
    # 切换到 GitLab
    $0 gitlab

    # 切换到 GitHub
    $0 github

    # 查看当前 remote 状态
    $0 status

    # 模拟切换（dry-run）
    $0 gitlab --dry-run
EOF
}

# 解析参数
DRY_RUN=false
COMMAND=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -n|--dry-run)
            DRY_RUN=true
            shift
            ;;
        gitlab|github|status)
            COMMAND="$1"
            shift
            ;;
        *)
            echo "错误: 未知选项 $1"
            show_help
            exit 1
            ;;
    esac
done

# 日志函数
log() {
    echo "[INFO] $1"
}

warn() {
    echo "[WARN] $1"
}

error() {
    echo "[ERROR] $1" >&2
}

# 检查是否是 Git 仓库
check_git_repo() {
    if [[ ! -d "$SCRIPT_DIR/.git" ]]; then
        error "当前目录不是 Git 仓库: $SCRIPT_DIR"
        exit 1
    fi
}

# 获取当前 remote URL
get_current_remote() {
    git -C "$SCRIPT_DIR" remote get-url origin 2>/dev/null || echo ""
}

# 显示当前 remote 状态
show_status() {
    echo "=== 当前 Git Remote 状态 ==="
    echo ""
    echo "仓库目录: $SCRIPT_DIR"
    echo ""

    if [[ ! -d "$SCRIPT_DIR/.git" ]]; then
        warn "当前目录不是 Git 仓库"
        return 1
    fi

    echo "Remote 配置:"
    git -C "$SCRIPT_DIR" remote -v
    echo ""

    local current_url=$(get_current_remote)
    if [[ -n "$current_url" ]]; then
        echo "当前 origin URL: $current_url"
        if [[ "$current_url" == "$GITLAB_URL" ]]; then
            echo "当前指向: GitLab"
        elif [[ "$current_url" == "$GITHUB_URL" ]]; then
            echo "当前指向: GitHub"
        else
            echo "当前指向: 其他"
        fi
    else
        warn "未配置 origin remote"
    fi
}

# 切换 remote URL
switch_remote() {
    local target="$1"
    local new_url=""

    case "$target" in
        gitlab)
            new_url="$GITLAB_URL"
            ;;
        github)
            new_url="$GITHUB_URL"
            ;;
        *)
            error "未知的目标: $target"
            exit 1
            ;;
    esac

    echo "=== 切换 Git Remote URL ==="
    echo "目标: $target"
    echo "新 URL: $new_url"
    echo ""

    check_git_repo

    local current_url=$(get_current_remote)

    if [[ "$current_url" == "$new_url" ]]; then
        echo "Remote URL 已经是: $new_url"
        echo "无需切换"
        return 0
    fi

    if [[ "$DRY_RUN" == true ]]; then
        echo "[DRY-RUN] git -C $SCRIPT_DIR remote set-url origin $new_url"
    else
        if git -C "$SCRIPT_DIR" remote set-url origin "$new_url"; then
            echo "✓ Remote URL 切换成功"
            echo ""
            echo "新的 remote 配置:"
            git -C "$SCRIPT_DIR" remote -v
        else
            error "切换 remote URL 失败"
            exit 1
        fi
    fi
}

# 主逻辑
case "$COMMAND" in
    gitlab)
        switch_remote "gitlab"
        ;;
    github)
        switch_remote "github"
        ;;
    status)
        show_status
        ;;
    "")
        error "请指定命令"
        show_help
        exit 1
        ;;
    *)
        error "未知命令: $COMMAND"
        show_help
        exit 1
        ;;
esac
