# Solidity 课程大纲

## 📚 课程概览

本课程采用**"先手写实现 → 理解原理 → 再用库优化"**的学习理念，分为6个循序渐进的阶段。

---

## 第一阶段：Solidity 基础语法（1-2周）

### 🎯 学习目标
掌握 Solidity 基本语法和概念

### 📖 知识点

#### 1.1 数据类型和变量
- [ ] 值类型（uint, int, bool, address）
- [ ] 引用类型（array, mapping, struct）
- [ ] 状态变量 vs 局部变量
- [ ] 常量和不可变量（constant, immutable）

#### 1.2 函数
- [ ] 函数可见性（public, private, internal, external）
- [ ] 函数修饰符（view, pure, payable）
- [ ] 返回值和多返回值
- [ ] 函数重载

#### 1.3 控制结构
- [ ] if/else
- [ ] for/while 循环
- [ ] require/assert/revert

#### 1.4 基础概念
- [ ] Gas 和 Gas 优化基础
- [ ] msg.sender, msg.value, block 等全局变量
- [ ] 以太币单位（wei, gwei, ether）

### 💻 实战项目
- ✅ 简单计数器（Counter）
- ✅ 待办事项列表（TodoList）
- ✅ 简单投票合约

### ✅ 完成标准
- [ ] 能独立写出 Counter、TodoList 等基础合约
- [ ] 理解 Gas 的基本概念
- [ ] 能解释 storage、memory 的区别
- [ ] 写过至少 10 个不同的小合约

---

## 第二阶段：合约交互和继承（2-3周）

### 🎯 学习目标
理解合约间的交互和代码复用

### 📖 知识点

#### 2.1 继承和抽象
- [ ] 合约继承（单继承和多继承）
- [ ] 抽象合约（abstract）
- [ ] 接口（interface）
- [ ] 虚函数和重写（virtual, override）

#### 2.2 修饰符
- [ ] 自定义 modifier
- [ ] 访问控制修饰符
- [ ] 防重入修饰符

#### 2.3 事件
- [ ] 定义和触发事件
- [ ] indexed 参数
- [ ] 事件的 Gas 效率

#### 2.4 错误处理
- [ ] require vs assert vs revert
- [ ] 自定义错误（Solidity 0.8.4+）
- [ ] try/catch

### 💻 实战项目
- ✅ 多签钱包（不依赖库）
- ✅ 简单的 DAO 投票系统
- ✅ 众筹合约

### ✅ 完成标准
- [ ] 能用继承和接口组织代码
- [ ] 理解 modifier 的工作原理
- [ ] 能正确使用事件记录状态变化
- [ ] 写过多合约交互的项目

---

## 第三阶段：手写标准代币（3-4周）

### 🎯 学习目标
从零实现 ERC20 和 ERC721，深入理解标准

### 📖 知识点

#### 3.1 手写 ERC20 代币

```solidity
// 完全手写，不使用任何库
contract MyERC20 {
    // 实现所有 ERC20 标准函数
    // - totalSupply()
    // - balanceOf()
    // - transfer()
    // - approve()
    // - transferFrom()
    // - allowance()
    
    // 实现所有标准事件
    // - Transfer
    // - Approval
}
```

**学习重点**：
- [ ] mapping 的使用
- [ ] 授权（allowance）机制
- [ ] 溢出保护（SafeMath 原理）
- [ ] 转账逻辑的安全性

#### 3.2 手写 ERC721 NFT

```solidity
// 完全手写 NFT 合约
contract MyERC721 {
    // 实现核心函数
    // - ownerOf()
    // - balanceOf()
    // - transferFrom()
    // - approve()
    // - setApprovalForAll()
    
    // 铸造和销毁
    // - mint()
    // - burn()
}
```

**学习重点**：
- [ ] 唯一性管理（tokenId）
- [ ] 所有权追踪
- [ ] 授权机制（单个 vs 全部）
- [ ] 元数据（metadata）处理

#### 3.3 扩展功能
- [ ] 铸造限制（mint limit）
- [ ] 暂停功能（pause）
- [ ] 黑名单/白名单
- [ ] 费用机制

### 💻 实战项目
- ✅ 完整的手写 ERC20（包含 mint, burn）
- ✅ 完整的手写 ERC721（包含元数据）
- ✅ 简单的 DEX（代币交换）

### ✅ 完成标准
- [ ] 能从零手写完整的 ERC20
- [ ] 能从零手写完整的 ERC721
- [ ] 理解 mapping 嵌套的使用
- [ ] 知道溢出问题和解决方案

---

## 第四阶段：高级特性和安全（4-5周）

### 🎯 学习目标
掌握高级特性和常见安全问题

### 📖 知识点

#### 4.1 高级模式
- [ ] 工厂模式（Factory Pattern）
- [ ] 代理模式（Proxy Pattern）
- [ ] 钻石模式（Diamond Pattern）
- [ ] 库合约（Library）

#### 4.2 安全性
- [ ] 重入攻击（Reentrancy）
- [ ] 整数溢出/下溢
- [ ] 权限控制漏洞
- [ ] 前置交易（Front-running）
- [ ] 时间戳依赖
- [ ] tx.origin 钓鱼

