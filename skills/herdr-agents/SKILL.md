---
name: herdr-agents
description: 把任务派给另一个 Pi（herdr pane）然后等它跑完：开 tab、派活、看状态、读会话。用在新开一个 Pi / 派给另一个 Pi / 那个 agent 干到哪了 / 接已有的。
---

# 用 herdr 后台给另一个 Pi 派活

主 pi 就待在普通 kitty tab 里，**不碰 herdr 的 TUI**。herdr 只当后台：server 常驻，pane 里跑 pi，kitty 里挂一个 tab 看那个 pane。

派出去的每个 agent 都挂一个**看得见的 tab**：用户当前 kitty 窗口里多出的那个 tab，里面就是这个 pane。没挂 tab 就是没派好。

pane 里跑**交互式** `pi`（不是 `--print`，交互式才能追问）。

## 前置检查

```bash
test "${HERDR_ENV:-}" = 1 && echo inside          # 自己在 herdr pane 里
ps -eo args= | grep -cx 'herdr'                   # 0 = 没有 TUI 客户端在跑
herdr status server | grep -q 'status: running'   # 后台 server 活着
```

三种结论：

- **inside 成立** → 正常模式，走下面流程，派活用 sibling pane（`herdr pane split`），不建新 workspace。
- **inside 不成立，但无 TUI 进程且 server running** → **headless 模式**，允许操作。一个任务一个 workspace（见下）。
- **有 TUI 进程在跑，自己又不在里面** → **停**。那是人的焦点会话，不许从外部插手，说清原因让用户决定。

headless 模式的依据：`herdr --skill` 那条禁令原文是 "Do not inspect or control **the focused** Herdr session from outside Herdr"，防的是抢占人的焦点会话。没有 TUI 就没有焦点会话，规则要防的事故不存在。有 TUI 时规则照旧。

## 派活

headless 模式（一个任务一个隔离 workspace）：

```bash
# 1. 建 workspace，不抢焦点
pane=$(herdr workspace create --label <名字> --cwd "$PWD" --no-focus | jq -r .result.root_pane.pane_id)
# 2. pane 里起交互式 pi（HERDR_ENV / HERDR_PANE_ID 由 herdr 注入，是合法 agent）
herdr pane run $pane pi
# 3. 挂看得见的 tab，然后把焦点还给用户
cur=$(kitty @ ls | jq -r '.[]|.tabs[]|select(.is_active)|.id')
kitty @ launch --type=tab --title "pi:<名字>" --cwd "$PWD" herdr agent attach $pane
kitty @ focus-tab --match id:$cur
```

正常模式（自己在 herdr 里）：把第 1 步换成 `herdr pane split --current`，取 `.result.pane.pane_id`。

第 3 步是同一个 pane 的视图，不是第二个进程；尺寸会跟随 kitty 窗口。`kitty @ launch` 没有 `--keep-focus`，一定会抢焦点，所以第 4 步必须补。kitty remote control 不可用时跳过 3、4 两步——pane 和 agent 照样跑，只是没看得见的 tab。

## 派任务

两条命令分开发：秒回的指令在 5 秒内看不到 `working`，会误报 `agent_prompt_stalled`。

```bash
herdr agent prompt <pane> '任务'
herdr agent wait <pane> --until done --timeout 1800000
```

派活即等待：这两条丢给 `run_in_background`，不守着。

done 条件：退出码 0，并且从 session JSONL 读到了它最后说的话。

## 看

一行一个 agent：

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

**读屏幕**：`herdr pane read <pane>` 能读到 pi 的整个 Ink 界面，包括消息、回答和状态栏。

```bash
herdr pane read <pane> | sed -e 's/\x1b\[[0-9;?]*[a-zA-Z]//g' | tail -32
```

所以 `blocked` 时不用叫人去肉眼看清对话框：先 `pane read` 读出它在问什么，再决定要不要 `prompt` 回复或让用户来批。

**读它说了什么**（权威结果，比屏幕可靠）：

```bash
f=$(herdr agent get <pane> | jq -r .result.agent.agent_session.value)
jq -r 'select(.type=="message" and .message.role=="assistant")|.message.content[]?|select(.type=="text")|.text' "$f" | tail -20
```

## 生命周期

- pane 是 server 的**子进程**。`systemctl --user restart herdr` 会连正在干活的 agent 一起杀掉——派活期间别重启。
- 关 kitty tab **不杀** agent（实测：关掉 attach tab 后 pane 仍是 `done`）。真关用 `herdr pane close <pane>`；关掉最后一个 pane 就是关掉 workspace。
- headless server 由 `~/.config/systemd/user/herdr.service` 管（`/usr/bin/herdr server`，开机自启，无 TUI）。手动开 `herdr` TUI 时它会作为客户端接到同一个 server，两者不冲突。
- TUI 的 server 和 systemd 的 server 抢同一个 socket：TUI 开着时 service 起不来（`herdr server is already running`），关掉 TUI 后 `systemctl --user start herdr` 接管。

## 接已有、关会话

```bash
herdr agent list                                  # 拿 pane_id
ls -t ~/.config/pi/sessions/*/*.jsonl | head -3   # 找没在跑的老会话
pi --session <jsonl>                              # 续跑
```

不认识的子命令：`herdr --skill`、`herdr agent --help`。
