// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 10_ProxyPattern - 代理模式示例
 * @notice 对应第16课：合约升级与代理模式
 * @dev 包含：简易代理、逻辑合约V1/V2、透明代理、UUPS示例
 */

// ============================================
// 1. 简易代理合约
// ============================================
contract SimpleProxy {
    address public implementation; // 逻辑合约地址
    address public admin;
    
    constructor(address _implementation) {
        implementation = _implementation;
        admin = msg.sender;
    }
    
    // 升级逻辑合约
    function upgradeTo(address newImplementation) external {
        require(msg.sender == admin, "Not admin");
        implementation = newImplementation;
    }
    
    // Fallback: delegatecall 到逻辑合约
    fallback() external payable {
        address impl = implementation;
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }
    
    receive() external payable {}
}

// ============================================
// 2. 逻辑合约 V1
// ============================================
contract LogicV1 {
    address public implementation; // 占位，保持storage布局一致
    address public admin;         // 占位
    uint256 public value;
    
    function setValue(uint256 newValue) public {
        value = newValue;
    }
    
    function getValue() public view returns (uint256) {
        return value;
    }
}

// ============================================
// 3. 逻辑合约 V2 (升级版)
// ============================================
contract LogicV2 {
    address public implementation;
    address public admin;
    uint256 public value;
    
    function setValue(uint256 newValue) public {
        value = newValue * 2; // 新逻辑：翻倍
    }
    
    function getValue() public view returns (uint256) {
        return value;
    }
    
    // 新增功能
    function increment() public {
        value += 1;
    }
}

// ============================================
// 4. EIP-1967 标准代理（避免存储冲突）
// ============================================
contract EIP1967Proxy {
    // EIP-1967 标准slot
    bytes32 private constant IMPLEMENTATION_SLOT = 
        bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);
    bytes32 private constant ADMIN_SLOT = 
        bytes32(uint256(keccak256("eip1967.proxy.admin")) - 1);
    
    constructor(address _implementation, address _admin) {
        _setImplementation(_implementation);
        _setAdmin(_admin);
    }
    
    function _getImplementation() internal view returns (address impl) {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            impl := sload(slot)
        }
    }
    
    function _setImplementation(address newImplementation) internal {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            sstore(slot, newImplementation)
        }
    }
    
    function _getAdmin() internal view returns (address adm) {
        bytes32 slot = ADMIN_SLOT;
        assembly {
            adm := sload(slot)
        }
    }
    
    function _setAdmin(address newAdmin) internal {
        bytes32 slot = ADMIN_SLOT;
        assembly {
            sstore(slot, newAdmin)
        }
    }
    
    modifier ifAdmin() {
        if (msg.sender == _getAdmin()) {
            _;
        } else {
            _fallback();
        }
    }
    
    function upgradeTo(address newImplementation) external ifAdmin {
        _setImplementation(newImplementation);
    }
    
    function admin() external ifAdmin returns (address) {
        return _getAdmin();
    }
    
    fallback() external payable {
        _fallback();
    }
    
    receive() external payable {}
    
    function _fallback() internal {
        address impl = _getImplementation();
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }
}

// ============================================
// 5. UUPS 代理模式
// ============================================
contract UUPSProxy {
    bytes32 private constant IMPLEMENTATION_SLOT = 
        bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);
    
    constructor(address _implementation, bytes memory _data) {
        _setImplementation(_implementation);
        if (_data.length > 0) {
            (bool success,) = _implementation.delegatecall(_data);
            require(success, "Init failed");
        }
    }
    
    function _getImplementation() internal view returns (address impl) {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            impl := sload(slot)
        }
    }
    
    function _setImplementation(address newImplementation) internal {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            sstore(slot, newImplementation)
        }
    }
    
    // 注意：升级逻辑在逻辑合约中，不在代理合约
    
    fallback() external payable {
        address impl = _getImplementation();
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }
    
    receive() external payable {}
}

// ============================================
// 6. UUPS 逻辑合约（包含升级逻辑）
// ============================================
contract UUPSLogic {
    bytes32 private constant IMPLEMENTATION_SLOT = 
        bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);
    
    address public owner;
    uint256 public value;
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    
    function initialize(address _owner) public {
        require(owner == address(0), "Already initialized");
        owner = _owner;
    }
    
    // 升级函数在逻辑合约中
    function upgradeTo(address newImplementation) external onlyOwner {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            sstore(slot, newImplementation)
        }
    }
    
    function setValue(uint256 newValue) public {
        value = newValue;
    }
}
