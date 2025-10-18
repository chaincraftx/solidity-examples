# Hardhat TypeScript 测试指南

## 📚 目录
- [基础语法](#基础语法)
- [打印结果](#打印结果)
- [测试 Revert](#测试-revert)
- [BigInt 用法](#bigint-用法)
- [常用测试模式](#常用测试模式)
- [运行测试](#运行测试)

---

## 基础语法

### 1. 测试文件结构

```typescript
import { network } from "hardhat";
import { describe, it } from "node:test";
import assert from "node:assert/strict";

describe("ContractName", async function () {
  // 连接网络
  const { viem } = await network.connect();
  const publicClient = await viem.getPublicClient();

  it("测试描述", async function () {
    // 部署合约
    const contract = await viem.deployContract("ContractName");
    
    // 调用函数并获取结果
    const result = await contract.read.functionName([arg1, arg2]);
    
    // 断言
    assert.equal(result, expectedValue);
  });
});
```

---

## 打印结果

### 方法 1：使用 console.log（推荐）

```typescript
it("Should add two numbers", async function () {
  const calculator = await viem.deployContract("Calculator");
  
  const result = await calculator.read.add([1n, 2n]);
  
  // 打印结果
  console.log("📊 1 + 2 =", result);
  console.log("Result type:", typeof result);
  
  assert.equal(result, 3n);
});
```

**输出示例：**
```
📊 1 + 2 = 3n
Result type: bigint
```

### 方法 2：打印多个值

```typescript
const a = 5n;
const b = 3n;
const result = await calculator.read.subtract([a, b]);

console.log("📊", a, "-", b, "=", result);
// 输出: 📊 5n - 3n = 2n

console.log(`📊 ${a} - ${b} = ${result}`);
// 输出: 📊 5 - 3 = 2
```

### 方法 3：格式化打印

```typescript
// 打印表格
console.table({
  "Operation": "Add",
  "Input A": 1,
  "Input B": 2,
  "Result": result
});

// 打印 JSON
console.log(JSON.stringify({
  operation: "add",
  inputs: [1, 2],
  result: result.toString()
}, null, 2));
```

---

## 测试 Revert

### 方法 1：使用 try-catch（推荐）

```typescript
it("Should revert on division by zero", async function () {
  const calculator = await viem.deployContract("Calculator");
  
  try {
    await calculator.read.divide([10n, 0n]);
    assert.fail("Should have reverted"); // 如果没抛错，测试失败
  } catch (error: any) {
    console.log("✅ Correctly reverted");
    console.log("Error message:", error.message);
  }
});
```

### 方法 2：测试自定义错误

```typescript
it("Should revert with custom error", async function () {
  const calculator = await viem.deployContract("Calculator");
  
  try {
    await calculator.read.subtractUnsafe([1n, 2n]);
    assert.fail("Should have reverted");
  } catch (error: any) {
    // 检查错误消息包含特定内容
    assert.ok(error.message.includes("NegativeResult"));
    console.log("✅ Custom error caught:", error.message.split('\n')[0]);
  }
});
```

### 方法 3：测试 require 消息

```typescript
it("Should revert with require message", async function () {
  const calculator = await viem.deployContract("Calculator");
  
  try {
    await calculator.read.divide([10n, 0n]);
    assert.fail("Should have reverted");
  } catch (error: any) {
    // 验证错误消息
    assert.ok(
      error.message.includes("b should be greater than 0"),
      "Error message should mention the requirement"
    );
    console.log("✅ Require message:", error.message);
  }
});
```

---

## BigInt 用法

在 Hardhat + Viem 中，所有 uint256/int256 都是 **BigInt** 类型。

### 创建 BigInt

```typescript
// 方法 1：使用 n 后缀（推荐，用于小数值）
const num1 = 123n;
const num2 = 1000000n;

// 方法 2：使用 BigInt() 构造函数
const num3 = BigInt(123);
const num4 = BigInt("123456789012345678901234567890");

// 方法 3：从科学计数法创建
const oneEther = BigInt(1e18);  // 1 ETH = 10^18 wei
const oneGwei = BigInt(1e9);    // 1 Gwei = 10^9 wei
```

### BigInt 运算

```typescript
const a = 100n;
const b = 50n;

// 加法
const sum = a + b;  // 150n

// 减法
const diff = a - b;  // 50n

// 乘法
const product = a * b;  // 5000n

// 除法（整数除法）
const quotient = a / b;  // 2n

// 幂运算
const power = 2n ** 10n;  // 1024n

// 比较
a > b   // true
a === 100n  // true
a === 100   // false（类型不同！）
```

### BigInt 转换

```typescript
const bigNum = 123n;

// BigInt -> Number（注意：大数会丢失精度）
const num = Number(bigNum);  // 123

// BigInt -> String
const str = bigNum.toString();  // "123"

// BigInt -> 十六进制
const hex = bigNum.toString(16);  // "7b"

// 格式化为 ETH（假设值是 wei）
const weiValue = BigInt(1e18);
const ethValue = Number(weiValue) / 1e18;  // 1.0
console.log(`${ethValue} ETH`);

// 更安全的格式化（避免精度丢失）
function formatEther(wei: bigint): string {
  const ethBigInt = wei / BigInt(1e18);
  const remainder = wei % BigInt(1e18);
  return `${ethBigInt}.${remainder.toString().padStart(18, '0')} ETH`;
}
```

### ⚠️ 常见陷阱

```typescript
// ❌ 错误：不能直接与 Number 比较
const result = 100n;
assert.equal(result, 100);  // 失败！类型不匹配

// ✅ 正确：使用 BigInt
assert.equal(result, 100n);  // 成功

// ❌ 错误：不能用 Math 函数
Math.max(10n, 20n);  // 抛出错误

// ✅ 正确：使用 BigInt 运算
const max = 10n > 20n ? 10n : 20n;

// ❌ 错误：不能有小数
const decimal = 1.5n;  // 语法错误

// ✅ 正确：使用整数表示
const fixedPoint = 15n * BigInt(1e17);  // 1.5 以 wei 表示
```

---

## 常用测试模式

### 模式 1：基础函数测试

```typescript
it("Should perform basic operation", async function () {
  // 1. 部署合约
  const contract = await viem.deployContract("Calculator");
  
  // 2. 调用函数
  const result = await contract.read.add([5n, 3n]);
  
  // 3. 打印结果
  console.log("📊 Result:", result);
  
  // 4. 断言
  assert.equal(result, 8n);
});
```

### 模式 2：多个测试用例

```typescript
it("Should handle multiple test cases", async function () {
  const calculator = await viem.deployContract("Calculator");
  
  const testCases = [
    { a: 1n, b: 2n, expected: 3n },
    { a: 100n, b: 200n, expected: 300n },
    { a: 0n, b: 0n, expected: 0n },
  ];
  
  for (const tc of testCases) {
    const result = await calculator.read.add([tc.a, tc.b]);
    console.log(`📊 ${tc.a} + ${tc.b} = ${result}`);
    assert.equal(result, tc.expected);
  }
});
```

### 模式 3：测试状态变化

```typescript
it("Should update state correctly", async function () {
  const contract = await viem.deployContract("Counter");
  
  // 读取初始状态
  const initialCount = await contract.read.count();
  console.log("📊 Initial count:", initialCount);
  
  // 修改状态
  const hash = await contract.write.increment();
  await publicClient.waitForTransactionReceipt({ hash });
  
  // 读取新状态
  const newCount = await contract.read.count();
  console.log("📊 New count:", newCount);
  
  assert.equal(newCount, initialCount + 1n);
});
```

### 模式 4：测试事件

```typescript
it("Should emit event", async function () {
  const contract = await viem.deployContract("Calculator");
  
  // 写入操作
  const hash = await contract.write.add([1n, 2n]);
  const receipt = await publicClient.waitForTransactionReceipt({ hash });
  
  // 检查事件
  console.log("📊 Logs:", receipt.logs);
  
  // 解析事件
  const logs = await contract.getEvents.OperationPerformed();
  console.log("📊 Events:", logs);
});
```

### 模式 5：复杂计算链

```typescript
it("Should chain calculations", async function () {
  const calculator = await viem.deployContract("Calculator");
  
  // (10 + 5) × 2 ÷ 3 = 10
  const step1 = await calculator.read.add([10n, 5n]);
  console.log("📊 Step 1: 10 + 5 =", step1);
  
  const step2 = await calculator.read.multiply([step1, 2n]);
  console.log("📊 Step 2:", step1, "× 2 =", step2);
  
  const step3 = await calculator.read.divide([step2, 3n]);
  console.log("📊 Step 3:", step2, "÷ 3 =", step3);
  
  assert.equal(step3, 10n);
});
```

---

## 运行测试

### 基本命令

```bash
# 运行所有测试
npx hardhat test

# 运行特定文件
npx hardhat test test/Calculator.ts

# 运行特定测试（grep）
npx hardhat test --grep "add"

# 显示 Gas 报告
REPORT_GAS=true npx hardhat test
```

### 在 Hardhat 网络上测试

```bash
# 使用 Hardhat 本地网络
npx hardhat test

# 使用特定网络
npx hardhat test --network sepolia
```

### 调试技巧

```typescript
// 1. 打印更多信息
console.log("Contract address:", contract.address);
console.log("Transaction hash:", hash);

// 2. 打印交易详情
const tx = await publicClient.getTransaction({ hash });
console.log("Transaction:", tx);

// 3. 打印区块信息
const block = await publicClient.getBlock();
console.log("Current block:", block.number);

// 4. 使用 console.dir 打印对象
console.dir(contract, { depth: null });
```

---

## 📝 完整示例

```typescript
import { network } from "hardhat";
import { describe, it } from "node:test";
import assert from "node:assert/strict";

describe("Calculator Full Test", async function () {
  const { viem } = await network.connect();
  const publicClient = await viem.getPublicClient();

  it("Should perform all operations", async function () {
    // 部署
    console.log("🚀 Deploying Calculator...");
    const calculator = await viem.deployContract("Calculator");
    console.log("✅ Deployed at:", calculator.address);
    
    // 加法
    const sum = await calculator.read.add([10n, 20n]);
    console.log("📊 10 + 20 =", sum);
    assert.equal(sum, 30n);
    
    // 减法
    const diff = await calculator.read.subtract([50n, 20n]);
    console.log("📊 50 - 20 =", diff);
    assert.equal(diff, 30n);
    
    // 乘法
    const product = await calculator.read.multiply([5n, 6n]);
    console.log("📊 5 × 6 =", product);
    assert.equal(product, 30n);
    
    // 除法
    const quotient = await calculator.read.divide([60n, 2n]);
    console.log("📊 60 ÷ 2 =", quotient);
    assert.equal(quotient, 30n);
    
    // 幂运算
    const power = await calculator.read.power([2n, 5n]);
    console.log("📊 2⁵ =", power);
    assert.equal(power, 32n);
    
    // 阶乘
    const factorial = await calculator.read.factorial([5n]);
    console.log("📊 5! =", factorial);
    assert.equal(factorial, 120n);
    
    // 测试错误情况
    console.log("\n⚠️ Testing error cases...");
    
    try {
      await calculator.read.divide([10n, 0n]);
      assert.fail("Should revert on division by zero");
    } catch (error: any) {
      console.log("✅ Division by zero correctly reverted");
    }
    
    console.log("\n🎉 All tests passed!");
  });
});
```

---

## 🎯 最佳实践

### ✅ 推荐

1. **明确的测试描述**
   ```typescript
   it("Should revert when amount exceeds balance")  // ✅ 好
   it("Test transfer")  // ❌ 不好
   ```

2. **使用 BigInt**
   ```typescript
   const amount = 100n;  // ✅ 好
   const amount = 100;   // ❌ 会导致类型错误
   ```

3. **打印关键信息**
   ```typescript
   console.log("📊 Result:", result);
   console.log("✅ Test passed");
   console.log("⚠️ Warning:", message);
   console.log("❌ Error:", error);
   ```

4. **测试边界条件**
   ```typescript
   // 测试零值
   await calculator.read.add([0n, 0n]);
   
   // 测试大数
   await calculator.read.add([BigInt(2**255), 1n]);
   
   // 测试 revert
   try { ... } catch { ... }
   ```

### ❌ 避免

1. **不要混用 Number 和 BigInt**
   ```typescript
   assert.equal(result, 100);   // ❌ 类型不匹配
   assert.equal(result, 100n);  // ✅ 正确
   ```

2. **不要忽略异步**
   ```typescript
   const result = calculator.read.add([1n, 2n]);  // ❌ 缺少 await
   const result = await calculator.read.add([1n, 2n]);  // ✅ 正确
   ```

3. **不要忘记测试错误情况**
   ```typescript
   // ✅ 同时测试成功和失败情况
   it("Should succeed with valid input", ...);
   it("Should revert with invalid input", ...);
   ```

---

## 📚 参考资源

- [Hardhat 官方文档](https://hardhat.org/docs)
- [Viem 文档](https://viem.sh/)
- [Node.js Test Runner](https://nodejs.org/api/test.html)
- [BigInt MDN](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/BigInt)

---

祝测试愉快！🎉

