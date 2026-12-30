---
name: herdr-agents
description: 派 subagent 到 herdr pane 跑交互式 Pi 并挂 kitty tab，看守到 done。派 subagent、并行开 agent、查进度、接续或关闭会话时使用。
---

# 用 herdr 派发 Pi 子代理

只走 CLI 调常驻 `herdr server`（裸跑 `herdr` 会拉起 TUI）；子代理是 pane 里的交互式 `pi`（可追问，不用 `--print`），且必须挂一个可见的 kitty tab。

## 1. 前置检查

```bash
test "${HERDR_ENV:-}" = 1 && echo inside          # 自身在 herdr pane
ps -eo args= | grep -cx 'herdr'                   # 0 = 无 TUI 客户端
herdr status server | grep -q 'status: running'   # server 存活
```

inside → **正常**：用 sibling pane。非 inside + 无 TUI + server running → **headless**：放行，每任务一 workspace。非 inside + 有 TUI → **停**：那是人类焦点会话，说清原因交用户决定。

## 2. 建 Pane 挂 Tab

```bash
pane=$(~/.agents/skills/herdr-agents/spawn.sh <名字> [cwd] [-- <pi 参数>...])   # stdout 只有 pane id 一行
```

- 名字即 agent 名（之后 `herdr agent prompt|get|attach <名字>`）：小写字母开头 + `[a-z0-9_-]`，1–32 字符；重名报 `agent_name_taken`。
- **无 sleep**：`agent start` 只在 herdr 真检测到可交互时才返回，返回即可 attach / prompt。别改回 `pane run pi` + `sleep`。
- `-- <pi 参数>` 透传到 pi 进程（`spawn.sh rev /repo -- --no-tools` 的子代理确实没有 bash 工具）；换模型也可在该 cwd 放 `.pi/settings.json` 的 `defaultModel`。
- agent start 超时脚本自会 `pane close` 收掉半个 workspace 并报 stderr；kitty tab 失败只 warn、agent 照跑；remote control 未开则只派活不挂 tab。

## 3. 派任务与等待

**子代理只干活**：任务文本开头必须带上『你是执行者，直接动手完成下面的任务，不再派发子代理。』——子代理不 spawn 子代理，所有工作在它自己的 pane 里做完。

一条命令既派活又是完成判据：

```bash
herdr agent prompt "$pane" '{提示词}' --wait --until done --timeout 1800000
```

rc=0 = 这一轮跑完，接第 4 步读文本。`agent_prompt_stalled` = 提交后 5s 内没看到 `working`：`herdr agent get` 已 done 就直接读，否则重发。超时才叫真超时。

**完成判据只认这条命令的退出码**：`agent wait` 匹配的是状态而非轮次，pane 处于 `working` 时会立刻匹配上一轮的 done——所以只在 done 后 prompt。

要异步就整条丢后台（`job_start`），唤醒即真完成；派完、等完各报一次状态行。

**并行**：N 个子代理 = N 次 `spawn.sh` 拿 N 个 pane，再每 pane 一条 `prompt … --wait`（shell `&` + `wait`，或各起一个 `job_start`）。实测并行写文件互不干扰；一次 `spawn.sh` 只派一个 agent。

## 4. 查状态与读输出

```bash
herdr agent list | jq -r '.result.agents[] | [.pane_id, .agent_status, .cwd] | @tsv'  # working|blocked|done|idle；不在列表 = pane 已关或 pi 已退

f=$(herdr agent get "$pane" | jq -r .result.agent.agent_session.value)                # 权威回复（session JSONL）
jq -r 'select(.type=="message" and .message.role=="assistant")|.message.content[]?|select(.type=="text")|.text' "$f" | tail -20

herdr agent read "$pane" | tail -32      # 读屏；blocked 时看它在问什么。原始 ANSI 用 herdr pane read
herdr agent explain "$pane"              # 状态对不上时看 herdr 怎么判
```

`blocked` 是 herdr 认出的审批/提问 UI。但**本机 pi 无审批弹窗配置：子代理反问时状态是 `done`、问题在回复文字里**——rc=0 只代表这一轮结束，是否真做完看上面的文本，别把提问当交付。

**读完就收场，别攒着**：`herdr pane close "$pane"`（关末个 pane 即连带关 workspace 与 kitty tab）。关掉后 `agent get` 查不到 session path，所以先抄下 `f` 再关；还要追问就先别关。

## 5. 生命周期与接续

- **prompt 全线 rc=2 先清场**：并发挂一堆 `--no-focus` workspace + `attach` 客户端后，prompt 会持续 `agent_prompt_stalled`（rc=2，文本不落、`interactive_ready` 仍为 true，`agent wait` 同样），重发和改措辞都没用。`herdr pane close` 关掉全部 agent + 关 kitty tab，再 `systemctl --user restart herdr` 即恢复。
- **关闭**：关 kitty tab 只断视图；真关 `herdr pane close "$(herdr agent get <名字> | jq -r .result.agent.pane_id)"`（关末个 pane 即关 workspace，tab 自动关）。
- **常驻服务**：`~/.config/systemd/user/herdr.service`（`/usr/bin/herdr server`）托管；pane 是 server 子进程，重启 service 会杀光在跑的 agent，只在无任务时重启。
- **TUI 兼容**：手动开 `herdr` TUI 是同一 server 的客户端；TUI 占 socket 致 service 报 `already running` 时，关 TUI 后 `systemctl --user start herdr` 接管。
- **接续**：在跑查 `herdr agent list`；已退查 `ls -t ~/.config/pi/sessions/*/*.jsonl | head -3` 再 `pi --session <jsonl>`。子命令查 `herdr --skill`、`herdr agent --help`。
