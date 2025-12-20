// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第四阶段：常见安全漏洞和防护
 * 
 * 这个文件包含常见安全问题的示例和解决方案
 */

// ============================================
// 1. 重入攻击（Reentrancy Attack）
// ============================================

// ❌ 有漏洞的合约
contract VulnerableBank {
    mapping(address => uint) public balances;
    
    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }
    
    // 漏洞：先转账再更新余额
    function withdraw() public {
        uint amount = balances[msg.sender];
        
        // 危险！先转账
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");
        
        // 后更新余额（攻击者可以在这之前重入）
        balances[msg.sender] = 0;
    }
}

// ✅ 修复后的合约（使用 Checks-Effects-Interactions 模式）
contract SecureBank {
    mapping(address => uint) public balances;
    bool private locked;
    
    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }
    
    // 方法1：先更新状态再转账
    function withdraw() public {
        uint amount = balances[msg.sender];
        require(amount > 0, "No balance");
        
        // ✅ 先更新余额
        balances[msg.sender] = 0;
        
        // 再转账
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");
    }
    
    // 方法2：使用重入锁
    modifier noReentrancy() {
        require(!locked, "No reentrancy");
        locked = true;
        _;
        locked = false;
    }
    
    function withdrawWithLock() public noReentrancy {
        uint amount = balances[msg.sender];
        require(amount > 0, "No balance");
        
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");
        
        balances[msg.sender] = 0;
    }
}

// ============================================
// 2. 整数溢出（Solidity 0.8+ 自动检查）
// ============================================

contract OverflowExample {
    uint8 public num = 255;
    
    // Solidity 0.8+ 会自动回滚
    function overflow() public {
        num = num + 1;  // 会自动 revert
    }
    
    // 如果确实需要溢出行为，使用 unchecked
    function allowedOverflow() public {
        unchecked {
            num = num + 1;  // 会溢出到 0，不会 revert
        }
    }
}

// ============================================
// 3. 权限控制漏洞
// ============================================

// ❌ 错误：使用 tx.origin
contract VulnerableAuth {
    address public owner;
    
    constructor() {
        owner = msg.sender;
    }
    
    // 漏洞：使用 tx.origin
    function dangerousWithdraw() public {
        require(tx.origin == owner, "Not owner");  // ❌ 可以被钓鱼攻击
        payable(owner).transfer(address(this).balance);
    }
}

// ✅ 正确：使用 msg.sender
contract SecureAuth {
    address public owner;
    
    constructor() {
        owner = msg.sender;
    }
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");  // ✅ 使用 msg.sender
        _;
    }
    
    function withdraw() public onlyOwner {
        payable(owner).transfer(address(this).balance);
    }
}

// ============================================
// 4. 前置交易（Front-running）防护
// ============================================

contract CommitRevealScheme {
    // 承诺-披露模式防止前置交易
    
    mapping(address => bytes32) public commitments;
    mapping(address => uint) public reveals;
    
    // 第一步：提交承诺（哈希）
    function commit(bytes32 commitment) public {
        commitments[msg.sender] = commitment;
    }
    
    // 第二步：披露原始值
    function reveal(uint value, bytes32 salt) public {
        // 验证承诺
        require(
            commitments[msg.sender] == keccak256(abi.encodePacked(value, salt)),
            "Invalid commitment"
        );
        
        reveals[msg.sender] = value;
        delete commitments[msg.sender];
    }
}

// ============================================
// 5. 时间戳依赖
// ============================================

contract TimestampSecurity {
    // ❌ 危险：依赖 block.timestamp 生成随机数
    function dangerousRandom() public view returns (uint) {
        // 矿工可以操纵 timestamp（约 15 秒范围）
        return uint(keccak256(abi.encodePacked(block.timestamp))) % 100;
    }
    
    // ✅ 安全：用于时间范围判断是可以的
    function isExpired(uint deadline) public view returns (bool) {
        // 允许 15 秒的误差是可接受的
        return block.timestamp > deadline;
    }
    
    // ✅ 更好：使用 Chainlink VRF 生成真随机数（实际应用中）
}

// ============================================
// 6. 拒绝服务（DoS）攻击
// ============================================

// ❌ 有漏洞：循环转账给所有人
contract VulnerableAirdrop {
    address[] public recipients;
    
    function airdrop() public payable {
        uint amountEach = msg.value / recipients.length;
        
        // 危险！如果某个地址拒绝接收，整个 airdrop 失败
        for (uint i = 0; i < recipients.length; i++) {
            payable(recipients[i]).transfer(amountEach);
        }
    }
}

// ✅ 修复：使用 Pull Payment 模式
contract SecureAirdrop {
    mapping(address => uint) public pendingWithdrawals;
    
    function airdrop(address[] memory recipients) public payable {
        uint amountEach = msg.value / recipients.length;
        
        // 不直接转账，而是记录可提取金额
        for (uint i = 0; i < recipients.length; i++) {
            pendingWithdrawals[recipients[i]] += amountEach;
        }
    }
    
    // 用户自己提取
    function withdraw() public {
        uint amount = pendingWithdrawals[msg.sender];
        require(amount > 0, "No pending withdrawal");
        
        pendingWithdrawals[msg.sender] = 0;
        payable(msg.sender).transfer(amount);
    }
}

// ============================================
// 7. 委托调用（delegatecall）安全
// ============================================

contract DelegateCallExample {
    uint public value;
    
    // ❌ 危险：delegatecall 使用不当会导致存储槽冲突
    function dangerousDelegateCall(address target) public {
        // delegatecall 会在当前合约的上下文中执行目标合约的代码
        (bool success, ) = target.delegatecall(
            abi.encodeWithSignature("setValue(uint256)", 123)
        );
        require(success, "Delegatecall failed");
    }
    
    // ✅ 安全使用需要确保：
    // 1. 目标合约的存储布局与当前合约匹配
    // 2. 目标合约是受信任的
    // 3. 仔细审计所有 delegatecall
}

// ============================================
// 8. 自毁（selfdestruct）风险
// ============================================

contract SelfdestructExample {
    // 注意：selfdestruct 在未来的以太坊版本中可能被移除
    
    address public owner;
    
    constructor() {
        owner = msg.sender;
    }
    
    // 自毁函数（应该非常谨慎使用）
    function destroy() public {
        require(msg.sender == owner, "Not owner");
        selfdestruct(payable(owner));
    }
}

// ============================================
// 总结：安全最佳实践
// ============================================

/**
 * 1. Checks-Effects-Interactions 模式
 *    - 先检查条件
 *    - 再修改状态
 *    - 最后与外部交互
 * 
 * 2. 使用 msg.sender 而不是 tx.origin
 * 
 * 3. 防止重入攻击
 *    - 先更新状态再转账
 *    - 使用重入锁
 * 
 * 4. 避免循环中的外部调用
 *    - 使用 Pull Payment 模式
 * 
 * 5. 谨慎使用 delegatecall
 * 
 * 6. 不要依赖 block.timestamp 生成随机数
 * 
 * 7. 始终检查外部调用的返回值
 * 
 * 8. 使用最新版本的 Solidity
 *    - 0.8+ 自动检查溢出
 *    - 更好的错误处理
 * 
 * 9. 编写完整的测试
 * 
 * 10. 进行安全审计
 */

