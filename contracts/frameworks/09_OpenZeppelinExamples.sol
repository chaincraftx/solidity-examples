// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第六阶段：使用 OpenZeppelin
 * 
 * 前提：你已经手写过 ERC20、ERC721、访问控制等功能
 * 现在可以开始使用库来提高开发效率
 * 
 * 注意：这个文件的导入在安装 OpenZeppelin 后才能工作
 * 安装命令：npm install @openzeppelin/contracts
 */

/*
// ============================================
// 1. 使用 OpenZeppelin 的 ERC20
// ============================================

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract OZToken is ERC20, Ownable {
    constructor() ERC20("OpenZeppelin Token", "OZT") {
        // 铸造初始供应量
        _mint(msg.sender, 1000000 * 10**decimals());
    }
    
    // 对比：你的手写版本需要几十行代码
    // OpenZeppelin 只需继承就有了所有功能！
    
    // 添加自定义功能：铸造
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }
}

// ============================================
// 2. 使用多个 OpenZeppelin 模块
// ============================================

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract AdvancedToken is ERC20, ERC20Burnable, ERC20Pausable, Ownable {
    constructor() ERC20("Advanced Token", "ADV") {
        _mint(msg.sender, 1000000 * 10**decimals());
    }
    
    // 暂停功能（只有 owner 可以）
    function pause() public onlyOwner {
        _pause();
    }
    
    function unpause() public onlyOwner {
        _unpause();
    }
    
    // 重写 _beforeTokenTransfer hook
    // 这是 OpenZeppelin 的钩子函数模式
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 amount
    ) internal override(ERC20, ERC20Pausable) {
        super._beforeTokenTransfer(from, to, amount);
    }
}

// ============================================
// 3. 使用 AccessControl 实现角色管理
// ============================================

import "@openzeppelin/contracts/access/AccessControl.sol";

contract RoleBasedToken is ERC20, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");
    
    constructor() ERC20("Role Token", "ROLE") {
        // 部署者获得默认管理员角色
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(MINTER_ROLE, msg.sender);
    }
    
    // 只有 MINTER_ROLE 可以铸造
    function mint(address to, uint256 amount) public onlyRole(MINTER_ROLE) {
        _mint(to, amount);
    }
    
    // 只有 BURNER_ROLE 可以销毁
    function burn(uint256 amount) public onlyRole(BURNER_ROLE) {
        _burn(msg.sender, amount);
    }
}

// ============================================
// 4. 使用 ReentrancyGuard
// ============================================

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract SecureVault is ReentrancyGuard {
    mapping(address => uint) public balances;
    
    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }
    
    // nonReentrant 修饰符防止重入攻击
    function withdraw(uint amount) public nonReentrant {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        
        balances[msg.sender] -= amount;
        
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");
    }
}

// ============================================
// 5. 使用 SafeERC20（安全的代币交互）
// ============================================

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract TokenVault {
    using SafeERC20 for IERC20;
    
    IERC20 public token;
    mapping(address => uint) public deposits;
    
    constructor(address _token) {
        token = IERC20(_token);
    }
    
    function deposit(uint amount) public {
        // SafeERC20 会处理返回值检查和错误
        token.safeTransferFrom(msg.sender, address(this), amount);
        deposits[msg.sender] += amount;
    }
    
    function withdraw(uint amount) public {
        require(deposits[msg.sender] >= amount, "Insufficient deposit");
        deposits[msg.sender] -= amount;
        token.safeTransfer(msg.sender, amount);
    }
}

// ============================================
// 6. 使用 Counters（ID 生成器）
// ============================================

import "@openzeppelin/contracts/utils/Counters.sol";

contract NFTWithCounters {
    using Counters for Counters.Counter;
    
    Counters.Counter private _tokenIdCounter;
    
    function mint(address to) public returns (uint256) {
        uint256 tokenId = _tokenIdCounter.current();
        _tokenIdCounter.increment();
        
        // 铸造 NFT...
        
        return tokenId;
    }
}

// ============================================
// 7. 完整的生产级 ERC20（使用 OpenZeppelin）
// ============================================

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

contract ProductionToken is ERC20, ERC20Burnable, ERC20Pausable, AccessControl {
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    
    constructor() ERC20("Production Token", "PROD") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(PAUSER_ROLE, msg.sender);
        _grantRole(MINTER_ROLE, msg.sender);
        
        _mint(msg.sender, 1000000 * 10**decimals());
    }
    
    function pause() public onlyRole(PAUSER_ROLE) {
        _pause();
    }
    
    function unpause() public onlyRole(PAUSER_ROLE) {
        _unpause();
    }
    
    function mint(address to, uint256 amount) public onlyRole(MINTER_ROLE) {
        _mint(to, amount);
    }
    
    // 重写需要的 hooks
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 amount
    ) internal override(ERC20, ERC20Pausable) {
        super._beforeTokenTransfer(from, to, amount);
    }
}
*/

/**
 * ============================================
 * OpenZeppelin vs 手写对比
 * ============================================
 * 
 * 手写 ERC20：
 * ✅ 优点：
 *   - 完全理解每一行代码
 *   - 可以高度定制
 *   - 学习底层原理
 *   - Gas 可能更优化（如果做得好）
 * 
 * ❌ 缺点：
 *   - 开发时间长
 *   - 可能有安全漏洞
 *   - 需要自己测试和审计
 *   - 维护成本高
 * 
 * OpenZeppelin：
 * ✅ 优点：
 *   - 开发速度快
 *   - 经过审计，安全性高
 *   - 社区支持好
 *   - 标准实现，兼容性好
 *   - 持续维护和更新
 * 
 * ❌ 缺点：
 *   - 需要理解库的工作方式
 *   - 可能包含不需要的功能
 *   - Gas 可能不是最优（为了通用性）
 *   - 依赖外部库
 * 
 * ============================================
 * 使用建议
 * ============================================
 * 
 * 学习阶段：
 *   1-3个月：手写所有功能
 *   3-6个月：开始使用 OpenZeppelin
 *   6个月+：熟练使用，必要时手写定制
 * 
 * 生产环境：
 *   - 标准功能：优先用 OpenZeppelin
 *   - 特殊需求：手写或扩展 OpenZeppelin
 *   - 关键合约：OpenZeppelin + 专业审计
 * 
 * 何时手写：
 *   - 学习目的
 *   - 需要特殊优化
 *   - OpenZeppelin 不支持的功能
 *   - 需要完全控制
 * 
 * 何时用 OpenZeppelin：
 *   - 生产环境
 *   - 时间紧迫
 *   - 标准代币实现
 *   - 团队协作项目
 * 
 * ============================================
 */

// 占位符合约（因为没有安装 OpenZeppelin，避免编译错误）
contract Placeholder {
    string public message = "Install OpenZeppelin to use these examples: npm install @openzeppelin/contracts";
}

