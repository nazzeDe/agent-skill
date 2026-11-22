# TypeScript 函数式重构模式

## 类型驱动设计

### Make illegal states unrepresentable
```typescript
// ❌
type Response = {
  status: 'loading' | 'success' | 'error'
  data?: User
  error?: Error
}
```

```typescript
// ✓
type Response =
  | { status: 'loading' }
  | { status: 'success', data: User }
  | { status: 'error', error: Error }
```

### Newtype for domain concepts
```typescript
// ❌
function transfer(from: string, to: string, amount: number) { }
```

```typescript
// ✓
type UserId = string & { readonly __brand: unique symbol }
type Amount = number & { readonly __brand: unique symbol }
function transfer(from: UserId, to: UserId, amount: Amount) { }
```

### Parse, don't validate
```typescript
// ❌
function processUser(email: string) {
  if (!isValidEmail(email)) throw ...
  // 内部反复验证
}
```

```typescript
// ✓
type ValidEmail = string & { __brand: 'ValidEmail' }
function parseEmail(raw: string): Result<ValidEmail, Error> { }
function processUser(email: ValidEmail) { }
```

## 数据流与不可变性

### Immutable updates over mutation
```typescript
// ❌
function updateUser(user: User) {
  user.lastSeen = Date.now()
  if (user.premium) user.quota = 1000
}
```

```typescript
// ✓
function updateUser(user: User): User {
  return {
    ...user,
    lastSeen: Date.now(),
    quota: user.premium ? 1000 : user.quota
  }
}
```

### Pipeline over imperative loop
```typescript
// ❌
let result = []
for (let i = 0; i < users.length; i++) {
  if (users[i].active) result.push(users[i].name.toUpperCase())
}
```

```typescript
// ✓
const result = users
  .filter(u => u.active)
  .map(u => u.name.toUpperCase())
```

### Railway-oriented programming
```typescript
// ❌
function process(input: string): Output {
  const parsed = parse(input)
  if (!parsed) throw new Error('parse failed')
  return transform(parsed)
}
```

```typescript
// ✓
function process(input: string): Result<Output, Error> {
  return parse(input).andThen(validate).map(transform)
}
```

## 组合与抽象

### Compose functions
```typescript
// ❌
const a = sanitize(trim(input1.toLowerCase()))
const b = sanitize(trim(input2.toLowerCase()))
```

```typescript
// ✓
const normalize = compose(sanitize, trim, toLowerCase)
const a = normalize(input1)
const b = normalize(input2)
```

### Separate pure core from imperative shell
```typescript
// ❌
function calculateDiscount(user: User): number {
  const now = Date.now()
  return user.premium ? 0.2 : 0.1
}
```

```typescript
// ✓
function calculateDiscount(user: User, now: number): number {
  return user.premium ? 0.2 : 0.1
}
const discount = calculateDiscount(user, Date.now())
```

### Avoid boolean flags, use types
```typescript
// ❌
sendEmail(user, true, false)
```

```typescript
// ✓
sendEmail(user, { urgent: true, bcc: false })
```

## TypeScript 特定优化

### Discriminated unions over class hierarchy
```typescript
// ❌
abstract class Shape { abstract area(): number }
class Circle extends Shape { }
```

```typescript
// ✓
type Shape =
  | { type: 'circle', radius: number }
  | { type: 'square', side: number }

function area(shape: Shape): number {
  switch (shape.type) {
    case 'circle': return Math.PI * shape.radius ** 2
    case 'square': return shape.side ** 2
  }
}
```

**Why**: 穷尽性检查、封闭集、模式匹配、轻量

### Branded types for validation
```typescript
// ❌
function processEmail(email: string) { }
```

```typescript
// ✓
type Email = string & { readonly __brand: unique symbol }
function parseEmail(raw: string): Email | null { }
function processEmail(email: Email) { }
```

**Why**: 编译期追踪有效性、防止传未验证值

### Const assertions for literal types
```typescript
// ❌
const config = {
  env: 'production',
  port: 3000
} // type: { env: string, port: number }
```

```typescript
// ✓
const config = {
  env: 'production',
  port: 3000
} as const // type: { readonly env: 'production', readonly port: 3000 }
```

**Why**: 更精确的类型推断、防止意外修改

### Use fp-ts or Effect for serious FP
```typescript
// ❌ 手写 Result 类型和组合子
class Result<T, E> {
  map<U>(f: (t: T) => U): Result<U, E> { }
  andThen<U>(f: (t: T) => Result<U, E>): Result<U, E> { }
}
```

```typescript
// ✓ 使用成熟库
import { pipe } from 'fp-ts/function'
import * as E from 'fp-ts/Either'

const result = pipe(
  input,
  parse,
  E.chain(validate),
  E.map(transform)
)
```

**Why**: 经过实战验证、完整生态、类型安全
