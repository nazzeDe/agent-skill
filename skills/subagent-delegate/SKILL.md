---
name: subagent-delegate
description: 在 dsh（DeepSeek Harness）与 pi 上给子代理指定模型：模型家族优缺点与两侧的具体传参方式。
---

# 子代理模型选配

本文件只适用于 **dsh** 与 **pi**。其他 harness 没有等价的路由字段，子代理继承当前模型。

## 模型家族

| 家族 | 长项 | 短板 |
| :--- | :--- | :--- |
| **OpenAI** `gpt-6.2-astra` / `gpt-6.2-sol` | 深度推理、后端逻辑与数据建模、类型与边界审查 | 前端视觉与交互细节；高 thinking 下慢且贵 |
| **Anthropic** `claude-opus-5-5` | 长链路多文件工具循环、前端与 UI 品味、从模糊需求读出意图 | 微小改动性价比低 |
| **DeepSeek** `deepseek-v4-pro` / `deepseek-flash` | 吞吐快、成本低；`flash` 几乎零延迟 | 自纠与长任务稳定性弱于前两家 |
| **Kimi** `k3.1-pro` / `kimi-for-coding` | 响应快、边界清晰的局部改动执行精准、前端友好 | 跨模块长链路反复调试时容易漂 |
| **Gemini** `gemini-4-carbon` / `gemini-4-hydrogen` / `gemini-flash-latest` | 自然语言写作、长文归纳、宽而浅的调研 | 多步工程工具链与静态门禁修复的精准度低 |
| **Grok** `grok-4.6` / `grok-4.7` | 超长上下文整仓阅读、判断直给 | 专项编码不及前三家 |

选区看任务形状，不看角色名：

* **判断本身是任务**（范围模糊、口味、架构权衡）：Anthropic 或 OpenAI 高 thinking。
* **任务已被界定**（输入输出与验收清楚）：能用最便宜的就不用贵的——只读检索与机械改动 `deepseek-flash` 或 Kimi，需要推理再上 OpenAI / Anthropic。
* **审查**：与写代码的家族错开，专门读它的盲区。

## pi

* 单次派发：`subagent({agent, task, model: "provider/id"})`，`model` 可带 thinking 后缀，如 `anthropic/claude-opus-5-5:high`。
* 角色级固定：`~/.config/pi/settings.json` 的 `subagents.agentOverrides.<agent>.model` / `.thinking`。优先级：单次 > provider 作用域 > agentOverrides > agent frontmatter > `defaultModel` > 父会话模型。
* 可选清单就是同一文件的 `enabledModels`；不在其中的 id 不会被解析。
* 一次派发只解析一个模型：429、配额或上下文溢出都原样回到派发方，换模型要再发一次。

## dsh

* `subagent` 工具（Web / Desktop preset 开了 `modelSelection`）接受 `provider` + `model` + `reasoning_effort`：三者同传；只给 effort 会被拒；全省略则继承父级路由。
* `list_subagent_models` 列出当前会话已记录的合法路由，别凭记忆写 id。
* `subagent_fork` 不接受模型字段——它复用父会话的 KV cache。
* Team 模式的模型钉在成员配置上（每成员的 `provider` / `model` / `reasoningEffort`，空值即继承），队长始终用当前会话模型；临时换个模型只能走 `subagent` 参数。
