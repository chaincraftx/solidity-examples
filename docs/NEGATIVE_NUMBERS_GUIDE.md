# Solidity 中处理负数的方法

## 问题：uint256 不能表示负数

在 Solidity 中，`uint256` 是**无符号整数**（Unsigned Integer），只能表示 0 和正数。

```solidity
uint256 result = 1 - 2;  // ❌ 会 revert（下溢）
```

在 Solidity 0.8+ 版本中，这种下溢会**自动被检测并 revert**，保护你的合约安全。

---

## 解决方案

### 方案 1：使用 int256（有符号整数）✅ 推荐

如果你的业务逻辑需要处理负数，应该使用 `int256`：

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract SignedCalculator {
    // 使用 int256 可以表示负数
    function subtract(int256 a, int256 b) public pure returns (int256) {
        return a - b;
    }
    
    function example() public pure returns (int256) {
        int256 result = 1 - 2;  // ✅ result = -1
        return result;
    }
}
```

**int256 的范围：**
- 最小值：-2^255
- 最大值：2^255 - 1

---

### 方案 2：在合约中添加检查 ✅ 推荐（如果必须用 uint256）

如果你必须使用 `uint256`，在逻辑中先检查：

```solidity
contract SafeCalculator {
    // 自定义错误
    error NegativeResult(uint256 a, uint256 b);
    
    function subtract(uint256 a, uint256 b) public pure returns (uint256) {
        // 检查是否会产生负数
        if (b > a) {
            revert NegativeResult(a, b);
        }
        return a - b;
    }
    
    // 或者使用 require
    function subtract2(uint256 a, uint256 b) public pure returns (uint256) {
        require(a >= b, "Result would be negative");
        return a - b;
    }
}
```

---

### 方案 3：返回绝对值 + 符号标志

如果需要同时支持正负数，但又想用 `uint256`：

```solidity
contract CalculatorWithSign {
    // 返回绝对值和符号
    function subtract(uint256 a, uint256 b) 
        public 
        pure 
        returns (uint256 absoluteValue, bool isNegative) 
    {
        if (a >= b) {
            return (a - b, false);  // 正数或零
        } else {
            return (b - a, true);   // 负数（返回绝对值）
        }
    }
    
    function example() public pure returns (uint256, bool) {
        // 1 - 2 = -1
        (uint256 abs, bool neg) = subtract(1, 2);
        // abs = 1, neg = true (表示 -1)
        return (abs, neg);
    }
}
```

---

### 方案 4：测试预期的 Revert ✅ 推荐（用于测试）

在 Foundry 测试中，使用 `vm.expectRevert()` 测试预期会失败的情况：

```solidity
// Calculator.t.sol
import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";

contract CalculatorTest is Test {
    Calculator calculator;
    
    function setUp() public {
        calculator = new Calculator();
    }
    
    function test_Subtract_ShouldRevertOnUnderflow() public {
        // 方法 1：期望任何 revert
        vm.expectRevert();
        calculator.subtract(1, 2);
        
        // 方法 2：期望特定的错误消息
        vm.expectRevert("Result would be negative");
        calculator.subtract(1, 2);
        
        // 方法 3：期望自定义错误
        vm.expectRevert(
            abi.encodeWithSelector(
                SafeCalculator.NegativeResult.selector, 
                1, 
                2
            )
        );
        calculator.subtract(1, 2);
    }
    
    // 正常的减法测试
    function test_Subtract_Success() public {
        uint256 result = calculator.subtract(5, 3);
        assertEq(result, 2);
        console.log("5 - 3 =", result); // 输出: 2
    }
}
```

---

## 📊 类型对比

| 类型 | 范围 | 能表示负数 | 使用场景 |
|------|------|-----------|---------|
| `uint256` | 0 到 2^256-1 | ❌ 否 | 代币余额、数量、ID |
| `int256` | -2^255 到 2^255-1 | ✅ 是 | 温度、坐标、差值 |
| `uint8` | 0 到 255 | ❌ 否 | 百分比、小数值 |
| `int8` | -128 到 127 | ✅ 是 | 小范围的有符号数 |

---

## 💡 最佳实践

### 1. 选择合适的类型

```solidity
// ✅ 好的实践
contract TokenBalance {
    mapping(address => uint256) public balances;  // 余额不会是负数
}

contract Temperature {
    int256 public celsius;  // 温度可以是负数
}
```

### 2. 明确的错误处理

```solidity
// ✅ 好：使用自定义错误（节省 Gas）
error InsufficientBalance(uint256 available, uint256 requested);

function withdraw(uint256 amount) public {
    if (balances[msg.sender] < amount) {
        revert InsufficientBalance(balances[msg.sender], amount);
    }
    balances[msg.sender] -= amount;
}

