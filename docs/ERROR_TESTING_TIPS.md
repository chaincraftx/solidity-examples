# 错误测试技巧 - Hardhat + Viem

## 问题：为什么 `assert.equal(error.message, "xxx")` 会失败？

在 Hardhat + Viem 中，`error.message` 是一个**非常长的字符串**，包含完整的错误详情，而不仅仅是简单的错误消息。

### ❌ 错误的做法

```typescript
try {
  await calculator.read.divide([10n, 0n]);
  assert.fail("Should have reverted");
} catch (error: any) {
  // ❌ 这会失败！error.message 是一个很长的字符串
  assert.equal(error.message, "b should be greater than 0");
}
```

### 实际的 error.message 内容

```
An unknown RPC error occurred.

Raw Call Arguments:
  to:    0xcf7ed3acca5a467e9e704c703e8d87f634fb0fc9
  data:  0x1e0486a2...

Contract Call:
  address:   0xcf7ed3acca5a467e9e704c703e8d87f634fb0fc9
  function:  divide(uint256 a, uint256 b)
  args:      (10, 0)

Docs: https://viem.sh/docs/contract/readContract
Details: VM Exception while processing transaction: reverted with reason string 'b should be greater than 0'
Version: viem@2.38.3
```

---

## ✅ 正确的测试方法

### 方法 1：使用 `includes()` 检查（推荐）

```typescript
try {
  await calculator.read.divide([10n, 0n]);
  assert.fail("Should have reverted");
} catch (error: any) {
  // ✅ 检查错误消息是否包含预期内容
  assert.ok(
    error.message.includes("b should be greater than 0"),
    "Error message should mention division by zero"
  );
  
  console.log("✅ Division by zero correctly reverted");
}
```

### 方法 2：只捕获错误，不验证消息

```typescript
try {
  await calculator.read.divide([10n, 0n]);
  assert.fail("Should have reverted");
} catch (error: any) {
  // ✅ 只要抛出错误就算通过
  console.log("✅ Correctly reverted");
  console.log("   Error:", error.message.split('\n')[0]);
}
```

### 方法 3：使用正则表达式

```typescript
try {
  await calculator.read.divide([10n, 0n]);
  assert.fail("Should have reverted");
} catch (error: any) {
  // ✅ 使用正则匹配
  assert.match(
    error.message,
    /b should be greater than 0/,
    "Should revert with division by zero message"
  );
}
```

---

## 📊 测试不同类型的错误

### 1. require() 错误（字符串消息）

**合约代码：**
```solidity
function divide(uint256 a, uint256 b) public pure returns (uint256) {
    require(b > 0, "b should be greater than 0");
    return a / b;
}
```

**测试代码：**
```typescript
try {
  await calculator.read.divide([10n, 0n]);
  assert.fail("Should have reverted");
} catch (error: any) {
  // ✅ 检查包含 require 消息
  assert.ok(
    error.message.includes("b should be greater than 0"),
    "Should revert with require message"
  );
  
  // 也可以检查是否包含 "reverted with reason string"
  assert.ok(
    error.message.includes("reverted with reason string"),
    "Should be a require revert"
  );
}
```

---

### 2. 自定义错误（Custom Error）

**合约代码：**
```solidity
error NegativeResult(uint256 a, uint256 b);

function subtractUnsafe(uint256 a, uint256 b) public pure returns (uint256) {
    if (b > a) {
        revert NegativeResult(a, b);
    }
    return a - b;
}
```

**测试代码：**
```typescript
try {
  await calculator.read.subtractUnsafe([1n, 2n]);
  assert.fail("Should have reverted");
} catch (error: any) {
  // ✅ 检查自定义错误名称
  assert.ok(
    error.message.includes("NegativeResult"),
    "Should revert with NegativeResult error"
  );
  
  // ✅ 检查错误参数
  assert.ok(
    error.message.includes("1") && error.message.includes("2"),
    "Error should include parameters (1, 2)"
  );
  
  // 也可以检查是否包含 "custom error"
  assert.ok(
    error.message.includes("reverted with custom error"),
    "Should be a custom error revert"
  );
}
```

---

### 3. revert() 错误（无消息）

**合约代码：**
```solidity
function restrictedFunction() public pure {
    revert();
}
```

**测试代码：**
```typescript
try {
  await calculator.read.restrictedFunction();
  assert.fail("Should have reverted");
} catch (error: any) {
  // ✅ 只需要捕获到错误即可
  console.log("✅ Function reverted as expected");
}
```

---

### 4. 下溢/溢出错误（Solidity 0.8+）

**合约代码：**
```solidity
function unsafeSubtract(uint256 a, uint256 b) public pure returns (uint256) {
    return a - b;  // 如果 a < b，会自动 revert
}
```

