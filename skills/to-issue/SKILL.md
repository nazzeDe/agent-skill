---
name: to-issue
description: 快速记录独立问题（bug/enhancement/refactor/tech-debt），不打断当前工作流
---

# To-Issue：快速问题记录

## 核心原则
- **一问题一记录**：每个 issue 只专注单一问题。多个问题必须分开记录。
- **最小必要信息**：只写定位和复现所需的核心事实，其他留空。
- **即记即走**：记录时间 ≤ 2 分钟，不打断主线。
- **独立可执行**：记录的信息足够未来自己或他人独立理解和修复。

## 使用场景
- 主线开发中遇到与当前任务无关的边界问题
- 技术债务/代码异味发现（不在当前 commit 范围）
- 外部依赖阻塞、性能瓶颈、文档缺失等

## 工作流
1. **识别问题类型**：bug / enhancement / refactor / tech-debt / docs
2. **提取核心信息**：问题位置、触发条件、预期 vs 实际行为（缺失信息可让用户补充）
3. **生成 issue**：读取对应模板，填充后写入
4. **写入方式**（默认优先）：
   - 本地草稿：`.scratch/issues/<序号>-<type>-<kebab-case-slug>.md`
   - 远端：`gh issue create --template <type>`（需配置）
5. **取序号**：
   - `ls .scratch/issues/ | grep -oE '^[0-9]{3}' | sort -n | tail -1` 取当前最大序号 +1，无则 `001`
   - 数字固定 3 位补零（`001`…`999`，超过则自然增长为 4 位）
   - 删除 issue 后不复用已用过的序号，保证创建顺序唯一可追溯

## 命名规范
```
.scratch/issues/
  ├── 001-bug-user-auth-race-condition.md
  ├── 002-enhance-add-batch-export.md
  ├── 003-refactor-extract-validation-logic.md
  ├── 004-debt-remove-deprecated-api-v1.md
  └── 005-docs-api-error-codes.md
```

- **格式**：`<序号>-<type>-<3-5 词 kebab-case-slug>.md`
- **序号**：3 位补零的数字前缀，表示 issue 创建顺序（`001` 最早），只增不减、不复用
- **slug 原则**：简短、唯一、描述性
- **标签**（GitHub 时使用）：
  - 类型：bug / enhancement / refactor / tech-debt / docs
  - 优先级：P0-critical / P1-high / P2-medium / P3-low（按需）
  - 范围：frontend / backend / api / infra / test / perf（按需）

## 独立性检查
记录前自问：
- [ ] 这个问题可以独立修复吗？（不依赖其他未完成工作）
- [ ] 这个问题只包含一个核心修改点吗？（非复合问题）
- [ ] 记录的信息足够未来独立理解吗？（无隐式对话依赖）
- [ ] 这个问题不与当前 commit 混淆吗？

若任一答案为“否”，重新拆分或补充信息。

## 反模式
- ❌ 复合问题：“修复登录 bug 并优化性能” → 拆开记录
- ❌ 过于宽泛：“重构用户模块” → 具体到结构问题
- ❌ 缺乏上下文：“这里有个 bug” → 必须包含位置 + 复现条件
- ❌ 实现细节：“用 Redis 缓存替换内存缓存” → 聚焦目标而非方案
- ❌ 重复记录：每次记录前搜索 `.scratch/issues/` 和远端

## 批量处理
用户说“review issues” / “sync issues”时：
1. 列出所有本地 issue（`ls .scratch/issues/`）
2. 按类型和优先级分组展示
3. 询问处理方式：逐个 review、批量推送到 GitHub、生成工作清单

## 集成建议
- 本地 `.scratch/issues/` 加入 `.gitignore`（个人草稿）
- 或纳入版本控制（团队共享待办池）
- 已解决/无效 issue 直接删除
