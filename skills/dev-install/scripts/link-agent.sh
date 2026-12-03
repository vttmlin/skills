#!/bin/bash
# 把 dev-workflow 自带的全部 agent（dev-lead、dev-team-lead、dev-agent、dev-ops、dev-scout、dev-reviewer）
# 注册到项目的 .claude/agents/，链接使用相对路径。已存在且不是软链接的同名文件不覆盖。
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"

src_dir=""
for d in .claude/skills/dev-workflow .agents/skills/dev-workflow; do
    if [ -d "$d/agents" ]; then
        src_dir="$d/agents"
        break
    fi
done
if [ -z "$src_dir" ]; then
    echo "dev-workflow not found under .claude/skills or .agents/skills; install it first" >&2
    exit 1
fi

mkdir -p .claude/agents
agents_dir="$(cd .claude/agents && pwd -P)"
real_dir="$(cd "$src_dir" && pwd -P)"
status=0
for real in "$real_dir"/*.md; do
    name="$(basename "$real")"
    dest=".claude/agents/$name"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        echo "skip $dest: a regular file with the same name exists" >&2
        status=1
        continue
    fi
    if command -v python3 > /dev/null; then
        link="$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$real" "$agents_dir")"
    else
        link="$real"
    fi
    ln -sfn "$link" "$dest"
    echo "linked $dest -> $link"
done
exit $status