**测试代码：**
```typescript
try {
  await calculator.read.unsafeSubtract([1n, 2n]);
  assert.fail("Should have reverted");
} catch (error: any) {
  // ✅ Solidity 0.8+ 会抛出 panic
  assert.ok(
    error.message.includes("panic") || 
    error.message.includes("underflow") ||
    error.message.includes("Arithmetic operation"),
    "Should revert with underflow/panic"
  );
}
```

---

## 🔍 调试技巧

### 打印完整的错误消息

```typescript
catch (error: any) {
  // 打印完整错误消息（用于调试）
  console.log("Full error message:");
  console.log(error.message);
  
  // 或者只打印第一行
  console.log("First line:", error.message.split('\n')[0]);
  
  // 或者格式化打印
  console.log("Error details:", JSON.stringify(error, null, 2));
}
```

### 提取有用信息

```typescript
catch (error: any) {
  // 提取 revert 原因
  const detailsMatch = error.message.match(/Details: (.+)/);
  if (detailsMatch) {
    console.log("Revert reason:", detailsMatch[1]);
  }
  
  // 提取自定义错误
  const customErrorMatch = error.message.match(/custom error '(.+?)'/);
  if (customErrorMatch) {
    console.log("Custom error:", customErrorMatch[1]);
  }
}
```

---

## 📝 完整示例

```typescript
import { network } from "hardhat";
import { describe, it } from "node:test";
import assert from "node:assert/strict";

describe("Error Testing Examples", async function () {
  const { viem } = await network.connect();

  it("Should test require() error", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    try {
      await calculator.read.divide([10n, 0n]);
      assert.fail("Should have reverted");
    } catch (error: any) {
      console.log("✅ require() correctly reverted");
      
      // 方法 1：检查包含
      assert.ok(error.message.includes("b should be greater than 0"));
      
      // 方法 2：检查类型
      assert.ok(error.message.includes("reverted with reason string"));
      
      // 打印错误（用于调试）
      console.log("   Error:", error.message.split('\n')[0]);
    }
  });

  it("Should test custom error", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    try {
      await calculator.read.subtractUnsafe([1n, 2n]);
      assert.fail("Should have reverted");
    } catch (error: any) {
      console.log("✅ Custom error correctly reverted");
      
      // 检查错误名称
      assert.ok(error.message.includes("NegativeResult"));
      
      // 检查错误参数
      assert.ok(error.message.includes("1, 2"));
      
      // 检查是否是自定义错误
      assert.ok(error.message.includes("custom error"));
      
      console.log("   Error:", error.message.split('\n')[0]);
    }
  });

  it("Should test underflow", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    try {
      // 假设有 unsafeSubtract 函数
      await calculator.read.unsafeSubtract([1n, 2n]);
      assert.fail("Should have reverted");
    } catch (error: any) {
      console.log("✅ Underflow correctly reverted");
      
      // Solidity 0.8+ 自动检查
      assert.ok(
        error.message.includes("panic") || 
        error.message.includes("Arithmetic")
      );
    }
  });
});
```

---

## 🎯 最佳实践总结

### ✅ 推荐做法

1. **使用 `includes()` 而不是 `equal()`**
   ```typescript
   assert.ok(error.message.includes("expected text"));
   ```

2. **添加描述性的错误消息**
   ```typescript
   assert.ok(
     error.message.includes("Division by zero"),
     "Should revert with division by zero message"
   );
   ```

3. **打印错误信息用于调试**
   ```typescript
   console.log("✅ Correctly reverted");
   console.log("   Error:", error.message.split('\n')[0]);
   ```

4. **检查错误类型（可选）**
   ```typescript
   // require() → "reverted with reason string"
   // 自定义错误 → "reverted with custom error"
   // panic → "panic code"
   ```

### ❌ 避免的做法

1. **不要精确匹配错误消息**
   ```typescript
   // ❌ 这会失败
   assert.equal(error.message, "Division by zero");
   ```

2. **不要忘记 try-catch**
   ```typescript
   // ❌ 这会导致测试失败
   await calculator.read.divide([10n, 0n]);  // 没有 try-catch
   ```

3. **不要忘记 assert.fail()**
   ```typescript
   try {
     await calculator.read.divide([10n, 0n]);
     // ❌ 忘记添加 assert.fail()
   } catch (error) {
     console.log("Reverted");
   }
   ```

---

## 🔧 快速参考

| 错误类型 | 合约代码 | 测试方法 |
|---------|---------|---------|
| **require()** | `require(x > 0, "msg")` | `error.message.includes("msg")` |
| **自定义错误** | `revert CustomError(a, b)` | `error.message.includes("CustomError")` |
| **revert()** | `revert()` 或 `revert("msg")` | `error.message.includes("msg")` |
| **下溢/溢出** | `uint a = 1 - 2` | `error.message.includes("panic")` |
| **除零** | `uint a = 1 / 0` | `error.message.includes("panic")` |

---

祝测试愉快！🎉

