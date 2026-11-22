---
name: fp-refactor
description: 从近期 commits 中识别函数式重构机会。适用于用户要求从函数式视角审查代码、寻找组合点、消除可变状态、让类型系统承担更多职责，或说 "make it more functional" 时。
---

# 函数式重构分析（Functional Refactor）

识别可用函数式编程思想优化的机会，聚焦**组合性（composition）**、**不可变性（immutability）**和**类型驱动设计（type-driven design）**。支持 review 模式（仅输出建议）和直接实现模式。

## Step 1: 定位分析范围

根据用户输入确定分析目标：
* **指定文件/目录**：用户明确给出路径时，分析该范围
* **近期 commits**：用户提到 "recent changes" / "last N commits" 时，执行 `git log -<n> --name-only --pretty=format:"%H %s"`（默认 5 commits）
* **当前工作状态**：用户未指定时，分析 `git status` 中的已修改文件；若无修改文件，分析当前目录的主要源码文件

→ 列出文件清单（附带来源），且已读取全部内容

## Step 2: 识别函数式重构机会

检测项目主语言（从文件扩展名判断：`.ts/.tsx` → TypeScript，`.rs` → Rust）。

逐文件应用对应模式文件中的识别规则：
- TypeScript: [`FP-PATTERNS-TS.md`](FP-PATTERNS-TS.md)
- Rust: [`FP-PATTERNS-RUST.md`](FP-PATTERNS-RUST.md)
- 通用: [`FP-PATTERNS-COMMON.md`](FP-PATTERNS-COMMON.md)

寻找信号：

**类型层面**：Illegal states representable、Primitive obsession、Missing domain boundary  
**数据流层面**：Scattered mutation、Imperative loops、Exception-driven flow  
**组合层面**：Missing composition、Callback nesting、Tangled concerns  

→ 每个文件已应用全部规则，产出机会清单（含：代码位置、当前问题、模式名、预期收益）

## Step 3: 输出重构建议

按影响力排序：High（消除 illegal states、提升边界到类型层）→ Medium（组合消除重复）→ Low（函数提取）

输出结构化建议清单，每项包含：
- 文件路径与行号
- 当前代码片段（足够理解上下文，但不超过 20 行）
- 识别的问题（匹配的模式名 + 具体问题描述）
- 建议的重构方向（不写完整实现代码，只说明改什么）
- 预期收益（消除多少分支/防御检查、提升哪些编译期保证）

**决策点：**
- 若用户要求 review / analyze / "what can be improved"：停在这一步，输出建议清单等待用户选择
- 若用户要求 refactor / implement / "make it functional"：直接进入 Step 4 执行全部 High 优先级项（或用户指定的项）

→ 完整建议清单已输出，根据用户意图决定下一步

## Step 4: 执行选定的重构（仅当用户明确选择后）

用户从建议清单中选择要执行的项（可以是单项、多项或全部）后才进入此步骤。

对每个选定项：
1. 重新读取最新文件内容（防止文件已被其他操作修改）
2. 应用重构
3. 运行测试套件
4. 若测试失败：回滚该项，标记为"需人工介入"，继续下一项
5. 若测试通过：保留修改，报告完成

→ 所有选定项已处理，报告成功项和阻塞项
