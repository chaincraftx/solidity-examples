// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 18_ArbitrageBot - DEX套利机器人
 * @notice 对应第20课：闪电贷与套利
 * @dev 使用闪电贷在不同DEX之间套利
 */

interface IUniswapV2Router {
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);
    
    function WETH() external pure returns (address);
}

interface IERC20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface IPool {
    function flashLoanSimple(
        address receiverAddress,
        address asset,
        uint256 amount,
        bytes calldata params,
        uint16 referralCode
    ) external;
}

contract ArbitrageBot {
    IPool public immutable POOL;
    IUniswapV2Router public uniswapRouter;
    IUniswapV2Router public sushiswapRouter;
    address public owner;
    
    constructor(
        address _pool,
        address _uniswapRouter,
        address _sushiswapRouter
    ) {
        POOL = IPool(_pool);
        uniswapRouter = IUniswapV2Router(_uniswapRouter);
        sushiswapRouter = IUniswapV2Router(_sushiswapRouter);
        owner = msg.sender;
    }
    
    function executeArbitrage(address asset, uint256 amount) external {
        require(msg.sender == owner, "Not owner");
        
        bytes memory params = "";
        POOL.flashLoanSimple(address(this), asset, amount, params, 0);
    }
    
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address,
        bytes calldata
    ) external returns (bool) {
        require(msg.sender == address(POOL), "Not pool");
        
        // 1. 在Uniswap用USDC买ETH
        address[] memory path1 = new address[](2);
        path1[0] = asset; // USDC
        path1[1] = uniswapRouter.WETH(); // WETH
        
        IERC20(asset).approve(address(uniswapRouter), amount);
        uint256[] memory amounts1 = uniswapRouter.swapExactTokensForTokens(
            amount,
            0,
            path1,
            address(this),
            block.timestamp
        );
        
        uint256 ethAmount = amounts1[1];
        
        // 2. 在Sushiswap用ETH买回USDC
        address[] memory path2 = new address[](2);
        path2[0] = uniswapRouter.WETH();
        path2[1] = asset;
        
        IERC20(uniswapRouter.WETH()).approve(address(sushiswapRouter), ethAmount);
        uint256[] memory amounts2 = sushiswapRouter.swapExactTokensForTokens(
            ethAmount,
            amount + premium, // 至少要拿回借的钱+手续费
            path2,
            address(this),
            block.timestamp
        );
        
        // 3. 还款
        uint256 totalAmount = amount + premium;
        IERC20(asset).approve(address(POOL), totalAmount);
        
        // 利润留在合约中
        return true;
    }
    
    function withdrawProfit(address token) external {
        require(msg.sender == owner, "Not owner");
        uint256 balance = IERC20(token).balanceOf(address(this));
        IERC20(token).transfer(owner, balance);
    }
}
