// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第二阶段：继承、接口和修饰符
 * 
 * 学习重点：
 * - 合约继承
 * - 抽象合约和接口
 * - 自定义修饰符
 * - 多合约交互
 */

// ============================================
// 1. 基础继承
// ============================================

// 父合约
contract Ownable {
    address public owner;
    
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    
    constructor() {
        owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }
    
    // 自定义修饰符
    modifier onlyOwner() {
        require(msg.sender == owner, "Not the owner");
        _;
    }
    
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "Invalid address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }
}

// 子合约继承 Ownable
contract OwnedContract is Ownable {
    uint public value;
    
    // 使用父合约的修饰符
    function setValue(uint _value) public onlyOwner {
        value = _value;
    }
}

// ============================================
// 2. 多重继承
// ============================================

contract Pausable {
    bool public paused;
    
    event Paused(address account);
    event Unpaused(address account);
    
    modifier whenNotPaused() {
        require(!paused, "Contract is paused");
        _;
    }
    
    modifier whenPaused() {
        require(paused, "Contract is not paused");
        _;
    }
    
    function _pause() internal {
        paused = true;
        emit Paused(msg.sender);
    }
    
    function _unpause() internal {
        paused = false;
        emit Unpaused(msg.sender);
    }
}

// 多重继承（继承顺序很重要！）
contract PausableToken is Ownable, Pausable {
    mapping(address => uint) public balances;
    
    // 组合多个修饰符
    function transfer(address to, uint amount) public whenNotPaused {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
    
    // 只有 owner 可以暂停
    function pause() public onlyOwner {
        _pause();
    }
    
    function unpause() public onlyOwner {
        _unpause();
    }
}

// ============================================
// 3. 抽象合约
// ============================================

// 抽象合约（有未实现的函数）
abstract contract Animal {
    string public name;
    
    constructor(string memory _name) {
        name = _name;
    }
    
    // 抽象函数（必须被子合约实现）
    function makeSound() public virtual returns (string memory);
    
    // 普通函数
    function sleep() public pure returns (string memory) {
        return "Zzz...";
    }
}

// 实现抽象合约
contract Dog is Animal {
    constructor(string memory _name) Animal(_name) {}
    
    function makeSound() public pure override returns (string memory) {
        return "Woof!";
    }
}

contract Cat is Animal {
    constructor(string memory _name) Animal(_name) {}
    
    function makeSound() public pure override returns (string memory) {
        return "Meow!";
    }
}

// ============================================
// 4. 接口
// ============================================

// 定义接口
interface IERC20 {
    function totalSupply() external view returns (uint);
    function balanceOf(address account) external view returns (uint);
    function transfer(address recipient, uint amount) external returns (bool);
    
    event Transfer(address indexed from, address indexed to, uint value);
}

// 使用接口与其他合约交互
contract TokenUser {
    // 通过接口调用其他合约
    function getBalance(address tokenAddress, address account) public view returns (uint) {
        IERC20 token = IERC20(tokenAddress);
        return token.balanceOf(account);
    }
    
    function transferToken(address tokenAddress, address to, uint amount) public {
        IERC20 token = IERC20(tokenAddress);
        require(token.transfer(to, amount), "Transfer failed");
    }
}

// ============================================
// 5. 虚函数和重写
// ============================================

contract Base {
    uint public x;
    
    // 虚函数可以被重写
    function setValue(uint _x) public virtual {
        x = _x;
    }
    
    // 非虚函数不能被重写
    function getValue() public view returns (uint) {
        return x;
    }
}

contract Derived is Base {
    // 重写父合约的函数
    function setValue(uint _x) public override {
        // 调用父合约的函数
        super.setValue(_x);
        
        // 添加额外逻辑
        x = x * 2;
    }
}

// ============================================
// 6. 复杂修饰符示例
// ============================================

contract AdvancedModifiers {
    address public owner;
    bool public locked;
    mapping(address => bool) public whitelist;
    
    constructor() {
        owner = msg.sender;
    }
    
    // 修饰符可以接收参数
    modifier onlyRole(address account) {
        require(msg.sender == account, "Unauthorized");
        _;
    }
    
    // 修饰符可以有多个
    modifier whenNotLocked() {
        require(!locked, "Contract is locked");
        _;
    }
    
    modifier onlyWhitelisted() {
        require(whitelist[msg.sender], "Not whitelisted");
        _;
    }
    
    // 防重入修饰符（简化版）
    modifier noReentrancy() {
        require(!locked, "No reentrancy");
        locked = true;
        _;
        locked = false;
    }
    
    // 组合多个修饰符
    function sensitiveOperation() 
        public 
        onlyRole(owner) 
        whenNotLocked 
        onlyWhitelisted 
    {
        // 执行敏感操作
    }
    
    // 使用防重入修饰符
    function withdraw() public noReentrancy {
        // 提款逻辑
        payable(msg.sender).transfer(address(this).balance);
    }
    
    // 管理白名单
    function addToWhitelist(address account) public onlyRole(owner) {
        whitelist[account] = true;
    }
}

