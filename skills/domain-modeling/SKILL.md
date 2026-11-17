---
name: domain-modeling
description: 构建并维护项目的领域模型。适用于讨论代码库领域术语
---

# 领域建模（Domain Modeling）

在设计或对齐过程中主动构建并精化项目的领域模型：通过类型系统精确表达业务规则与约束，使非法状态在编译期不可表示（Make illegal states unrepresentable）。代码即文档——类型定义本身就是领域模型的权威来源。

遵循《Domain Modeling Made Functional》的核心实践：
- 用类型系统表达领域概念和业务规则
- 通过类型约束消除非法状态
- 让编译器验证业务不变量
- 用函数签名描述工作流转换

## 核心原则

### 类型即领域模型（Types as Domain Model）

领域概念通过类型定义表达，而非通过文档描述。类型定义应放置在专门的领域层或模型文件中（如 `domain/`, `models/`, `types/`），与实现逻辑分离。

**示例：** 用类型约束表达业务规则

```typescript
// 差：允许非法状态
type Order = {
  status: string;  // 可以是任何字符串
  total: number;   // 可以是负数
};

// 好：用类型消除非法状态
type OrderStatus = 
  | { type: 'Draft' }
  | { type: 'Placed', placedAt: Date }
  | { type: 'Shipped', shippedAt: Date, trackingNumber: string }
  | { type: 'Cancelled', reason: CancellationReason };

type PositiveAmount = number & { readonly __brand: 'PositiveAmount' };

type Order = {
  id: OrderId;
  status: OrderStatus;
  total: PositiveAmount;
};
```

### 用函数签名描述工作流（Workflows as Function Signatures）

业务流程通过纯函数签名表达输入、输出和可能的错误，而非通过流程图或文档描述。

```typescript
// 函数签名即业务规则文档
type PlaceOrder = (draft: DraftOrder) => Result<PlacedOrder, ValidationError[]>;
type ShipOrder = (placed: PlacedOrder, address: ShippingAddress) => Result<ShippedOrder, ShippingError>;
type CancelOrder = (order: PlacedOrder | ShippedOrder) => CancelledOrder;
```

### 使用领域特定类型（Domain-Specific Types）

避免使用通用原始类型（string, number）表达领域概念，创建专门的类型别名或 branded types。

```typescript
// 差：类型不表达业务含义
function sendEmail(to: string, subject: string): void;

// 好：类型携带业务语义
type EmailAddress = string & { readonly __brand: 'EmailAddress' };
type EmailSubject = string & { readonly __brand: 'EmailSubject' };

function sendEmail(to: EmailAddress, subject: EmailSubject): void;
```

## 执行准则

### 收敛模糊与过载术语（Refine Ambiguous Terms）

当用户使用含义模糊或过载的词汇时，立即通过类型定义区分概念边界。

**示例：** 用户混用"账户"
- 识别混淆：用户用"账户"同时指代 Customer（业务实体）和 User（认证实体）
- 提出类型定义：
  ```typescript
  type CustomerId = string & { readonly __brand: 'CustomerId' };
  type UserId = string & { readonly __brand: 'UserId' };
  
  type Customer = {
    id: CustomerId;
    name: string;
    // ...
  };
  
  type User = {
    id: UserId;
    email: EmailAddress;
    customerId: CustomerId;  // 关联关系明确
  };
  ```

### 边界场景验证（Edge-Case Scenario Testing）

通过构造边界场景检验类型定义是否完备，确保类型约束能覆盖所有合法状态转换并排除非法转换。

**示例检验清单：**
- 能否从类型定义推断出所有合法的状态转换路径？
- 是否存在业务上非法但类型系统允许的状态？
- 必需字段是否真的总是存在？可选字段何时为空？
- 数值边界（负数、零、上限）是否通过类型约束？

### 与代码现状交叉核对（Cross-Check with Codebase）

当用户描述业务规则时，核对现有类型定义（必要时派发只读 `scout` 子代理查询）。若描述与代码现状矛盾，明确指出差异并提出类型精化方案。

### 即时精化类型定义（Refine Types Immediately）

当一个领域概念确定后，立即设计或精化其类型定义：
1. **定位类型放置位置**：查找或创建领域模型文件（如 `src/domain/`, `src/models/`, `src/types/`）
2. **设计类型层次**：使用 union types、branded types、readonly 等约束表达业务规则
3. **定义构造函数和验证函数**：确保类型实例创建时满足不变量
4. **更新相关工作流签名**：让函数签名反映业务流程

**禁止维护冗余文档：** 不在 `AGENTS.md` 或单独的 glossary 文件中重复描述类型定义已经表达的内容。类型定义本身就是领域模型的唯一权威来源。

## 类型设计模式

### 用 Union Types 表达互斥状态

```typescript
// 订单状态是互斥的，不能同时处于多个状态
type OrderStatus = 
  | { type: 'Draft' }
  | { type: 'Placed', placedAt: Date }
  | { type: 'Shipped', shippedAt: Date };
```

### 用 Branded Types 区分相同底层类型的领域概念

```typescript
type CustomerId = string & { readonly __brand: 'CustomerId' };
type OrderId = string & { readonly __brand: 'OrderId' };

// 编译期防止混淆
function getOrder(id: OrderId): Order;  // 不能传入 CustomerId
```

### 用 Smart Constructors 封装验证逻辑

```typescript
type EmailAddress = string & { readonly __brand: 'EmailAddress' };

function createEmailAddress(raw: string): Result<EmailAddress, string> {
  if (!raw.includes('@')) {
    return Err('Invalid email format');
  }
  return Ok(raw as EmailAddress);
}
```

### 用泛型表达通用工作流模式

```typescript
// 表达"未验证 -> 已验证"的通用模式
type Unvalidated<T> = T & { readonly __state: 'Unvalidated' };
type Validated<T> = T & { readonly __state: 'Validated' };

type ValidateWorkflow<T> = (input: Unvalidated<T>) => Result<Validated<T>, ValidationError[]>;
```

## 何时使用此 Skill

- 用户描述业务规则或领域概念时
- 设计新特性的数据模型时（配合 `skeleton` 阶段）
- 发现代码中类型约束不足以防止非法状态时
- 需要区分混淆或过载的术语时
- 代码审查中发现类型定义无法表达业务不变量时
