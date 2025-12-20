// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第三阶段：手写 ERC721 NFT
 * 
 * 完全从零实现 ERC721 标准，不使用任何库
 * 
 * ERC721 标准接口：
 * https://eips.ethereum.org/EIPS/eip-721
 * 
 * 学习重点：
 * - 唯一性管理
 * - 所有权追踪
 * - 授权机制（单个授权 vs 批量授权）
 * - 安全转账
 */

contract HandwrittenERC721 {
    // ============================================
    // 状态变量
    // ============================================
    
    string public name;
    string public symbol;
    
    // tokenId => owner
    mapping(uint256 => address) private _owners;
    
    // owner => token count
    mapping(address => uint256) private _balances;
    
    // tokenId => approved address
    mapping(uint256 => address) private _tokenApprovals;
    
    // owner => operator => approved
    mapping(address => mapping(address => bool)) private _operatorApprovals;
    
    // tokenId => tokenURI
    mapping(uint256 => string) private _tokenURIs;
    
    // ============================================
    // 事件（ERC721 标准要求）
    // ============================================
    
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    
    // ============================================
    // 构造函数
    // ============================================
    
    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
    }
    
    // ============================================
    // ERC721 标准函数
    // ============================================
    
    /**
     * @dev 返回指定地址拥有的 NFT 数量
     */
    function balanceOf(address owner) public view returns (uint256) {
        require(owner != address(0), "Balance query for zero address");
        return _balances[owner];
    }
    
    /**
     * @dev 返回指定 tokenId 的所有者
     */
    function ownerOf(uint256 tokenId) public view returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "Token does not exist");
        return owner;
    }
    
    /**
     * @dev 安全转账（会检查接收方是否能接收 NFT）
     */
    function safeTransferFrom(address from, address to, uint256 tokenId) public {
        safeTransferFrom(from, to, tokenId, "");
    }
    
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) public {
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not approved");
        _safeTransfer(from, to, tokenId, data);
    }
    
    /**
     * @dev 普通转账
     */
    function transferFrom(address from, address to, uint256 tokenId) public {
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not approved");
        _transfer(from, to, tokenId);
    }
    
    /**
     * @dev 授权指定地址操作指定的 tokenId
     */
    function approve(address to, uint256 tokenId) public {
        address owner = ownerOf(tokenId);
        require(to != owner, "Approval to current owner");
        require(
            msg.sender == owner || isApprovedForAll(owner, msg.sender),
            "Not authorized"
        );
        
        _approve(to, tokenId);
    }
    
    /**
     * @dev 批量授权操作者
     */
    function setApprovalForAll(address operator, bool approved) public {
        require(operator != msg.sender, "Approve to caller");
        
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }
    
    /**
     * @dev 查询 tokenId 的授权地址
     */
    function getApproved(uint256 tokenId) public view returns (address) {
        require(_owners[tokenId] != address(0), "Token does not exist");
        return _tokenApprovals[tokenId];
    }
    
    /**
     * @dev 查询 operator 是否被 owner 授权
     */
    function isApprovedForAll(address owner, address operator) public view returns (bool) {
        return _operatorApprovals[owner][operator];
    }
    
    // ============================================
    // 内部函数
    // ============================================
    
    /**
     * @dev 内部转账函数
     */
    function _transfer(address from, address to, uint256 tokenId) internal {
        require(ownerOf(tokenId) == from, "Transfer from incorrect owner");
        require(to != address(0), "Transfer to zero address");
        
        // 清除授权
        _approve(address(0), tokenId);
        
        // 更新余额
        _balances[from] -= 1;
        _balances[to] += 1;
        
        // 更新所有者
        _owners[tokenId] = to;
        
        emit Transfer(from, to, tokenId);
    }
    
    /**
     * @dev 安全转账（检查接收方）
     */
    function _safeTransfer(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) internal {
        _transfer(from, to, tokenId);
        require(_checkOnERC721Received(from, to, tokenId, data), "Transfer to non ERC721Receiver");
    }
    
    /**
     * @dev 铸造 NFT
     */
    function _mint(address to, uint256 tokenId) internal {
        require(to != address(0), "Mint to zero address");
        require(_owners[tokenId] == address(0), "Token already minted");
        
        _balances[to] += 1;
        _owners[tokenId] = to;
        
        emit Transfer(address(0), to, tokenId);
    }
    
    /**
     * @dev 销毁 NFT
     */
    function _burn(uint256 tokenId) internal {
        address owner = ownerOf(tokenId);
        
        // 清除授权
        _approve(address(0), tokenId);
        
        _balances[owner] -= 1;
        delete _owners[tokenId];
        
        // 清除元数据
        if (bytes(_tokenURIs[tokenId]).length != 0) {
            delete _tokenURIs[tokenId];
        }
        
        emit Transfer(owner, address(0), tokenId);
    }
    
    /**
     * @dev 设置授权
     */
    function _approve(address to, uint256 tokenId) internal {
        _tokenApprovals[tokenId] = to;
        emit Approval(ownerOf(tokenId), to, tokenId);
    }
    
    /**
     * @dev 检查 spender 是否被授权操作 tokenId
     */
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view returns (bool) {
        address owner = ownerOf(tokenId);
        return (
            spender == owner ||
            getApproved(tokenId) == spender ||
            isApprovedForAll(owner, spender)
        );
    }
    
    /**
     * @dev 检查接收方是否能接收 NFT（简化版）
     * 
     * 注意：完整实现需要检查接收方是否实现了 IERC721Receiver 接口
     * 这里简化处理：如果是合约地址则返回 false
     */
    function _checkOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) private view returns (bool) {
        // 简化版：只检查是否是合约地址
        uint256 size;
        assembly {
            size := extcodesize(to)
        }
        
        if (size == 0) {
            return true;  // 是 EOA（外部账户），可以接收
        }
        
        // 如果是合约，应该检查是否实现了 onERC721Received
        // 这里简化处理，返回 false
        return false;
    }
    
    // ============================================
    // 元数据扩展（可选，但很常用）
    // ============================================
    
    /**
     * @dev 设置 token 的元数据 URI
     */
    function _setTokenURI(uint256 tokenId, string memory uri) internal {
        require(_owners[tokenId] != address(0), "Token does not exist");
        _tokenURIs[tokenId] = uri;
    }
    
    /**
     * @dev 获取 token 的元数据 URI
     */
    function tokenURI(uint256 tokenId) public view returns (string memory) {
        require(_owners[tokenId] != address(0), "Token does not exist");
        return _tokenURIs[tokenId];
    }
}

