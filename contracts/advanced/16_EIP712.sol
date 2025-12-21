// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 16_EIP712 - EIP-712结构化签名
 * @notice 对应第19课：签名验证与链下授权
 * @dev EIP-712让签名更可读、更安全
 */

contract EIP712Example {
    bytes32 public DOMAIN_SEPARATOR;
    
    struct Transfer {
        address from;
        address to;
        uint256 amount;
        uint256 nonce;
    }
    
    bytes32 public constant TRANSFER_TYPEHASH = keccak256(
        "Transfer(address from,address to,uint256 amount,uint256 nonce)"
    );
    
    mapping(address => uint256) public nonces;
    mapping(address => uint256) public balances;
    
    constructor() {
        DOMAIN_SEPARATOR = keccak256(
            abi.encode(
                keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"),
                keccak256(bytes("MyToken")),
                keccak256(bytes("1")),
                block.chainid,
                address(this)
            )
        );
    }
    
    function executeTransfer(
        Transfer memory transfer,
        bytes memory signature
    ) public {
        bytes32 structHash = keccak256(
            abi.encode(
                TRANSFER_TYPEHASH,
                transfer.from,
                transfer.to,
                transfer.amount,
                transfer.nonce
            )
        );
        
        bytes32 digest = keccak256(
            abi.encodePacked("\x19\x01", DOMAIN_SEPARATOR, structHash)
        );
        
        address signer = recoverSigner(digest, signature);
        require(signer == transfer.from, "Invalid signature");
        require(nonces[transfer.from] == transfer.nonce, "Invalid nonce");
        require(balances[transfer.from] >= transfer.amount, "Insufficient balance");
        
        nonces[transfer.from]++;
        balances[transfer.from] -= transfer.amount;
        balances[transfer.to] += transfer.amount;
    }
    
    function recoverSigner(bytes32 digest, bytes memory signature)
        internal
        pure
        returns (address)
    {
        require(signature.length == 65);
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
        return ecrecover(digest, v, r, s);
    }
    
    function mint(address to, uint256 amount) public {
        balances[to] += amount;
    }
}
