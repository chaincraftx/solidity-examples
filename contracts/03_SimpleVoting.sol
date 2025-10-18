// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第一阶段实战项目：简单投票合约
 * 
 * 功能：
 * - 创建提案
 * - 投票（支持/反对）
 * - 查询投票结果
 * 
 * 学习重点：
 * - mapping 嵌套
 * - 状态管理
 * - 访问控制
 */

contract SimpleVoting {
    // 提案结构
    struct Proposal {
        string description;     // 提案描述
        uint yesVotes;         // 赞成票数
        uint noVotes;          // 反对票数
        uint deadline;         // 截止时间
        bool executed;         // 是否已执行
        address proposer;      // 提案人
    }
    
    // 提案列表
    Proposal[] public proposals;
    
    // 记录每个地址对每个提案的投票状态
    // proposalId => voter => hasVoted
    mapping(uint => mapping(address => bool)) public hasVoted;
    
    // 事件
    event ProposalCreated(uint indexed proposalId, string description, uint deadline);
    event Voted(uint indexed proposalId, address indexed voter, bool support);
    event ProposalExecuted(uint indexed proposalId, bool passed);
    
    // 创建提案
    function createProposal(string memory _description, uint _durationInDays) public {
        require(bytes(_description).length > 0, "Description cannot be empty");
        require(_durationInDays > 0, "Duration must be positive");
        
        uint deadline = block.timestamp + (_durationInDays * 1 days);
        
        proposals.push(Proposal({
            description: _description,
            yesVotes: 0,
            noVotes: 0,
            deadline: deadline,
            executed: false,
            proposer: msg.sender
        }));
        
        uint proposalId = proposals.length - 1;
        emit ProposalCreated(proposalId, _description, deadline);
    }
    
    // 投票
    function vote(uint _proposalId, bool _support) public {
        require(_proposalId < proposals.length, "Proposal does not exist");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");
        
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp < proposal.deadline, "Voting has ended");
        require(!proposal.executed, "Proposal already executed");
        
        // 记录投票
        hasVoted[_proposalId][msg.sender] = true;
        
        if (_support) {
            proposal.yesVotes++;
        } else {
            proposal.noVotes++;
        }
        
        emit Voted(_proposalId, msg.sender, _support);
    }
    
    // 查询提案详情
    function getProposal(uint _proposalId) public view returns (
        string memory description,
        uint yesVotes,
        uint noVotes,
        uint deadline,
        bool executed,
        bool isActive
    ) {
        require(_proposalId < proposals.length, "Proposal does not exist");
        
        Proposal storage proposal = proposals[_proposalId];
        
        return (
            proposal.description,
            proposal.yesVotes,
            proposal.noVotes,
            proposal.deadline,
            proposal.executed,
            block.timestamp < proposal.deadline
        );
    }
    
    // 获取提案数量
    function getProposalCount() public view returns (uint) {
        return proposals.length;
    }
    
    // 检查提案是否通过
    function isPassed(uint _proposalId) public view returns (bool) {
        require(_proposalId < proposals.length, "Proposal does not exist");
        
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp >= proposal.deadline, "Voting still active");
        
        return proposal.yesVotes > proposal.noVotes;
    }
    
    // 执行提案（简化版）
    function executeProposal(uint _proposalId) public {
        require(_proposalId < proposals.length, "Proposal does not exist");
        
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp >= proposal.deadline, "Voting still active");
        require(!proposal.executed, "Already executed");
        require(proposal.yesVotes > proposal.noVotes, "Proposal did not pass");
        
        proposal.executed = true;
        
        // 在这里执行提案的逻辑
        // 例如：转账、修改参数等
        
        emit ProposalExecuted(_proposalId, true);
    }
    
    // 取消提案（只有提案人可以，且在投票前）
    function cancelProposal(uint _proposalId) public {
        require(_proposalId < proposals.length, "Proposal does not exist");
        
        Proposal storage proposal = proposals[_proposalId];
        require(msg.sender == proposal.proposer, "Only proposer can cancel");
        require(proposal.yesVotes == 0 && proposal.noVotes == 0, "Voting has started");
        
        proposal.executed = true;  // 标记为已执行（相当于取消）
    }
}

