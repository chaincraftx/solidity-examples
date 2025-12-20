// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 13_ChainlinkPriceFeed - Chainlink价格数据
 * @notice 对应第18课：预言机与Chainlink
 * @dev 注意：需要安装 @chainlink/contracts
 */

// 模拟Chainlink接口（实际使用需要import）
interface AggregatorV3Interface {
    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        );
    function decimals() external view returns (uint8);
}

contract PriceConsumer {
    AggregatorV3Interface internal priceFeed;
    
    constructor(address _priceFeed) {
        priceFeed = AggregatorV3Interface(_priceFeed);
    }
    
    function getLatestPrice() public view returns (int) {
        (
            /* uint80 roundID */,
            int price,
            /* uint startedAt */,
            /* uint timeStamp */,
            /* uint80 answeredInRound */
        ) = priceFeed.latestRoundData();
        return price;
    }
    
    function getDecimals() public view returns (uint8) {
        return priceFeed.decimals();
    }
}

// 简易借贷协议（使用Chainlink价格）
contract SimpleLending {
    AggregatorV3Interface internal ethPriceFeed;
    
    mapping(address => uint256) public collateral;
    mapping(address => uint256) public borrowed;
    
    uint256 public constant COLLATERAL_RATIO = 150;
    
    constructor(address _priceFeed) {
        ethPriceFeed = AggregatorV3Interface(_priceFeed);
    }
    
    function deposit() public payable {
        collateral[msg.sender] += msg.value;
    }
    
    function borrow(uint256 usdcAmount) public {
        uint256 ethPrice = uint256(getLatestPrice());
        uint256 collateralValue = (collateral[msg.sender] * ethPrice) / 1e8;
        uint256 maxBorrow = (collateralValue * 100) / COLLATERAL_RATIO;
        
        require(borrowed[msg.sender] + usdcAmount <= maxBorrow, "Insufficient collateral");
        borrowed[msg.sender] += usdcAmount;
    }
    
    function getLatestPrice() internal view returns (int) {
        (, int price, , , ) = ethPriceFeed.latestRoundData();
        return price;
    }
}
