// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 12_TimeLock - 时间锁
 * @notice 对应第17课：多签钱包与时间锁
 * @dev 延迟执行交易
 */

contract TimeLock {
    event QueueTransaction(bytes32 indexed txHash, address target, uint256 value, bytes data, uint256 eta);
    event ExecuteTransaction(bytes32 indexed txHash, address target, uint256 value, bytes data, uint256 eta);
    event CancelTransaction(bytes32 indexed txHash, address target, uint256 value, bytes data, uint256 eta);
    
    address public admin;
    uint256 public delay; // 延迟时间（秒）
    uint256 public constant GRACE_PERIOD = 7 days;
    
    mapping(bytes32 => bool) public queuedTransactions;
    
    modifier onlyAdmin() {
        require(msg.sender == admin, "Not admin");
        _;
    }
    
    constructor(uint256 _delay) {
        require(_delay >= 1 minutes, "Delay must be >= 1 minute");
        admin = msg.sender;
        delay = _delay;
    }
    
    function queueTransaction(
        address target,
        uint256 value,
        bytes memory data,
        uint256 eta
    ) public onlyAdmin returns (bytes32) {
        require(eta >= block.timestamp + delay, "ETA must be >= delay");
        
        bytes32 txHash = keccak256(abi.encode(target, value, data, eta));
        queuedTransactions[txHash] = true;
        
        emit QueueTransaction(txHash, target, value, data, eta);
        return txHash;
    }
    
    function executeTransaction(
        address target,
        uint256 value,
        bytes memory data,
        uint256 eta
    ) public payable onlyAdmin returns (bytes memory) {
        bytes32 txHash = keccak256(abi.encode(target, value, data, eta));
        require(queuedTransactions[txHash], "Tx not queued");
        require(block.timestamp >= eta, "Tx not ready");
        require(block.timestamp <= eta + GRACE_PERIOD, "Tx expired");
        
        queuedTransactions[txHash] = false;
        
        (bool success, bytes memory returnData) = target.call{value: value}(data);
        require(success, "Tx failed");
        
        emit ExecuteTransaction(txHash, target, value, data, eta);
        return returnData;
    }
    
    function cancelTransaction(
        address target,
        uint256 value,
        bytes memory data,
        uint256 eta
    ) public onlyAdmin {
        bytes32 txHash = keccak256(abi.encode(target, value, data, eta));
        queuedTransactions[txHash] = false;
        
        emit CancelTransaction(txHash, target, value, data, eta);
    }
}
