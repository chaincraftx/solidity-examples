// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 17_FlashLoan - 闪电贷示例
 * @notice 对应第20课：闪电贷与套利
 * @dev 注意：需要安装 @aave/core-v3，这里提供简化示例
 */

// 模拟Aave接口
interface IPool {
    function flashLoanSimple(
        address receiverAddress,
        address asset,
        uint256 amount,
        bytes calldata params,
        uint16 referralCode
    ) external;
}

interface IERC20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
}

abstract contract FlashLoanSimpleReceiverBase {
    IPool public immutable POOL;
    
    constructor(address pool) {
        POOL = IPool(pool);
    }
    
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address initiator,
        bytes calldata params
    ) external virtual returns (bool);
}

contract FlashLoanExample is FlashLoanSimpleReceiverBase {
    address public owner;
    
    constructor(address _pool) FlashLoanSimpleReceiverBase(_pool) {
        owner = msg.sender;
    }
    
    function requestFlashLoan(address asset, uint256 amount) public {
        require(msg.sender == owner, "Not owner");
        
        address receiverAddress = address(this);
        bytes memory params = "";
        uint16 referralCode = 0;
        
        POOL.flashLoanSimple(
            receiverAddress,
            asset,
            amount,
            params,
            referralCode
        );
    }
    
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address,
        bytes calldata
    ) external override returns (bool) {
        require(msg.sender == address(POOL), "Not pool");
        
        // 你的套利逻辑在这里
        // 例如：在不同DEX之间套利
        doArbitrage(asset, amount);
        
        // 还款
        uint256 totalAmount = amount + premium;
        IERC20(asset).approve(address(POOL), totalAmount);
        
        return true;
    }
    
    function doArbitrage(address asset, uint256 amount) internal {
        // 套利逻辑
        // 这里只是占位符
    }
    
    function withdrawProfit(address token) public {
        require(msg.sender == owner, "Not owner");
        uint256 balance = IERC20(token).balanceOf(address(this));
        IERC20(token).transfer(owner, balance);
    }
}