// ============================================
// 完整的 NFT 实现示例
// ============================================

contract MyNFT is HandwrittenERC721 {
    uint256 private _tokenIdCounter;
    address public owner;
    
    constructor() HandwrittenERC721("MyNFT", "MNFT") {
        owner = msg.sender;
    }
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not the owner");
        _;
    }
    
    /**
     * @dev 铸造新 NFT
     */
    function mint(address to, string memory uri) public onlyOwner {
        uint256 tokenId = _tokenIdCounter;
        _tokenIdCounter++;
        
        _mint(to, tokenId);
        _setTokenURI(tokenId, uri);
    }
    
    /**
     * @dev 销毁 NFT
     */
    function burn(uint256 tokenId) public {
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not authorized");
        _burn(tokenId);
    }
    
    /**
     * @dev 获取下一个 tokenId
     */
    function getNextTokenId() public view returns (uint256) {
        return _tokenIdCounter;
    }
}

// ============================================
// NFT 市场合约示例（展示如何使用 ERC721）
// ============================================

contract SimpleNFTMarketplace {
    struct Listing {
        address seller;
        uint256 price;
        bool active;
    }
    
    // NFT 合约地址 => tokenId => Listing
    mapping(address => mapping(uint256 => Listing)) public listings;
    
    event Listed(address indexed nftContract, uint256 indexed tokenId, uint256 price);
    event Sold(address indexed nftContract, uint256 indexed tokenId, address buyer, uint256 price);
    event Cancelled(address indexed nftContract, uint256 indexed tokenId);
    
    /**
     * @dev 上架 NFT
     */
    function list(address nftContract, uint256 tokenId, uint256 price) public {
        HandwrittenERC721 nft = HandwrittenERC721(nftContract);
        
        require(nft.ownerOf(tokenId) == msg.sender, "Not the owner");
        require(
            nft.isApprovedForAll(msg.sender, address(this)) ||
            nft.getApproved(tokenId) == address(this),
            "Marketplace not approved"
        );
        require(price > 0, "Price must be greater than 0");
        
        listings[nftContract][tokenId] = Listing({
            seller: msg.sender,
            price: price,
            active: true
        });
        
        emit Listed(nftContract, tokenId, price);
    }
    
    /**
     * @dev 购买 NFT
     */
    function buy(address nftContract, uint256 tokenId) public payable {
        Listing storage listing = listings[nftContract][tokenId];
        
        require(listing.active, "Not for sale");
        require(msg.value >= listing.price, "Insufficient payment");
        
        address seller = listing.seller;
        uint256 price = listing.price;
        
        // 标记为已售出
        listing.active = false;
        
        // 转移 NFT
        HandwrittenERC721(nftContract).transferFrom(seller, msg.sender, tokenId);
        
        // 支付给卖家
        payable(seller).transfer(price);
        
        // 退还多余的 ETH
        if (msg.value > price) {
            payable(msg.sender).transfer(msg.value - price);
        }
        
        emit Sold(nftContract, tokenId, msg.sender, price);
    }
    
    /**
     * @dev 取消上架
     */
    function cancel(address nftContract, uint256 tokenId) public {
        Listing storage listing = listings[nftContract][tokenId];
        
        require(listing.active, "Not listed");
        require(listing.seller == msg.sender, "Not the seller");
        
        listing.active = false;
        
        emit Cancelled(nftContract, tokenId);
    }
}

