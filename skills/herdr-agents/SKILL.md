---
name: herdr-agents
description: 把任务派给另一个 Pi（herdr pane）然后等它跑完：开 tab、派活、看状态、读会话。用在新开一个 Pi / 派给另一个 Pi / 那个 agent 干到哪了 / 接已有的。
---

# herdr 里的 Pi 会话

派出去的每个 agent 都挂一个**看得见的 tab**：用户当前 kitty 窗口里多出的那个 tab，跑的正是这个 pi。没挂 tab 就是没派好。

一个任务一个 workspace。pane 里跑**交互式** `pi`（不是 `--print`，交互式才能追问）。

```bash
# 1. 建 workspace，不抢焦点
pane=$(herdr workspace create --label <名字> --cwd "$PWD" --no-focus | jq -r .result.root_pane.pane_id)
# 2. pane 里起交互式 pi
herdr pane run $pane pi
# 3. 挂看得见的 tab
kitty @ launch --type=tab --cwd "$PWD" herdr agent attach $pane
```

第 3 步是同一个 pane 的镜像视图，不是第二个进程。先 `kitty @ ls` 确认 remote control 可用；不可用、或用户明说「切到 herdr 那个 tab」时，改用 `herdr workspace create --focus` 并跳过第 3 步。

## 派活

两条命令分开发：秒回的指令在 5 秒内看不到 `working`，会误报 `agent_prompt_stalled`。

```bash
herdr agent prompt <pane> '任务'
herdr agent wait <pane> --until done --timeout 1800000
```

派活即等待：这两条丢给 `run_in_background`，不守着。

done 条件：退出码 0，并且从 session JSONL 读到了它最后说的话。

## 看

任何时候，一行一个 agent：

```bash
herdr agent list | jq -r '.result.agents[] | [.pane_id, .agent_status, .cwd] | @tsv'
```

派完和等完各报一次这行。状态含义：

| 值 | 含义 |
|---|---|
| `working` | 干活中 |
| `blocked` | 等你：权限或提问对话框 |
| `done` | 刚跑完，结果还没被看 |
| `idle` | 刚启动，或被取消 |
| 不在 list 里 | pane 关了 / pi 退了 |

`blocked` 时先看那个看得见的 tab 里人眼看清楚对话框，再 `prompt`——屏幕快照对 pi 是空白的（Ink 渲染），抓不到。

它说了什么，读 session JSONL：

```bash
f=$(herdr agent get <pane> | jq -r .result.agent.agent_session.value)
jq -r 'select(.type=="message" and .message.role=="assistant")|.message.content[]?|select(.type=="text")|.text' "$f" | tail -20
```

状态只对在 herdr pane 里启动的 pi 有效（要 `HERDR_ENV=1`）。kitty tab 里直接起的 pi 不出现在 `agent list`，那种用 `pi --session <jsonl>` 接。

## 接已有、关会话

接一个已有会话，或续一个没在跑的：

```bash
herdr agent list                                 # 拿 pane_id
ls -t ~/.config/pi/sessions/*/*.jsonl | head -3   # 找没在跑的老会话
pi --session <jsonl>                             # 续跑
```

关会话，用户要求才关。关掉最后一个 pane 就是关掉 workspace：

```bash
herdr pane close <pane>
```

不认识的子命令：`herdr --skill`、`herdr agent --help`。
