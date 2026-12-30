# 教程示例

## 写作任务

- 读者：已经会使用终端、但没有启动过 `jobq` worker 的运维人员。
- 读者动作：启动一个处理 `email` 队列的 worker，并确认并发数生效。
- 范围：`jobq` 2.3，单个前台 worker。

## 依据材料（示例设定）

- `jobq auth status` 返回 `READY` 表示认证有效。
- `jobq queue get email` 查询队列；队列不存在时返回 `queue not found`。
- `jobq queue create email` 创建该队列。
- `jobq worker start --queue email --concurrency 4` 在前台启动 worker。
- 在另一个终端执行 `jobq worker status --queue email`，成功时输出 `RUNNING concurrency=4`。
- 在前台终端按 Ctrl+C 停止 worker。

## 范文

# 启动并验证 email worker

在 `jobq` 2.3 中启动一个并发数为 4 的前台 worker，处理 `email` 队列。

开始前确认已经安装 `jobq` 2.3，并完成认证：

```sh
jobq auth status
```

输出应为 `READY`。

### 1. 确认队列存在

```sh
jobq queue get email
```

如果返回 `queue not found`，创建队列：

```sh
jobq queue create email
```

### 2. 启动 worker

```sh
jobq worker start --queue email --concurrency 4
```

命令会持续在前台运行。保持该终端打开；需要停止 worker 时按 Ctrl+C。

### 3. 验证运行状态

在另一个终端执行：

```sh
jobq worker status --queue email
```

输出 `RUNNING concurrency=4` 表示 worker 正在处理 `email` 队列，且并发数已设为 4。

## 注释

- 开头直接声明可完成的结果、版本和运行方式，没有介绍消息队列的发展或优势。
- 队列创建只出现在 `queue not found` 的分支中，没有让所有读者重复创建。
- 启动命令持续运行，因此验证明确使用另一个终端，避免步骤无法执行。
- 最终检查同时覆盖运行状态和并发配置，而不只是确认启动命令没有报错。
