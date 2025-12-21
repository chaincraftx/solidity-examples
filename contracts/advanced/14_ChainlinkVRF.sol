// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 14_ChainlinkVRF - Chainlink可验证随机数
 * @notice 对应第18课：预言机与Chainlink  
 * @dev 注意：需要安装 @chainlink/contracts，这里提供简化示例
 */

// 模拟VRF接口
interface VRFCoordinatorV2Interface {
    function requestRandomWords(
        bytes32 keyHash,
        uint64 subId,
        uint16 minimumRequestConfirmations,
        uint32 callbackGasLimit,
        uint32 numWords
    ) external returns (uint256 requestId);
}

abstract contract VRFConsumerBaseV2 {
    function fulfillRandomWords(uint256 requestId, uint256[] memory randomWords) internal virtual;
}

contract Lottery is VRFConsumerBaseV2 {
    VRFCoordinatorV2Interface COORDINATOR;
    
    uint64 subscriptionId;
    bytes32 keyHash;
    
    uint256 public randomResult;
    address[] public players;
    address public winner;
    
    constructor(
        uint64 _subscriptionId,
        address vrfCoordinator,
        bytes32 _keyHash
    ) {
        COORDINATOR = VRFCoordinatorV2Interface(vrfCoordinator);
        subscriptionId = _subscriptionId;
        keyHash = _keyHash;
    }
    
    function enter() public payable {
        require(msg.value == 0.01 ether, "Entry fee is 0.01 ETH");
        players.push(msg.sender);
    }
    
    function pickWinner() public {
        require(players.length > 0, "No players");
        COORDINATOR.requestRandomWords(keyHash, subscriptionId, 3, 100000, 1);
    }
    
    function fulfillRandomWords(uint256, uint256[] memory randomWords) internal override {
        randomResult = randomWords[0];
        uint256 index = randomResult % players.length;
        winner = players[index];
        payable(winner).transfer(address(this).balance);
        players = new address[](0);
    }
    
    function getPlayers() public view returns (address[] memory) {
        return players;
    }
}
