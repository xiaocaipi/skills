#!/bin/bash

# Skill 同步脚本
# 用于在本地 skills 目录和外部目录之间双向同步

set -e

# 脚本所在目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$SCRIPT_DIR"

# 显示帮助信息
show_help() {
    cat << EOF
用法: $0 <命令> [选项]

命令:
    push <目标目录>     将本地 skills 同步到目标目录
    pull <源目录>       从源目录同步 skills 到本地
    sync <目录>         双向同步（先 pull 再 push）
    list                列出本地所有 skills

选项:
    -h, --help          显示此帮助信息
    -n, --dry-run       模拟运行，不实际执行操作
    -v, --verbose       显示详细信息

示例:
    $0 push ~/.config/trae/skills
    $0 pull ~/.config/claude/skills
    $0 sync /mnt/shared/skills
    $0 list
EOF
}

# 解析参数
DRY_RUN=false
VERBOSE=false
COMMAND=""
TARGET_DIR=""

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
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        push|pull|sync|list)
            COMMAND="$1"
            if [[ $# -gt 1 && ! "$2" =~ ^- ]]; then
                TARGET_DIR="$2"
                shift 2
            else
                shift
            fi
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
    if [[ "$VERBOSE" == true ]]; then
        echo "[INFO] $1"
    fi
}

warn() {
    echo "[WARN] $1"
}

error() {
    echo "[ERROR] $1" >&2
}

# 执行命令（考虑 dry-run）
run_cmd() {
    if [[ "$DRY_RUN" == true ]]; then
        echo "[DRY-RUN] $*"
    else
        log "执行: $*"
        "$@"
    fi
}

# 列出本地 skills
list_skills() {
    echo "=== 本地 Skills 列表 ==="
    echo ""

    # Trae skills
    if [[ -d "$SKILLS_DIR/.trae/skills" ]]; then
        echo "[Trae Skills]"
        find "$SKILLS_DIR/.trae/skills" -maxdepth 1 -mindepth 1 -type d | while read -r dir; do
            skill_name=$(basename "$dir")
            echo "  - $skill_name"
        done
        echo ""
    fi

    # Claude skills
    if [[ -d "$SKILLS_DIR/.claude/skills" ]]; then
        echo "[Claude Skills]"
        find "$SKILLS_DIR/.claude/skills" -maxdepth 1 -mindepth 1 -type d | while read -r dir; do
            skill_name=$(basename "$dir")
            echo "  - $skill_name"
        done
        echo ""
    fi
}

# 同步目录（使用 rsync）
sync_directory() {
    local src="$1"
    local dst="$2"
    local direction="$3"  # push 或 pull

    if [[ ! -d "$src" ]]; then
        warn "源目录不存在: $src"
        return 1
    fi

    # 确保目标目录存在
    if [[ "$DRY_RUN" == false ]]; then
        mkdir -p "$dst"
    fi

    # rsync 选项
    local rsync_opts="-av --delete"
    if [[ "$VERBOSE" == true ]]; then
        rsync_opts="-av --delete --progress"
    fi

    log "$direction: $src -> $dst"
    run_cmd rsync $rsync_opts "$src/" "$dst/"
}

# Push 操作：本地 -> 目标
push_skills() {
    local target="$1"

    if [[ -z "$target" ]]; then
        error "请指定目标目录"
        show_help
        exit 1
    fi

    # 转换为绝对路径
    if [[ ! "$target" =~ ^/ ]]; then
        target="$(cd "$PWD" && cd "$target" && pwd)"
    fi

    echo "=== Push Skills ==="
    echo "从: $SKILLS_DIR"
    echo "到: $target"
    echo ""

    # 同步 .trae/skills
    if [[ -d "$SKILLS_DIR/.trae/skills" ]]; then
        echo "同步 Trae skills..."
        sync_directory "$SKILLS_DIR/.trae/skills" "$target/.trae/skills" "push"
    fi

    # 同步 .claude/skills
    if [[ -d "$SKILLS_DIR/.claude/skills" ]]; then
        echo "同步 Claude skills..."
        sync_directory "$SKILLS_DIR/.claude/skills" "$target/.claude/skills" "push"
    fi

    echo ""
    echo "Push 完成!"
}

# Pull 操作：源 -> 本地
pull_skills() {
    local source="$1"

    if [[ -z "$source" ]]; then
        error "请指定源目录"
        show_help
        exit 1
    fi

    # 转换为绝对路径
    if [[ ! "$source" =~ ^/ ]]; then
        source="$(cd "$PWD" && cd "$source" && pwd)"
    fi

    echo "=== Pull Skills ==="
    echo "从: $source"
    echo "到: $SKILLS_DIR"
    echo ""

    # 同步 .trae/skills
    if [[ -d "$source/.trae/skills" ]]; then
        echo "同步 Trae skills..."
        sync_directory "$source/.trae/skills" "$SKILLS_DIR/.trae/skills" "pull"
    fi

    # 同步 .claude/skills
    if [[ -d "$source/.claude/skills" ]]; then
        echo "同步 Claude skills..."
        sync_directory "$source/.claude/skills" "$SKILLS_DIR/.claude/skills" "pull"
    fi

    echo ""
    echo "Pull 完成!"
}

# Sync 操作：双向同步
sync_skills() {
    local target="$1"

    if [[ -z "$target" ]]; then
        error "请指定同步目录"
        show_help
        exit 1
    fi

    echo "=== 双向同步 Skills ==="
    echo ""

    # 先 pull，再 push
    pull_skills "$target"
    echo ""
    push_skills "$target"

    echo ""
    echo "双向同步完成!"
}

# 主逻辑
case "$COMMAND" in
    list)
        list_skills
        ;;
    push)
        push_skills "$TARGET_DIR"
        ;;
    pull)
        pull_skills "$TARGET_DIR"
        ;;
    sync)
        sync_skills "$TARGET_DIR"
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