#### 4.3 Gas 优化
- [ ] Storage vs Memory vs Calldata
- [ ] 紧凑打包（Packed Storage）
- [ ] 短路优化
- [ ] 循环优化
- [ ] 事件 vs 存储

#### 4.4 测试
- [ ] Hardhat 单元测试
- [ ] 覆盖率测试
- [ ] Fuzzing 测试
- [ ] 测试驱动开发（TDD）

### 💻 实战项目
- ✅ 可升级合约系统
- ✅ 时间锁（Timelock）合约
- ✅ 质押（Staking）合约
- ✅ 审计一个有漏洞的合约

### ✅ 完成标准
- [ ] 能识别常见安全漏洞
- [ ] 理解代理模式的原理
- [ ] 能优化合约的 Gas 消耗
- [ ] 写过完整的测试套件

---

## 第五阶段：DeFi 和复杂应用（5-6周）

### 🎯 学习目标
构建复杂的 DeFi 应用

### 📖 知识点

#### 5.1 DeFi 基础组件
- [ ] AMM（自动做市商）原理
- [ ] 流动性池（Liquidity Pool）
- [ ] 价格预言机（Price Oracle）
- [ ] 闪电贷（Flash Loan）

#### 5.2 手写 DeFi 协议

```solidity
// 简化版 Uniswap V2
contract SimpleAMM {
    // 添加流动性
    // 移除流动性
    // 交换代币
    // 价格计算（x * y = k）
}
```

#### 5.3 复杂合约
- [ ] 借贷协议（Lending Protocol）
- [ ] 收益聚合器（Yield Aggregator）
- [ ] 稳定币系统
- [ ] NFT 市场

### 💻 实战项目
- ✅ 简化版 Uniswap
- ✅ 简化版 Aave（借贷）
- ✅ NFT 交易市场
- ✅ DAO 治理系统

### ✅ 完成标准
- [ ] 理解 AMM 的数学原理
- [ ] 能实现简单的 DeFi 协议
- [ ] 理解闪电贷的工作原理
- [ ] 能分析和理解复杂合约

---

## 第六阶段：开始使用 OpenZeppelin

### 🎯 学习目标
在理解原理后，学会高效使用成熟的库

### 📚 前提条件
完成前5个阶段后，你已经：
- ✅ 理解了每个功能的底层实现
- ✅ 知道常见的安全问题
- ✅ 能够独立写出复杂合约

**现在可以开始用库了！**

### 6.1 OpenZeppelin 核心库

#### 代币标准
```solidity
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
```

**对比学习**：
- 对比你手写的版本和 OpenZeppelin 的实现
- 理解 OpenZeppelin 做了哪些优化
- 学习他们的最佳实践

#### 访问控制
```solidity
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
```

**理解**：
- 你之前手写的 onlyOwner 修饰符
- OpenZeppelin 如何实现更灵活的权限系统

#### 安全工具
```solidity
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
```

**理解**：
- 这些库如何防止你学过的攻击
- 什么时候需要用这些保护

#### 实用工具
```solidity
import "@openzeppelin/contracts/utils/math/SafeMath.sol";  // 0.8.0 前需要
import "@openzeppelin/contracts/utils/Counters.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
```

### 6.2 OpenZeppelin 最佳实践

#### 代币合约模板
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/Pausable.sol";

contract MyToken is ERC20, Ownable, Pausable {
    constructor() ERC20("MyToken", "MTK") {
        _mint(msg.sender, 1000000 * 10**decimals());
    }

    function pause() public onlyOwner {
        _pause();
    }

    function unpause() public onlyOwner {
        _unpause();
    }

    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }

    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 amount
    ) internal override whenNotPaused {
        super._beforeTokenTransfer(from, to, amount);
    }
}
```

**对比你的手写版本**：
- OpenZeppelin 的代码结构
- 钩子函数（hooks）的使用
- 继承和组合的模式

### 6.3 何时使用 OpenZeppelin

#### ✅ 应该使用的场景
- 生产环境合约
- 标准代币实现
- 需要审计的合约
- 时间紧迫的项目

#### ⚠️ 谨慎使用的场景
- 学习阶段（先手写）
- 需要高度定制化
- Gas 极度敏感的场景
- 特殊需求无法满足

#### ❌ 不应该盲目使用
- 不理解库的作用就用
- 引入不需要的功能
- 过度依赖库

### ✅ 完成标准
- [ ] 熟悉 OpenZeppelin 主要模块
- [ ] 能对比手写和库的实现
- [ ] 知道何时用库，何时手写
- [ ] 能快速使用库构建生产级合约

---

## 📚 相关文档

- [练习清单](./EXERCISES.md) - 所有阶段的练习题目
- [学习计划](./STUDY_PLAN.md) - 时间安排和学习方法
- [知识点覆盖](./KNOWLEDGE_COVERAGE.md) - 知识点对照表
- [学习路径](./LEARNING_PATH.md) - 详细的学习路线
