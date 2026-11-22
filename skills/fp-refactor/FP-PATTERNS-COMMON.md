# 通用函数式重构模式（Common FP Patterns）

适用于 Rust、TypeScript 及其他多范式语言。

## 类型驱动设计（Type-Driven Design）

### Make illegal states unrepresentable
**When**: 类型允许业务上非法的值组合。
**Instead**: 用 discriminated union/enum 让类型系统拒绝非法组合。
**Why**: 编译期保证、减少分支、消除 impossible 错误处理

### Newtype for domain concepts  
**When**: 核心领域概念用裸类型表达。
**Instead**: 为领域概念包装 newtype。
**Why**: 编译期防错、自文档化、验证逻辑载体

### Parse, don't validate
**When**: 边界接收原始数据后，内部逻辑反复验证同一条件。
**Instead**: 在边界一次性解析为有效类型。
**Why**: 验证单点、内部简洁、类型签名即保证

## 数据流与不可变性（Data Flow & Immutability）

### Immutable updates over mutation
**When**: 对象在多处原地修改。
**Instead**: 产生新值，保留旧值不变。
**Why**: 可预测、易测试、支持 undo、避免远程作用

### Pipeline over imperative loop
**When**: 命令式循环用索引和累加器。
**Instead**: 用管道链表达变换（map/filter/reduce）。
**Why**: 意图清晰、无索引风险、易测试、易并行

### Railway-oriented programming
**When**: 错误处理用 try-catch 或提前 return。
**Instead**: 用 Result 类型串联可能失败的操作。
**Why**: 错误路径分离、组合性、显式处理

## 组合与抽象（Composition & Abstraction）

### Compose functions, don't duplicate pipelines
**When**: 相同的变换序列在多处重复。
**Instead**: 提取为组合函数。
**Why**: DRY、单点修改、命名意图

### Separate pure core from imperative shell
**When**: 副作用（IO、网络、随机）与纯逻辑混杂。
**Instead**: 纯核心接收依赖注入，边界注入副作用。
**Why**: 易测试、确定性、可并行

### Avoid boolean flags, use types
**When**: 布尔参数控制函数行为分支。
**Instead**: 用类型明确选项或独立函数。
**Why**: 自文档化、类型检查、易扩展
