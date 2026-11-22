# Rust 函数式重构模式

## 类型驱动设计

### Make illegal states unrepresentable
```rust
// ❌
struct Response {
    status: String,
    data: Option<User>,
    error: Option<Error>,
}
```

```rust
// ✓
enum Response {
    Loading,
    Success { data: User },
    Error { error: Error },
}
```

### Newtype for domain concepts
```rust
// ❌
fn transfer(from: String, to: String, amount: f64) { }
```

```rust
// ✓
struct UserId(String);
struct Amount(f64);
fn transfer(from: UserId, to: UserId, amount: Amount) { }
```

### Parse, don't validate
```rust
// ❌
fn process_user(email: String) -> Result<(), Error> {
    if !is_valid_email(&email) { return Err(...); }
    // 内部反复验证
}
```

```rust
// ✓
struct ValidEmail(String);
fn parse_email(raw: String) -> Result<ValidEmail, Error> { }
fn process_user(email: ValidEmail) -> Result<(), Error> { }
```

## 数据流与不可变性

### Immutable updates over mutation
```rust
// ❌
fn update_user(user: &mut User) {
    user.last_seen = now();
    if user.premium { user.quota = 1000; }
}
```

```rust
// ✓
fn update_user(user: User) -> User {
    User {
        last_seen: now(),
        quota: if user.premium { 1000 } else { user.quota },
        ..user
    }
}
```

### Iterator chains over manual loops
```rust
// ❌
let mut result = Vec::new();
for item in items {
    if item.valid() { result.push(item.process()); }
}
```

```rust
// ✓
let result: Vec<_> = items.into_iter()
    .filter(|item| item.valid())
    .map(|item| item.process())
    .collect();
```

**Why**: 零成本抽象、惰性求值

### Railway-oriented programming
```rust
// ❌
fn process(input: String) -> Result<Output, Error> {
    let parsed = parse(&input)?;
    let validated = validate(parsed)?;
    Ok(transform(validated))
}
```

```rust
// ✓
fn process(input: String) -> Result<Output, Error> {
    parse(&input)
        .and_then(validate)
        .map(transform)
}
```

## 组合与抽象

### Compose functions
```rust
// ❌
let a = sanitize(&trim(&input1.to_lowercase()));
let b = sanitize(&trim(&input2.to_lowercase()));
```

```rust
// ✓
fn normalize(s: &str) -> String {
    sanitize(&trim(&s.to_lowercase()))
}
let a = normalize(&input1);
let b = normalize(&input2);
```

### Option/Result combinators over pattern matching
```rust
// ❌
let value = match maybe_value {
    Some(v) => v * 2,
    None => 0,
};
```

```rust
// ✓
let value = maybe_value.map(|v| v * 2).unwrap_or(0);
```

**Why**: 简洁、链式调用、意图清晰

### Separate pure core from imperative shell
```rust
// ❌
fn calculate_discount(user: &User) -> f64 {
    let now = SystemTime::now();
    if user.premium { 0.2 } else { 0.1 }
}
```

```rust
// ✓
fn calculate_discount(user: &User, now: SystemTime) -> f64 {
    if user.premium { 0.2 } else { 0.1 }
}
let discount = calculate_discount(&user, SystemTime::now());
```

## Rust 特定优化

### Use type state pattern for state machines
```rust
// ❌
struct Connection {
    state: ConnectionState,
}
impl Connection {
    fn send(&self, data: &[u8]) { /* 需运行时检查 state */ }
}
```

```rust
// ✓
struct Disconnected;
struct Connected;
struct Connection<S> { _state: PhantomData<S> }
impl Connection<Connected> {
    fn send(&self, data: &[u8]) { /* 编译期保证已连接 */ }
}
```

**Why**: 编译期状态检查、零运行时开销

### Leverage trait objects for polymorphism
```rust
// ❌
enum Handler {
    TypeA(HandlerA),
    TypeB(HandlerB),
}
// 每加新类型需修改 enum
```

```rust
// ✓
trait Handler {
    fn handle(&self, req: Request) -> Response;
}
fn process(handler: &dyn Handler) { }
```

**Why**: 开放扩展、类型解耦
