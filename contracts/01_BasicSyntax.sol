// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第一阶段：Solidity 基础语法
 * 
 * 这个文件包含所有基础语法的示例
 */

// ============================================
// 1. 数据类型和变量
// ============================================
contract DataTypes {
    // 1.1 值类型
    uint256 public myUint = 123;           // 无符号整数
    int256 public myInt = -123;            // 有符号整数
    bool public myBool = true;             // 布尔值
    address public myAddress = 0x1234567890123456789012345678901234567890;  // 地址
    bytes32 public myBytes32 = "Hello";    // 固定大小字节数组
    
    // 1.2 引用类型
    uint[] public myArray;                 // 动态数组
    mapping(address => uint) public myMapping;  // 映射
    
    struct Person {                        // 结构体
        string name;
        uint age;
    }
    Person public person;
    
    // 1.3 常量和不可变量
    uint public constant MY_CONSTANT = 100;       // 编译时常量
    address public immutable OWNER;               // 部署时常量
    
    constructor() {
        OWNER = msg.sender;
    }
    
    // 1.4 状态变量 vs 局部变量示例
    uint public stateVariable = 10;       // 状态变量（存储在链上）
    
    function localVariableExample() public view returns (uint) {
        uint localVariable = 20;          // 局部变量（临时存在）
        return stateVariable + localVariable;
    }
}

// ============================================
// 2. 函数
// ============================================
contract Functions {
    uint public count = 0;
    
    // 2.1 函数可见性
    function publicFunction() public {}              // 任何人可调用
    function externalFunction() external {}          // 只能外部调用
    function internalFunction() internal {}          // 只能内部和子合约调用
    function privateFunction() private {}            // 只能本合约调用
    
    // 2.2 函数修饰符
    function viewFunction() public view returns (uint) {
        return count;  // 只读，不修改状态
    }
    
    function pureFunction(uint a, uint b) public pure returns (uint) {
        return a + b;  // 不读取也不修改状态
    }
    
    function payableFunction() public payable {
        // 可以接收以太币
    }
    
    // 2.3 返回值
    function multipleReturns() public pure returns (uint, bool, string memory) {
        return (123, true, "Hello");
    }
    
    // 解构返回值
    function useMultipleReturns() public pure returns (uint) {
        (uint num, , ) = multipleReturns();  // 只取第一个返回值
        return num;
    }
    
    // 2.4 函数重载
    function add(uint a, uint b) public pure returns (uint) {
        return a + b;
    }
    
    function add(uint a, uint b, uint c) public pure returns (uint) {
        return a + b + c;
    }
}

// ============================================
// 3. 控制结构
// ============================================
contract ControlStructures {
    // 3.1 if/else
    function checkNumber(uint num) public pure returns (string memory) {
        if (num > 10) {
            return "Greater than 10";
        } else if (num == 10) {
            return "Equal to 10";
        } else {
            return "Less than 10";
        }
    }
    
    // 3.2 for 循环
    function sumArray(uint[] memory arr) public pure returns (uint) {
        uint sum = 0;
        for (uint i = 0; i < arr.length; i++) {
            sum += arr[i];
        }
        return sum;
    }
    
    // 3.3 while 循环
    function countdown(uint start) public pure returns (uint) {
        uint count = start;
        while (count > 0) {
            count--;
        }
        return count;
    }
    
    // 3.4 require/assert/revert
    function requireExample(uint num) public pure {
        require(num > 0, "Number must be positive");  // 用于验证输入
        // 继续执行...
    }
    
    function assertExample(uint a, uint b) public pure returns (uint) {
        uint result = a + b;
        assert(result >= a);  // 用于内部错误检查
        return result;
    }
    
    function revertExample(uint num) public pure {
        if (num == 0) {
            revert("Cannot be zero");  // 直接回滚
        }
    }
}

// ============================================
// 4. 基础概念
// ============================================
contract BasicConcepts {
    // 4.1 全局变量
    function globalVariables() public payable returns (
        address sender,
        uint value,
        uint timestamp,
        uint blockNumber
    ) {
        sender = msg.sender;           // 调用者地址
        value = msg.value;             // 发送的 ETH 数量（需要 payable）
        timestamp = block.timestamp;   // 当前区块时间戳
        blockNumber = block.number;    // 当前区块号
    }
    
    // 4.2 以太币单位
    function etherUnits() public pure returns (uint, uint, uint) {
        uint oneWei = 1 wei;
        uint oneGwei = 1 gwei;         // 1 gwei = 10^9 wei
        uint oneEther = 1 ether;       // 1 ether = 10^18 wei
        return (oneWei, oneGwei, oneEther);
    }
    
    // 4.3 接收和发送以太币
    // 接收 ETH
    receive() external payable {}
    
    // 查询合约余额
    function getBalance() public view returns (uint) {
        return address(this).balance;
    }
    
    // 发送 ETH
    function sendEther(address payable recipient, uint amount) public {
        require(address(this).balance >= amount, "Insufficient balance");
        recipient.transfer(amount);
    }
}

// ============================================
// 5. 事件（Events）
// ============================================
contract Events {
    // 定义事件
    event ValueChanged(uint indexed oldValue, uint indexed newValue, address changer);
    event Transfer(address indexed from, address indexed to, uint amount);
    
    uint public value;
    
    function setValue(uint newValue) public {
        uint oldValue = value;
        value = newValue;
        
        // 触发事件
        emit ValueChanged(oldValue, newValue, msg.sender);
    }
    
    function transfer(address to, uint amount) public {
        // 转账逻辑...
        
        emit Transfer(msg.sender, to, amount);
    }
}

// ============================================
// 6. 错误处理（Solidity 0.8.4+）
// ============================================
contract ErrorHandling {
    // 自定义错误（更省 Gas）
    error InsufficientBalance(uint requested, uint available);
    error Unauthorized(address caller);
    
    mapping(address => uint) public balances;
    
    function withdraw(uint amount) public {
        if (balances[msg.sender] < amount) {
            revert InsufficientBalance({
                requested: amount,
                available: balances[msg.sender]
            });
        }
        
        balances[msg.sender] -= amount;
    }
    
    function restrictedFunction() public view {
        if (msg.sender != address(0x123)) {
            revert Unauthorized(msg.sender);
        }
        // 继续执行...
    }
}

