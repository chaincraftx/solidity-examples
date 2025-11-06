# 练习目录

这个目录用于存放你的练习代码。

## 📁 推荐目录结构

```
exercise/
├── phase1_basics/           # 第一阶段：基础语法
│   ├── Calculator.sol
│   ├── StudentGrades.sol
│   ├── Crowdfunding.sol
│   ├── Auction.sol
│   └── Lottery.sol
│
├── phase2_advanced/         # 第二阶段：进阶特性
│   ├── RoleSystem.sol
│   ├── UpgradeableToken/
│   │   ├── Proxy.sol
│   │   ├── TokenV1.sol
│   │   └── TokenV2.sol
│   ├── libraries/
│   │   ├── MathLib.sol
│   │   └── StringLib.sol
│   └── MultiSigWallet.sol
│
├── phase3_tokens/           # 第三阶段：代币标准
│   ├── DividendToken.sol
│   ├── LPToken.sol
│   ├── BlindBoxNFT.sol
│   ├── NFTMarketplace.sol
│   └── GameItems1155.sol
│
├── phase4_security/         # 第四阶段：安全性
│   ├── ReentrancyDemo/
│   │   ├── VulnerableBank.sol
│   │   ├── Attacker.sol
│   │   └── SecureBank.sol
│   ├── DefensiveProgramming.sol
│   ├── SignatureVerification.sol
│   └── MerkleAirdrop.sol
│
├── phase5_defi/            # 第五阶段：DeFi
│   ├── Staking.sol
│   ├── LendingProtocol.sol
│   ├── FlashLoan.sol
│   ├── OptionsProtocol.sol
│   └── DAOGovernance.sol
│
└── phase6_projects/        # 第六阶段：综合项目
    ├── SocialMedia/
    ├── RockPaperScissors/
    ├── CrowdfundingPlatform/
    ├── NFTRental/
    ├── Insurance/
    └── DID/
```

## 🎯 开始练习

1. 查看 [EXERCISES.md](../../docs/EXERCISES.md) 了解详细的练习要求
2. 在对应的阶段目录下创建你的合约
3. 为每个练习编写测试（在 `test/` 目录）
4. 完成后可以对比 `contracts/` 目录下的参考实现

## 📝 代码模板

每个练习建议包含：

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 合约名称
 * @author 你的名字
 * @notice 合约的简短描述
 * 
 * 练习要求：
 * - 要求1
 * - 要求2
 * - 要求3
 */
contract YourContract {
    // 状态变量
    
    // 事件
    
    // 修饰符
    
    // 构造函数
    
    // 外部函数
    
    // 公共函数
    
    // 内部函数
    
    // 私有函数
    
    // 查询函数（view/pure）
}
```

## 🧪 测试模板（Hardhat）

```javascript
const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("YourContract", function () {
  let contract;
  let owner;
  let addr1;
  let addr2;

  beforeEach(async function () {
    [owner, addr1, addr2] = await ethers.getSigners();
    
    const Contract = await ethers.getContractFactory("YourContract");
    contract = await Contract.deploy();
    await contract.waitForDeployment();
  });

  describe("Deployment", function () {
    it("Should set the right owner", async function () {
      expect(await contract.owner()).to.equal(owner.address);
    });
  });

  describe("功能测试", function () {
    it("测试用例1", async function () {
      // 测试代码
    });
  });
});
```

## 💡 提示

- 每个练习都应该有完整的注释
- 测试覆盖率应该达到 80% 以上
- 考虑边界条件和异常情况
- 使用事件方便调试和追踪
- 遵循 Solidity 风格指南

开始你的 Solidity 学习之旅吧！🚀

