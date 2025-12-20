// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第五阶段：手写简化版 Uniswap V2（AMM）
 * 
 * 自动做市商（Automated Market Maker）原理
 * 
 * 核心公式：x * y = k（恒定乘积）
 * - x: TokenA 的数量
 * - y: TokenB 的数量
 * - k: 常数（乘积）
 * 
 * 学习重点：
 * - AMM 数学原理
 * - 流动性提供
 * - 价格发现机制
 * - 滑点计算
 */

// 简化的 ERC20 接口
interface IToken {
    function transferFrom(address from, address to, uint amount) external returns (bool);
    function transfer(address to, uint amount) external returns (bool);
    function balanceOf(address account) external view returns (uint);
}

contract SimpleAMM {
    // ============================================
    // 状态变量
    // ============================================
    
    IToken public tokenA;
    IToken public tokenB;
    
    uint public reserveA;  // TokenA 储备量
    uint public reserveB;  // TokenB 储备量
    
    uint public totalLiquidity;  // 总流动性份额
    mapping(address => uint) public liquidity;  // 每个地址的流动性份额
    
    // ============================================
    // 事件
    // ============================================
    
    event LiquidityAdded(address indexed provider, uint amountA, uint amountB, uint liquidityMinted);
    event LiquidityRemoved(address indexed provider, uint amountA, uint amountB, uint liquidityBurned);
    event Swap(address indexed trader, address indexed tokenIn, uint amountIn, uint amountOut);
    
    // ============================================
    // 构造函数
    // ============================================
    
    constructor(address _tokenA, address _tokenB) {
        tokenA = IToken(_tokenA);
        tokenB = IToken(_tokenB);
    }
    
    // ============================================
    // 核心功能
    // ============================================
    
    /**
     * @dev 添加流动性
     * 
     * 第一次添加：按提供的比例建立池子
     * 后续添加：必须按当前池子比例添加
     */
    function addLiquidity(uint amountA, uint amountB) public returns (uint liquidityMinted) {
        require(amountA > 0 && amountB > 0, "Amounts must be positive");
        
        // 转入代币
        require(tokenA.transferFrom(msg.sender, address(this), amountA), "TransferA failed");
        require(tokenB.transferFrom(msg.sender, address(this), amountB), "TransferB failed");
        
        if (totalLiquidity == 0) {
            // 第一次添加流动性
            liquidityMinted = sqrt(amountA * amountB);
        } else {
            // 后续添加：按比例计算流动性份额
            // 取两者中较小的比例，防止价格操纵
            uint liquidityA = (amountA * totalLiquidity) / reserveA;
            uint liquidityB = (amountB * totalLiquidity) / reserveB;
            liquidityMinted = liquidityA < liquidityB ? liquidityA : liquidityB;
        }
        
        require(liquidityMinted > 0, "Insufficient liquidity minted");
        
        // 更新状态
        liquidity[msg.sender] += liquidityMinted;
        totalLiquidity += liquidityMinted;
        reserveA += amountA;
        reserveB += amountB;
        
        emit LiquidityAdded(msg.sender, amountA, amountB, liquidityMinted);
    }
    
    /**
     * @dev 移除流动性
     */
    function removeLiquidity(uint liquidityAmount) public returns (uint amountA, uint amountB) {
        require(liquidityAmount > 0, "Amount must be positive");
        require(liquidity[msg.sender] >= liquidityAmount, "Insufficient liquidity");
        
        // 计算可提取的代币数量
        amountA = (liquidityAmount * reserveA) / totalLiquidity;
        amountB = (liquidityAmount * reserveB) / totalLiquidity;
        
        require(amountA > 0 && amountB > 0, "Insufficient liquidity burned");
        
        // 更新状态
        liquidity[msg.sender] -= liquidityAmount;
        totalLiquidity -= liquidityAmount;
        reserveA -= amountA;
        reserveB -= amountB;
        
        // 转出代币
        require(tokenA.transfer(msg.sender, amountA), "TransferA failed");
        require(tokenB.transfer(msg.sender, amountB), "TransferB failed");
        
        emit LiquidityRemoved(msg.sender, amountA, amountB, liquidityAmount);
    }
    
    /**
     * @dev TokenA 换 TokenB
     * 
     * 使用恒定乘积公式：x * y = k
     * (x + Δx) * (y - Δy) = k
     * Δy = y * Δx / (x + Δx)
     */
    function swapAForB(uint amountAIn) public returns (uint amountBOut) {
        require(amountAIn > 0, "Amount must be positive");
        
        // 计算输出量（扣除 0.3% 手续费）
        uint amountAInWithFee = amountAIn * 997;  // 99.7%
        amountBOut = (amountAInWithFee * reserveB) / (reserveA * 1000 + amountAInWithFee);
        
        require(amountBOut > 0, "Insufficient output amount");
        require(amountBOut < reserveB, "Insufficient liquidity");
        
        // 转入 TokenA
        require(tokenA.transferFrom(msg.sender, address(this), amountAIn), "TransferIn failed");
        
        // 转出 TokenB
        require(tokenB.transfer(msg.sender, amountBOut), "TransferOut failed");
        
        // 更新储备量
        reserveA += amountAIn;
        reserveB -= amountBOut;
        
        emit Swap(msg.sender, address(tokenA), amountAIn, amountBOut);
    }
    
    /**
     * @dev TokenB 换 TokenA
     */
    function swapBForA(uint amountBIn) public returns (uint amountAOut) {
        require(amountBIn > 0, "Amount must be positive");
        
        uint amountBInWithFee = amountBIn * 997;
        amountAOut = (amountBInWithFee * reserveA) / (reserveB * 1000 + amountBInWithFee);
        
        require(amountAOut > 0, "Insufficient output amount");
        require(amountAOut < reserveA, "Insufficient liquidity");
        
        require(tokenB.transferFrom(msg.sender, address(this), amountBIn), "TransferIn failed");
        require(tokenA.transfer(msg.sender, amountAOut), "TransferOut failed");
        
        reserveB += amountBIn;
        reserveA -= amountAOut;
        
        emit Swap(msg.sender, address(tokenB), amountBIn, amountAOut);
    }
    
    // ============================================
    // 查询函数
    // ============================================
    
    /**
     * @dev 获取交换价格（不执行交换）
     */
    function getAmountOut(uint amountIn, uint reserveIn, uint reserveOut) 
        public 
        pure 
        returns (uint) 
    {
        require(amountIn > 0, "Amount must be positive");
        require(reserveIn > 0 && reserveOut > 0, "Insufficient liquidity");
        
        uint amountInWithFee = amountIn * 997;
        uint numerator = amountInWithFee * reserveOut;
        uint denominator = (reserveIn * 1000) + amountInWithFee;
        
        return numerator / denominator;
    }
    
    /**
     * @dev 获取当前价格（TokenA 相对于 TokenB）
     */
    function getPrice() public view returns (uint) {
        require(reserveA > 0, "No liquidity");
        return (reserveB * 1e18) / reserveA;  // 放大 10^18 倍避免小数
    }
    
    // ============================================
    // 工具函数
    // ============================================
    
    /**
     * @dev 平方根函数（用于计算初始流动性）
     * Babylonian method
     */
    function sqrt(uint y) internal pure returns (uint z) {
        if (y > 3) {
            z = y;
            uint x = y / 2 + 1;
            while (x < z) {
                z = x;
                x = (y / x + x) / 2;
            }
        } else if (y != 0) {
            z = 1;
        }
    }
}

/**
 * ============================================
 * AMM 数学原理详解
 * ============================================
 * 
 * 恒定乘积公式：x * y = k
 * 
 * 示例：
 * 初始状态：
 *   reserveA = 1000 TokenA
 *   reserveB = 2000 TokenB
 *   k = 1000 * 2000 = 2,000,000
 *   当前价格 = 2000 / 1000 = 2 TokenB per TokenA
 * 
 * 用户用 100 TokenA 换 TokenB：
 *   新的 reserveA = 1000 + 100 = 1100
 *   k 必须保持不变: 2,000,000
 *   新的 reserveB = 2,000,000 / 1100 = 1818.18
 *   用户获得 = 2000 - 1818.18 = 181.82 TokenB
 * 
 * 新价格 = 1818.18 / 1100 = 1.65 TokenB per TokenA
 * （价格下降是因为 TokenA 增多，TokenB 减少）
 * 
 * 滑点 = (2 - 1.65) / 2 = 17.5%
 * （大额交易导致较大滑点）
 * 
 * 手续费：
 *   Uniswap V2 收取 0.3% 手续费
 *   实际公式：(x + Δx * 0.997) * (y - Δy) = k
 * 
 * ============================================
 */

