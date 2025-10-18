import { network } from "hardhat";
import { describe, it } from "node:test";
import assert from "node:assert/strict";

describe("Calculator", async function () {
  const { viem } = await network.connect();
  const publicClient = await viem.getPublicClient();

  // ============================================
  // 加法测试
  // ============================================
  it("Should add two numbers", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    const result = await calculator.read.add([1n, 2n]);
    console.log("📊 1 + 2 =", result);
    assert.equal(result, 3n);
    
    // 测试更多情况
    const result2 = await calculator.read.add([100n, 200n]);
    console.log("📊 100 + 200 =", result2);
    assert.equal(result2, 300n);
    
    // 测试大数
    const result3 = await calculator.read.add([BigInt(1e18), BigInt(2e18)]);
    console.log("📊 1e18 + 2e18 =", result3);
    assert.equal(result3, BigInt(3e18));
  });

  // ============================================
  // 减法测试
  // ============================================
  it("Should subtract two numbers (int256)", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    // 正常减法
    const result1 = await calculator.read.subtract([5n, 3n]);
    console.log("📊 5 - 3 =", result1);
    assert.equal(result1, 2n);
    
    // 结果为负数的情况（subtract 返回 int256）
    const result2 = await calculator.read.subtract([3n, 5n]);
    console.log("📊 3 - 5 =", result2);
    // 注意：这里结果是 int256 的负数表示
    console.log("   (as signed int256)");
    assert.equal(result2, -2n);
  });

  // ============================================
  // 安全减法测试（会 revert）
  // ============================================
  it("Should revert when subtractSafe results in negative", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    try {
      await calculator.read.subtractSafe([1n, 2n]);
      assert.fail("Should have reverted");
    } catch (error: any) {
      console.log("✅ subtractSafe correctly reverted");
      console.log("   Error:", error.message.split('\n')[0]);
      
      // 检查错误消息是否包含预期内容（不要精确匹配）
      assert.ok(
        error.message.includes("Subtract: a should be greater than or equal to b"),
        "Error message should contain the revert reason"
      );
    }
  });

  // ============================================
  // 不安全减法测试（自定义错误）
  // ============================================
  it("Should revert with custom error when subtractUnsafe results in negative", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    try {
      await calculator.read.subtractUnsafe([1n, 2n]);
      assert.fail("Should have reverted");
    } catch (error: any) {
      console.log("✅ subtractUnsafe correctly reverted with custom error");
      console.log("   Error:", error.message.split('\n')[0]);
      
      // 检查错误消息是否包含自定义错误名称和参数
      assert.ok(
        error.message.includes("NegativeResult"),
        "Error should be NegativeResult"
      );
      assert.ok(
        error.message.includes("1") && error.message.includes("2"),
        "Error should include parameters (1, 2)"
      );
    }
  });

  // ============================================
  // 乘法测试
  // ============================================
  it("Should multiply two numbers", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    const result1 = await calculator.read.multiply([3n, 4n]);
    console.log("📊 3 × 4 =", result1);
    assert.equal(result1, 12n);
    
    const result2 = await calculator.read.multiply([0n, 100n]);
    console.log("📊 0 × 100 =", result2);
    assert.equal(result2, 0n);
  });

  // ============================================
  // 除法测试
  // ============================================
  it("Should divide two numbers", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    const result1 = await calculator.read.divide([10n, 2n]);
    console.log("📊 10 ÷ 2 =", result1);
    assert.equal(result1, 5n);
    
    // 整数除法（向下取整）
    const result2 = await calculator.read.divide([7n, 2n]);
    console.log("📊 7 ÷ 2 =", result2, "(整数除法)");
    assert.equal(result2, 3n);
    
    const result3 = await calculator.read.divide([5n, 10n]);
    console.log("📊 5 ÷ 10 =", result3);
    assert.equal(result3, 0n);
  });

  // ============================================
  // 除零测试
  // ============================================
  it("Should revert when dividing by zero", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    try {
      await calculator.read.divide([10n, 0n]);
      assert.fail("Should have reverted");
    } catch (error: any) {
      console.log("✅ Division by zero correctly reverted");
      console.log("   Error:", error.message.split('\n')[0]);
      
      // 检查错误消息
      assert.ok(
        error.message.includes("b should be greater than 0"),
        "Error should mention division by zero"
      );
    }
  });

  // ============================================
  // 幂运算测试
  // ============================================
  it("Should calculate power", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    const result1 = await calculator.read.power([2n, 3n]);
    console.log("📊 2³ =", result1);
    assert.equal(result1, 8n);
    
    const result2 = await calculator.read.power([5n, 2n]);
    console.log("📊 5² =", result2);
    assert.equal(result2, 25n);
    
    const result3 = await calculator.read.power([10n, 0n]);
    console.log("📊 10⁰ =", result3);
    assert.equal(result3, 1n);
  });

  // ============================================
  // 阶乘测试
  // ============================================
  it("Should calculate factorial", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    const result1 = await calculator.read.factorial([5n]);
    console.log("📊 5! =", result1);
    assert.equal(result1, 120n);
    
    const result2 = await calculator.read.factorial([0n]);
    console.log("📊 0! =", result2);
    assert.equal(result2, 1n);
    
    const result3 = await calculator.read.factorial([3n]);
    console.log("📊 3! =", result3);
    assert.equal(result3, 6n);
  });

  // ============================================
  // 综合测试
  // ============================================
  it("Should perform complex calculations", async function () {
    const calculator = await viem.deployContract("Calculator");
    
    // (5 + 3) × 2 = 16
    const step1 = await calculator.read.add([5n, 3n]);
    console.log("📊 Step 1: 5 + 3 =", step1);
    
    const step2 = await calculator.read.multiply([step1, 2n]);
    console.log("📊 Step 2:", step1, "× 2 =", step2);
    assert.equal(step2, 16n);
    
    // 100 ÷ 4 - 10 = 15
    const step3 = await calculator.read.divide([100n, 4n]);
    console.log("📊 Step 3: 100 ÷ 4 =", step3);
    
    const step4 = await calculator.read.subtract([step3, 10n]);
    console.log("📊 Step 4:", step3, "- 10 =", step4);
    assert.equal(step4, 15n);
  });
});