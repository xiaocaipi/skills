#!/bin/bash

# Skill 同步脚本
# 用于在本地 skills 目录和外部目录之间双向同步
# 支持同步整个 skills 目录或单个 skill

set -e

# 脚本所在目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$SCRIPT_DIR"

# 显示帮助信息
show_help() {
    cat << EOF
用法: $0 <命令> [选项] [skill名称]

命令:
    push <目标目录> [skill名称]   将本地 skills 同步到目标目录
    pull <源目录> [skill名称]     从源目录同步 skills 到本地
    sync <目录> [skill名称]       双向同步（先 pull 再 push）
    list                          列出本地所有 skills

选项:
    -h, --help          显示此帮助信息
    -n, --dry-run       模拟运行，不实际执行操作
    -v, --verbose       显示详细信息

示例:
    # 同步所有 skills
    $0 push ~/.config/trae/skills
    $0 pull ~/.config/claude/skills

    # 同步单个 skill
    $0 push ~/.config/trae/skills helmfile-deploy
    $0 pull ~/.config/claude/skills my-skill
    
    # 使用完整路径
    $0 push ~/.config/trae/skills/helmfile-deploy
    $0 pull ~/.config/claude/skills/my-skill

    $0 list
EOF
}

# 解析参数
DRY_RUN=false
VERBOSE=false
COMMAND=""
TARGET_DIR=""
SPECIFIC_SKILL=""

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
            # 检查是否有指定 skill 名称
            if [[ $# -gt 0 && ! "$1" =~ ^- ]]; then
                SPECIFIC_SKILL="$1"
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

# 检测目标路径类型并解析
# 返回: 类型 (all|skill), 目标目录, skill名称
detect_target_type() {
    local target="$1"
    local type="all"
    local skill_name=""
    
    # 转换为绝对路径
    if [[ ! "$target" =~ ^/ ]]; then
        target="$(cd "$PWD" && cd "$target" && pwd 2>/dev/null || echo "$PWD/$target")"
    fi
    
    local basename=$(basename "$target")
    local parent_dir=$(dirname "$target")
    local parent_basename=$(basename "$parent_dir")
    local grandparent_dir=$(dirname "$parent_dir")
    local grandparent_basename=$(basename "$grandparent_dir")
    
    # 检查是否是单个 skill 路径 (如: ~/.config/trae/skills/helmfile-deploy)
    # 条件: 父目录是 skills，且祖父目录是 .trae 或 .claude
    if [[ "$parent_basename" == "skills" ]] && [[ "$grandparent_basename" =~ ^\.(trae|claude)$ ]]; then
        type="skill"
        skill_name="$basename"
        target="$parent_dir"
    fi
    
    echo "$type|$target|$skill_name"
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

# 同步单个 skill
sync_single_skill() {
    local src_base="$1"
    local dst_base="$2"
    local skill_name="$3"
    local direction="$4"
    
    local src="$src_base/$skill_name"
    local dst="$dst_base/$skill_name"
    
    if [[ ! -d "$src" ]]; then
        warn "Skill 不存在: $src"
        return 1
    fi
    
    echo "  同步 skill: $skill_name"
    sync_directory "$src" "$dst" "$direction"
}

# Push 操作：本地 -> 目标
push_skills() {
    local target="$1"
    local specific_skill="$2"

    if [[ -z "$target" ]]; then
        error "请指定目标目录"
        show_help
        exit 1
    fi

    # 检测目标类型
    local detection=$(detect_target_type "$target")
    local target_type=$(echo "$detection" | cut -d'|' -f1)
    local target_dir=$(echo "$detection" | cut -d'|' -f2)
    local detected_skill=$(echo "$detection" | cut -d'|' -f3)
    local to_subdir=false  # 标记是否同步到 .trae/.claude 子目录
    
    # 优先使用命令行参数指定的 skill
    if [[ -n "$specific_skill" ]]; then
        target_type="skill"
        detected_skill="$specific_skill"
        to_subdir=true  # 同步到子目录
    fi

    echo "=== Push Skills ==="
    echo "从: $SKILLS_DIR"
    echo "到: $target_dir"
    if [[ "$target_type" == "skill" ]]; then
        echo "模式: 单个 skill ($detected_skill)"
    else
        echo "模式: 全部 skills"
    fi
    echo ""

    if [[ "$target_type" == "skill" ]]; then
        # 同步单个 skill
        local synced=false
        
        if [[ "$to_subdir" == true ]]; then
            # 同步到 .trae/skills 和 .claude/skills 子目录
            if [[ -d "$SKILLS_DIR/.trae/skills/$detected_skill" ]]; then
                echo "同步 Trae skill: $detected_skill..."
                sync_single_skill "$SKILLS_DIR/.trae/skills" "$target_dir/.trae/skills" "$detected_skill" "push"
                synced=true
            fi
            
            if [[ -d "$SKILLS_DIR/.claude/skills/$detected_skill" ]]; then
                echo "同步 Claude skill: $detected_skill..."
                sync_single_skill "$SKILLS_DIR/.claude/skills" "$target_dir/.claude/skills" "$detected_skill" "push"
                synced=true
            fi
        else
            # 直接同步到 target_dir（路径自动检测到的 skill）
            if [[ -d "$SKILLS_DIR/.trae/skills/$detected_skill" ]]; then
                echo "同步 Trae skill: $detected_skill..."
                sync_single_skill "$SKILLS_DIR/.trae/skills" "$target_dir" "$detected_skill" "push"
                synced=true
            elif [[ -d "$SKILLS_DIR/.claude/skills/$detected_skill" ]]; then
                echo "同步 Claude skill: $detected_skill..."
                sync_single_skill "$SKILLS_DIR/.claude/skills" "$target_dir" "$detected_skill" "push"
                synced=true
            fi
        fi
        
        if [[ "$synced" == false ]]; then
            error "在本地找不到 skill: $detected_skill"
            exit 1
        fi
    else
        # 同步所有 skills
        if [[ -d "$SKILLS_DIR/.trae/skills" ]]; then
            echo "同步 Trae skills..."
            sync_directory "$SKILLS_DIR/.trae/skills" "$target_dir/.trae/skills" "push"
        fi

        if [[ -d "$SKILLS_DIR/.claude/skills" ]]; then
            echo "同步 Claude skills..."
            sync_directory "$SKILLS_DIR/.claude/skills" "$target_dir/.claude/skills" "push"
        fi
    fi

    echo ""
    echo "Push 完成!"
}

# Pull 操作：源 -> 本地
pull_skills() {
    local source="$1"
    local specific_skill="$2"

    if [[ -z "$source" ]]; then
        error "请指定源目录"
        show_help
        exit 1
    fi

    # 检测源类型
    local detection=$(detect_target_type "$source")
    local source_type=$(echo "$detection" | cut -d'|' -f1)
    local source_dir=$(echo "$detection" | cut -d'|' -f2)
    local detected_skill=$(echo "$detection" | cut -d'|' -f3)
    local from_subdir=false  # 标记是否从 .trae/.claude 子目录查找
    
    # 优先使用命令行参数指定的 skill
    if [[ -n "$specific_skill" ]]; then
        source_type="skill"
        detected_skill="$specific_skill"
        from_subdir=true  # 从子目录查找
    fi

    echo "=== Pull Skills ==="
    echo "从: $source_dir"
    echo "到: $SKILLS_DIR"
    if [[ "$source_type" == "skill" ]]; then
        echo "模式: 单个 skill ($detected_skill)"
    else
        echo "模式: 全部 skills"
    fi
    echo ""

    if [[ "$source_type" == "skill" ]]; then
        # 同步单个 skill
        local synced=false
        
        if [[ "$from_subdir" == true ]]; then
            # 从 source_dir 直接查找，根据源路径判断目标子目录
            if [[ -d "$source_dir/$detected_skill" ]]; then
                echo "同步 skill: $detected_skill..."
                # 提取源路径的父目录名来判断类型
                local source_parent=$(basename "$(dirname "$source_dir")")
                local dst_base="$SKILLS_DIR"
                if [[ "$source_parent" == ".trae" ]]; then
                    dst_base="$SKILLS_DIR/.trae/skills"
                elif [[ "$source_parent" == ".claude" ]]; then
                    dst_base="$SKILLS_DIR/.claude/skills"
                fi
                sync_single_skill "$source_dir" "$dst_base" "$detected_skill" "pull"
                synced=true
            fi
        else
            # 直接从 source_dir 查找（路径自动检测到的 skill）
            if [[ -d "$source_dir/$detected_skill" ]]; then
                # 判断是 tra 还是 claude
                local parent=$(basename "$(dirname "$source_dir")")
                if [[ "$parent" == ".trae" ]]; then
                    echo "同步 Trae skill: $detected_skill..."
                    sync_single_skill "$source_dir" "$SKILLS_DIR/.trae/skills" "$detected_skill" "pull"
                    synced=true
                elif [[ "$parent" == ".claude" ]]; then
                    echo "同步 Claude skill: $detected_skill..."
                    sync_single_skill "$source_dir" "$SKILLS_DIR/.claude/skills" "$detected_skill" "pull"
                    synced=true
                fi
            fi
        fi
        
        if [[ "$synced" == false ]]; then
            error "在源目录找不到 skill: $detected_skill"
            exit 1
        fi
    else
        # 同步所有 skills
        if [[ -d "$source_dir/.trae/skills" ]]; then
            echo "同步 Trae skills..."
            sync_directory "$source_dir/.trae/skills" "$SKILLS_DIR/.trae/skills" "pull"
        fi

        if [[ -d "$source_dir/.claude/skills" ]]; then
            echo "同步 Claude skills..."
            sync_directory "$source_dir/.claude/skills" "$SKILLS_DIR/.claude/skills" "pull"
        fi
    fi

    echo ""
    echo "Pull 完成!"
}

# Sync 操作：双向同步
sync_skills() {
    local target="$1"
    local specific_skill="$2"

    if [[ -z "$target" ]]; then
        error "请指定同步目录"
        show_help
        exit 1
    fi

    echo "=== 双向同步 Skills ==="
    echo ""

    # 先 pull，再 push
    pull_skills "$target" "$specific_skill"
    echo ""
    push_skills "$target" "$specific_skill"

    echo ""
    echo "双向同步完成!"
}

# 主逻辑
case "$COMMAND" in
    list)
        list_skills
        ;;
    push)
        push_skills "$TARGET_DIR" "$SPECIFIC_SKILL"
        ;;
    pull)
        pull_skills "$TARGET_DIR" "$SPECIFIC_SKILL"
        ;;
    sync)
        sync_skills "$TARGET_DIR" "$SPECIFIC_SKILL"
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
