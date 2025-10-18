# Hardhat 使用指南

完整的 Hardhat 开发框架使用指南，涵盖从项目初始化到部署的全流程。

## 📚 目录

- [快速开始](#快速开始)
- [编译合约](#编译合约)
- [测试合约](#测试合约)
- [部署合约](#部署合约)
- [本地网络](#本地网络)
- [脚本运行](#脚本运行)
- [网络配置](#网络配置)
- [常用插件](#常用插件)
- [调试技巧](#调试技巧)
- [最佳实践](#最佳实践)
- [常见问题](#常见问题)

---

## 快速开始

### 1. 安装依赖

```bash
# 使用 npm
npm install

# 或使用 yarn
yarn install

# 或使用 pnpm
pnpm install
```

### 2. 初始化新项目（可选）

如果要创建新的 Hardhat 项目：

```bash
# 在空目录中初始化
npx hardhat init

# 选择项目类型：
# - Create a TypeScript project (推荐)
# - Create a JavaScript project
# - Create an empty hardhat.config.js
```

### 3. 查看帮助

```bash
# 查看所有可用命令
npx hardhat --help

# 查看特定命令的帮助
npx hardhat test --help
npx hardhat compile --help
```

---

## 编译合约

### 基础编译

```bash
# 编译所有合约
npx hardhat compile

# 强制重新编译（清除缓存）
npx hardhat compile --force

# 不生成 artifacts
npx hardhat compile --no-artifacts

# 查看编译详情
npx hardhat compile --verbose
```

### 编译优化

在 `hardhat.config.ts` 中配置优化选项：

```typescript
solidity: {
  profiles: {
    default: {
      version: "0.8.28",
    },
    production: {
      version: "0.8.28",
      settings: {
        optimizer: {
          enabled: true,
          runs: 200,  // 优化运行次数，越大代码越优化但部署成本越高
        },
      },
    },
  },
}
```

使用特定配置编译：

```bash
# 使用 production 配置编译
HARDHAT_SOLIDITY_PROFILE=production npx hardhat compile
```

### 编译输出

编译后的文件位置：
- **Artifacts**: `artifacts/` - 包含 ABI 和字节码
- **Cache**: `cache/` - 编译缓存，加速重新编译
- **TypeChain**: `typechain-types/` - TypeScript 类型定义（如果启用）

```bash
# 清除编译输出
npx hardhat clean

# 清除后重新编译
npx hardhat clean && npx hardhat compile
```

---

## 测试合约

### 基础测试命令

```bash
# 运行所有测试
npx hardhat test

# 运行特定测试文件
npx hardhat test test/Calculator.ts
npx hardhat test test/Counter.ts

# 运行多个测试文件
npx hardhat test test/Calculator.ts test/Counter.ts
```

### 过滤测试

```bash
# 使用 grep 过滤测试用例（匹配 describe 或 it 的描述）
npx hardhat test --grep "add"
npx hardhat test --grep "Calculator"

# 排除特定测试
npx hardhat test --grep "add" --invert

# 只运行 Solidity 测试
npx hardhat test solidity

# 只运行 TypeScript/JavaScript 测试
npx hardhat test nodejs
```

### 测试选项

```bash
# 并行运行测试（更快）
npx hardhat test --parallel

# 显示 Gas 报告
REPORT_GAS=true npx hardhat test

# 显示详细输出
npx hardhat test --verbose

# 失败时停止
npx hardhat test --bail

# 在特定网络上测试
npx hardhat test --network hardhatOp
npx hardhat test --network sepolia
```

### 测试覆盖率

```bash
# 生成测试覆盖率报告（需要安装 solidity-coverage 插件）
npx hardhat coverage

# 查看覆盖率报告
# 报告生成在 coverage/ 目录
open coverage/index.html
```

### 测试最佳实践

详见 [test/HARDHAT_TESTING_GUIDE.md](test/HARDHAT_TESTING_GUIDE.md)，包括：
- TypeScript 测试语法
- BigInt 用法
- 测试 Revert 和错误
- 事件测试
- 状态变化测试

---

## 部署合约

Hardhat 使用 **Ignition** 作为声明式部署系统。

### 1. 创建部署模块

在 `ignition/modules/` 目录创建部署脚本：

```typescript
// ignition/modules/Counter.ts
import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("CounterModule", (m) => {
  // 部署 Counter 合约
  const counter = m.contract("Counter");

  return { counter };
});
```

带构造函数参数的部署：

```typescript
// ignition/modules/Token.ts
import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("TokenModule", (m) => {
  // 定义参数
  const initialSupply = m.getParameter("initialSupply", 1000000n);
  const tokenName = m.getParameter("name", "My Token");
  
  // 部署 ERC20 合约
  const token = m.contract("MyToken", [tokenName, initialSupply]);

  return { token };
});
```

### 2. 部署到本地网络

```bash
# 启动本地节点（在单独的终端）
npx hardhat node

# 部署到本地网络（在另一个终端）
npx hardhat ignition deploy ignition/modules/Counter.ts --network localhost

# 传递参数
npx hardhat ignition deploy ignition/modules/Token.ts \
  --parameters '{"initialSupply": "1000000", "name": "MyToken"}'
```

### 3. 部署到测试网

```bash
# 部署到 Sepolia
npx hardhat ignition deploy ignition/modules/Counter.ts --network sepolia

# 部署到 Hardhat OP 模拟网络
npx hardhat ignition deploy ignition/modules/Counter.ts --network hardhatOp

# 验证部署（在 Etherscan 上验证合约代码）
npx hardhat ignition deploy ignition/modules/Counter.ts \
  --network sepolia \
  --verify
```

### 4. 部署状态管理

Ignition 自动保存部署状态，支持断点续传：

```bash
# 查看部署状态
ls ignition/deployments/

# 重置部署状态（谨慎使用）
rm -rf ignition/deployments/chain-{chainId}

# 使用特定部署 ID
npx hardhat ignition deploy ignition/modules/Counter.ts --deployment-id my-deployment
```

### 5. 部署后验证

```typescript
// 在部署模块中添加验证逻辑
export default buildModule("CounterModule", (m) => {
  const counter = m.contract("Counter");
  
  // 调用初始化函数
  m.call(counter, "initialize", [100n]);

  return { counter };
});
```

---

## 本地网络

### 启动本地节点

```bash
# 启动默认 Hardhat 节点
npx hardhat node

# 指定端口
npx hardhat node --port 8545

# Fork 主网
npx hardhat node --fork https://eth-mainnet.g.alchemy.com/v2/YOUR-API-KEY

# Fork 特定区块
npx hardhat node --fork https://eth-mainnet.g.alchemy.com/v2/YOUR-API-KEY \
  --fork-block-number 18000000
```

### 本地网络特性

Hardhat 本地网络提供：
- ⚡ **快速挖矿** - 每笔交易立即确认
- 🔍 **详细日志** - 显示所有交易和调用
- 💰 **预充值账户** - 自动生成 20 个有 ETH 的账户
- 🐛 **调试信息** - 显示错误堆栈跟踪
- ⏮️ **快照/回滚** - 支持状态快照和恢复

### 网络配置

在 `hardhat.config.ts` 中配置网络：

```typescript
networks: {
  // 本地 Hardhat 网络（默认）
  hardhat: {
    chainId: 31337,
  },
  
  // 本地 Hardhat 节点
  localhost: {
    url: "http://127.0.0.1:8545",
  },
  
  // 测试网
  sepolia: {
    url: configVariable("SEPOLIA_RPC_URL"),
    accounts: [configVariable("SEPOLIA_PRIVATE_KEY")],
  },
}
```

### 账户管理

```bash
# Hardhat 本地网络自动提供 20 个测试账户
# 每个账户预充值 10000 ETH

# 私钥示例（仅用于测试，不要在主网使用）：
# Account #0: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
# Account #1: 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d
```

---

## 脚本运行

### 创建脚本

在 `scripts/` 目录创建脚本：

```typescript
// scripts/deploy-counter.ts
import hre from "hardhat";

async function main() {
  console.log("🚀 Deploying Counter...");
  
  // 获取 viem 客户端
  const publicClient = await hre.viem.getPublicClient();
  
  // 部署合约
  const counter = await hre.viem.deployContract("Counter");
  
  console.log(`✅ Counter deployed to: ${counter.address}`);
  
  // 调用函数
  const count = await counter.read.getCount();
  console.log(`📊 Initial count: ${count}`);
  
  // 写入交易
  const hash = await counter.write.increment();
  await publicClient.waitForTransactionReceipt({ hash });
  
  const newCount = await counter.read.getCount();
  console.log(`📊 New count: ${newCount}`);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
```

### 运行脚本

```bash
# 在默认网络运行
npx hardhat run scripts/deploy-counter.ts

# 在特定网络运行
npx hardhat run scripts/deploy-counter.ts --network localhost
npx hardhat run scripts/deploy-counter.ts --network sepolia

# 在 OP Stack 模拟网络运行
npx hardhat run scripts/send-op-tx.ts --network hardhatOp
```

### 脚本最佳实践

```typescript
// 1. 使用环境变量
import { configVariable } from "hardhat/config";
const privateKey = configVariable("PRIVATE_KEY");

// 2. 错误处理
try {
  const result = await contract.read.someFunction();
} catch (error) {
  console.error("❌ Error:", error);
  throw error;
}

// 3. 等待交易确认
const hash = await contract.write.someFunction();
const receipt = await publicClient.waitForTransactionReceipt({ hash });
console.log(`✅ Transaction confirmed in block ${receipt.blockNumber}`);

// 4. 使用类型安全
import type { Address } from "viem";
const contractAddress: Address = "0x...";
```

---

## 网络配置

### 配置文件详解

```typescript
// hardhat.config.ts
import type { HardhatUserConfig } from "hardhat/config";
import hardhatToolboxViemPlugin from "@nomicfoundation/hardhat-toolbox-viem";
import { configVariable } from "hardhat/config";

const config: HardhatUserConfig = {
  // 插件
  plugins: [hardhatToolboxViemPlugin],
  
  // Solidity 编译器配置
  solidity: {
    profiles: {
      default: {
        version: "0.8.28",
      },
      production: {
        version: "0.8.28",
        settings: {
          optimizer: {
            enabled: true,
            runs: 200,
          },
        },
      },
    },
  },
  
  // 网络配置
  networks: {
    // Hardhat 主网模拟
    hardhatMainnet: {
      type: "edr-simulated",
      chainType: "l1",
    },
    
    // Hardhat OP Stack 模拟
    hardhatOp: {
      type: "edr-simulated",
      chainType: "op",
    },
    
    // Sepolia 测试网
    sepolia: {
      type: "http",
      chainType: "l1",
      url: configVariable("SEPOLIA_RPC_URL"),
      accounts: [configVariable("SEPOLIA_PRIVATE_KEY")],
    },
  },
  
  // 路径配置
  paths: {
    sources: "./contracts",
    tests: "./test",
    cache: "./cache",
    artifacts: "./artifacts",
  },
};

export default config;
```

### 环境变量配置

创建 `.env` 文件（不要提交到 Git）：

```bash
# RPC URLs
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR-API-KEY
MAINNET_RPC_URL=https://eth-mainnet.g.alchemy.com/v2/YOUR-API-KEY

# Private Keys（测试网专用，不要用主网私钥）
SEPOLIA_PRIVATE_KEY=0x...

# Etherscan API Key（用于验证合约）
ETHERSCAN_API_KEY=YOUR-ETHERSCAN-API-KEY
```

在 Hardhat 中使用：

```typescript
import { configVariable } from "hardhat/config";

const sepoliaUrl = configVariable("SEPOLIA_RPC_URL");
const privateKey = configVariable("SEPOLIA_PRIVATE_KEY");
```

### 添加更多网络

```typescript
networks: {
  // Arbitrum Sepolia
  arbitrumSepolia: {
    type: "http",
    chainType: "arbitrum",
    url: "https://sepolia-rollup.arbitrum.io/rpc",
    accounts: [configVariable("PRIVATE_KEY")],
  },
  
  // Optimism Sepolia
  optimismSepolia: {
    type: "http",
    chainType: "op",
    url: "https://sepolia.optimism.io",
    accounts: [configVariable("PRIVATE_KEY")],
  },
  
  // Base Sepolia
  baseSepolia: {
    type: "http",
    chainType: "op",
    url: "https://sepolia.base.org",
    accounts: [configVariable("PRIVATE_KEY")],
  },
}
```

---

## 常用插件

### 已安装的插件

本项目使用 `@nomicfoundation/hardhat-toolbox-viem`，包含：

- ✅ **Viem** - 现代化的 Ethereum 交互库
- ✅ **Hardhat Ignition** - 声明式部署系统
- ✅ **Hardhat Network Helpers** - 测试辅助工具
- ✅ **Chai** - 断言库（通过 Node.js assert）

### 其他推荐插件

```bash
# Gas 报告
npm install --save-dev hardhat-gas-reporter

# 合约大小检查
npm install --save-dev hardhat-contract-sizer

# 测试覆盖率
npm install --save-dev solidity-coverage

# Etherscan 验证
npm install --save-dev @nomicfoundation/hardhat-verify
```

配置插件：

```typescript
// hardhat.config.ts
import "hardhat-gas-reporter";
import "hardhat-contract-sizer";
import "@nomicfoundation/hardhat-verify";

const config: HardhatUserConfig = {
  // ...
  
  gasReporter: {
    enabled: process.env.REPORT_GAS === "true",
    currency: "USD",
    coinmarketcap: process.env.COINMARKETCAP_API_KEY,
  },
  
  contractSizer: {
    alphaSort: true,
    runOnCompile: true,
    disambiguatePaths: false,
  },
  
  etherscan: {
    apiKey: process.env.ETHERSCAN_API_KEY,
  },
};
```

---

## 调试技巧

### 1. Console.log 调试

在 Solidity 合约中使用 console.log：

```solidity
import "hardhat/console.sol";

contract Debug {
    function test(uint256 x) public {
        console.log("x is:", x);
        console.log("msg.sender:", msg.sender);
    }
}
```

### 2. 查看交易详情

```typescript
// 在测试或脚本中
const hash = await contract.write.someFunction();
const receipt = await publicClient.waitForTransactionReceipt({ hash });

console.log("Transaction hash:", hash);
console.log("Block number:", receipt.blockNumber);
console.log("Gas used:", receipt.gasUsed);
console.log("Status:", receipt.status);
```

### 3. 堆栈跟踪

Hardhat 自动提供详细的错误堆栈跟踪：

```bash
# 运行测试时看到完整错误信息
npx hardhat test --verbose

# 示例输出：
# Error: VM Exception while processing transaction: reverted with reason string 'Division by zero'
#   at Calculator.divide (contracts/Calculator.sol:42)
#   at processTicksAndRejections (...)
```

### 4. 时间操作

```typescript
import { time } from "@nomicfoundation/hardhat-network-helpers";

// 增加时间
await time.increase(3600); // 增加 1 小时

// 跳到特定时间
await time.increaseTo(1234567890);

// 获取最新区块时间
const blockTime = await time.latest();
```

### 5. 快照和回滚

```typescript
import { loadFixture } from "@nomicfoundation/hardhat-network-helpers";

// 使用 fixture 自动快照和回滚
async function deployFixture() {
  const contract = await viem.deployContract("Counter");
  return { contract };
}

it("test 1", async () => {
  const { contract } = await loadFixture(deployFixture);
  // 测试...
  // 测试结束后自动回滚
});

it("test 2", async () => {
  const { contract } = await loadFixture(deployFixture);
  // 从干净状态开始
});
```

### 6. 模拟不同账户

```typescript
import { getWalletClients } from "@nomicfoundation/hardhat-viem/internal/helpers";

// 获取测试账户
const [owner, addr1, addr2] = await getWalletClients();

// 使用不同账户调用合约
const contract = await viem.deployContract("Counter");

// owner 调用
await contract.write.increment();

// addr1 调用
const contractAsAddr1 = await viem.getContractAt("Counter", contract.address, { client: addr1 });
await contractAsAddr1.write.increment();
```

---

## 最佳实践

### 1. 项目结构

```
solidity-examples/
├── contracts/          # Solidity 合约
│   ├── core/          # 核心合约
│   ├── interfaces/    # 接口定义
│   └── libraries/     # 库合约
├── test/              # 测试文件
├── scripts/           # 部署和交互脚本
├── ignition/          # Ignition 部署模块
│   └── modules/
├── hardhat.config.ts  # Hardhat 配置
└── .env               # 环境变量（不提交）
```

### 2. 命名约定

- **合约文件**: `PascalCase.sol` (例如: `MyToken.sol`)
- **测试文件**: `PascalCase.ts` (例如: `MyToken.ts`)
- **脚本文件**: `kebab-case.ts` (例如: `deploy-token.ts`)
- **函数名**: `camelCase` (例如: `getBalance`)

### 3. Git 忽略

确保 `.gitignore` 包含：

```gitignore
# Hardhat
node_modules
artifacts
cache
typechain-types

# 环境变量
.env
.env.local

# 部署记录（可选，看团队需求）
ignition/deployments/chain-*

# IDE
.idea
.vscode
```

### 4. 安全建议

- ✅ **永远不要** 提交私钥到 Git
- ✅ **使用环境变量** 管理敏感信息
- ✅ **测试网优先** 在部署到主网前充分测试
- ✅ **代码审计** 重要合约务必经过审计
- ✅ **使用 OpenZeppelin** 经过审计的标准实现
- ✅ **限制 Gas** 设置合理的 Gas 限制

### 5. 测试策略

- ✅ 为每个函数编写测试
- ✅ 测试边界条件和错误情况
- ✅ 使用 fixture 保持测试独立性
- ✅ 追求高测试覆盖率（>80%）
- ✅ 测试事件发出
- ✅ 测试访问控制

### 6. Gas 优化

```bash
# 查看 Gas 使用情况
REPORT_GAS=true npx hardhat test

# 使用优化编译
HARDHAT_SOLIDITY_PROFILE=production npx hardhat compile

# 检查合约大小
npx hardhat size-contracts
```

---

## 常见问题

### Q1: 编译失败 "compiler version mismatch"

**解决方案**：确保 `hardhat.config.ts` 中的 Solidity 版本与合约中的 `pragma` 匹配：

```typescript
solidity: {
  profiles: {
    default: {
      version: "0.8.28",  // 匹配合约中的版本
    },
  },
}
```

### Q2: 测试中 BigInt 类型错误

**解决方案**：所有数字都使用 BigInt：

```typescript
// ❌ 错误
assert.equal(result, 100);

// ✅ 正确
assert.equal(result, 100n);
```

### Q3: 部署时 "insufficient funds"

**解决方案**：
- 本地网络：确保 Hardhat 节点正在运行
- 测试网：确保账户有足够的测试币
- 检查网络配置和私钥是否正确

### Q4: 合约验证失败

**解决方案**：
```bash
# 确保使用相同的编译器设置
npx hardhat verify --network sepolia DEPLOYED_CONTRACT_ADDRESS "constructor args"

# 或使用 Ignition 自动验证
npx hardhat ignition deploy ignition/modules/Counter.ts --network sepolia --verify
```

### Q5: "Error: Cannot find module"

**解决方案**：
```bash
# 重新安装依赖
rm -rf node_modules package-lock.json
npm install

# 或清除缓存
npx hardhat clean
npm install
```

### Q6: 本地网络连接失败

**解决方案**：
```bash
# 1. 确保 Hardhat 节点在运行
npx hardhat node

# 2. 在另一个终端运行命令
npx hardhat test --network localhost

# 3. 检查端口是否被占用
lsof -i :8545
```

### Q7: 测试运行缓慢

**解决方案**：
```bash
# 使用并行测试
npx hardhat test --parallel

# 只运行特定测试
npx hardhat test --grep "specific test"

# 禁用 Gas 报告（如果启用了）
REPORT_GAS=false npx hardhat test
```

---

## 📚 相关资源

### 官方文档
- [Hardhat 官方文档](https://hardhat.org/docs)
- [Viem 文档](https://viem.sh/)
- [Hardhat Ignition](https://hardhat.org/ignition/docs)

### 本项目文档
- [测试指南](test/HARDHAT_TESTING_GUIDE.md) - 详细的测试编写指南
- [错误测试技巧](test/ERROR_TESTING_TIPS.md) - 错误处理和测试
- [练习题](EXERCISES.md) - Solidity 练习题
- [学习路径](LEARNING_PATH.md) - 推荐的学习路径

### 社区资源
- [Hardhat Discord](https://hardhat.org/discord)
- [Ethereum Stack Exchange](https://ethereum.stackexchange.com/)
- [OpenZeppelin Forum](https://forum.openzeppelin.com/)

---

## 🚀 快速参考

### 常用命令速查

```bash
# 开发流程
npx hardhat compile                    # 编译合约
npx hardhat test                       # 运行测试
npx hardhat node                       # 启动本地网络
npx hardhat ignition deploy MODULE     # 部署合约

# 清理和重置
npx hardhat clean                      # 清除编译输出
npx hardhat compile --force            # 强制重新编译

# 测试
npx hardhat test --grep "name"         # 运行特定测试
npx hardhat test --parallel            # 并行测试
REPORT_GAS=true npx hardhat test       # Gas 报告

# 脚本
npx hardhat run scripts/xxx.ts         # 运行脚本
npx hardhat run scripts/xxx.ts --network sepolia  # 指定网络

# 工具
npx hardhat --help                     # 查看帮助
npx hardhat console                    # 进入交互控制台
```

### 快速检查清单

部署前检查：
- [ ] 所有测试通过
- [ ] Gas 使用合理
- [ ] 合约大小 < 24KB
- [ ] 代码已审计（主网）
- [ ] 环境变量配置正确
- [ ] 网络配置正确

---

**祝你开发愉快！** 🎉

如有问题，请查看 [Hardhat 官方文档](https://hardhat.org/docs) 或提交 Issue。