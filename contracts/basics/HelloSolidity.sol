// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

// 这是一个最简单的合约，用来入门
contract HelloSolidity {
    // 状态变量：存储在区块链上
    string public message = "Hello, Solidity!";

    // 函数：修改状态变量
    function updateMessage(string memory newMessage) public {
        message = newMessage;
    }
}