// ⚠️ 可以：使用 require（Gas 较高）
function withdraw2(uint256 amount) public {
    require(balances[msg.sender] >= amount, "Insufficient balance");
    balances[msg.sender] -= amount;
}
```

### 3. 完整的测试

```solidity
contract BalanceTest is Test {
    Token token;
    
    function test_Withdraw_Success() public {
        // 测试正常提款
        token.deposit{value: 10 ether}();
        token.withdraw(5 ether);
        assertEq(token.balances(address(this)), 5 ether);
    }
    
    function test_Withdraw_RevertWhenInsufficientBalance() public {
        // 测试余额不足的情况
        token.deposit{value: 5 ether}();
        
        vm.expectRevert(
            abi.encodeWithSelector(
                Token.InsufficientBalance.selector,
                5 ether,
                10 ether
            )
        );
        token.withdraw(10 ether);
    }
}
```

---

## 🔧 实际示例

### 示例 1：代币转账（使用 uint256）

```solidity
contract Token {
    mapping(address => uint256) public balances;
    
    function transfer(address to, uint256 amount) public {
        // 先检查，避免下溢
        require(balances[msg.sender] >= amount, "Insufficient balance");
        
        balances[msg.sender] -= amount;  // ✅ 安全，因为已检查
        balances[to] += amount;
    }
}
```

### 示例 2：计算价格差（使用 int256）

```solidity
contract PriceTracker {
    uint256 public currentPrice;
    uint256 public previousPrice;
    
    // 返回价格变化（可以是正数或负数）
    function getPriceChange() public view returns (int256) {
        // 将 uint256 转换为 int256
        return int256(currentPrice) - int256(previousPrice);
    }
    
    function example() public view returns (string memory) {
        int256 change = getPriceChange();
        
        if (change > 0) {
            return "Price increased";
        } else if (change < 0) {
            return "Price decreased";
        } else {
            return "Price unchanged";
        }
    }
}
```

### 示例 3：坐标系统（使用 int256）

```solidity
contract GamePosition {
    struct Position {
        int256 x;
        int256 y;
    }
    
    mapping(address => Position) public playerPositions;
    
    function move(int256 deltaX, int256 deltaY) public {
        Position storage pos = playerPositions[msg.sender];
        pos.x += deltaX;  // 可以向负方向移动
        pos.y += deltaY;
    }
    
    // 计算两点距离（简化版）
    function distance(address player1, address player2) 
        public 
        view 
        returns (uint256) 
    {
        Position memory p1 = playerPositions[player1];
        Position memory p2 = playerPositions[player2];
        
        int256 dx = p1.x - p2.x;
        int256 dy = p1.y - p2.y;
        
        // 转换为绝对值
        uint256 absDx = uint256(dx >= 0 ? dx : -dx);
        uint256 absDy = uint256(dy >= 0 ? dy : -dy);
        
        return absDx + absDy;  // 曼哈顿距离
    }
}
```

---

## ⚠️ 常见陷阱

### 陷阱 1：uint 和 int 混用

```solidity
// ❌ 错误：类型不匹配
uint256 a = 10;
int256 b = -5;
uint256 result = a + b;  // 编译错误！

// ✅ 正确：先转换类型
int256 result = int256(a) + b;  // result = 5
```

### 陷阱 2：负数转 uint

```solidity
int256 negative = -10;
uint256 positive = uint256(negative);  // ⚠️ 不会报错，但结果是一个巨大的数！

// negative = -10
// positive = 115792089237316195423570985008687907853269984665640564039457584007913129639926
// （2^256 - 10）
```

### 陷阱 3：Solidity 0.7 vs 0.8

```solidity
// Solidity 0.7.x（无自动检查）
uint256 a = 1;
uint256 b = 2;
uint256 result = a - b;  // 下溢！result = 2^256 - 1（巨大的数）

// Solidity 0.8.x（有自动检查）
uint256 a = 1;
uint256 b = 2;
uint256 result = a - b;  // ✅ 自动 revert，保护安全
```

---

## 🎯 总结

| 场景 | 推荐方案 |
|------|---------|
| 代币余额、数量 | `uint256` + 检查 |
| 价格差、温度、坐标 | `int256` |
| 测试下溢行为 | `vm.expectRevert()` |
| 需要返回"负数" | 返回 `(uint256 abs, bool isNegative)` |

**记住：**
- ✅ Solidity 0.8+ 会自动检测溢出/下溢
- ✅ 选择合适的类型（uint vs int）
- ✅ 在业务逻辑中添加明确的检查
- ✅ 编写完整的测试（包括边界情况）
- ❌ 不要盲目转换 int 和 uint

---

祝你学习顺利！🚀

