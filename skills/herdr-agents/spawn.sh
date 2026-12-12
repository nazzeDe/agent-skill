#!/usr/bin/env bash
# 用法：spawn.sh <名字> [cwd] [-- <pi 参数>...]；stdout 只有 pane id，名字即 agent 名。
#   spawn.sh rev /repo                    # cwd 默认当前目录
#   spawn.sh rev /repo -- --model some-id # 追加 pi 参数（省略 cwd 也可）
set -euo pipefail

name=${1:?用法: spawn.sh <名字> [cwd] [-- <pi 参数>...]}
shift
cwd=$PWD
if [ $# -gt 0 ] && [ "$1" != "--" ]; then cwd=$1; shift; fi
[ $# -gt 0 ] && [ "$1" = "--" ] && shift
extra=("$@")

if [ "${HERDR_ENV:-}" = 1 ]; then
  pane=$(herdr pane split --current | jq -r .result.pane.pane_id)        # inside：sibling pane
else
  pane=$(herdr workspace create --label "$name" --cwd "$cwd" --no-focus \
         | jq -r .result.root_pane.pane_id)                              # headless：独立 workspace
fi

# 失败就收掉建了一半的 pane，不留孤儿 workspace
trap 'st=$?; [ $st -ne 0 ] && herdr pane close "$pane" >/dev/null 2>&1 || true' EXIT

# 阻塞到 herdr 确认 agent 已注册且可交互（无 sleep）
if ! out=$(herdr agent start "$name" --kind pi --pane "$pane" --timeout 60000 ${extra[@]+-- "${extra[@]}"} 2>&1); then
  echo "agent start 失败: $out" >&2
  exit 1
fi

if kitty @ ls >/dev/null 2>&1; then
  # tab 失败不该收掉在跑的 agent，只告警；tab id 会打到 stdout，丢掉别污染 pane id
  kitty @ launch --type=tab --keep-focus --title "pi:$name" --cwd "$cwd" \
    herdr agent attach "$name" >/dev/null \
    || echo "warn: kitty tab 启动失败，agent 仍在跑" >&2
else
  echo "warn: kitty remote control 未开，跳过 tab（kitty.conf 加 allow_remote_control yes）" >&2
fi

echo "$pane"
