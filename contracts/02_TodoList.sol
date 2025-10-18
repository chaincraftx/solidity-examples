// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * 第一阶段实战项目：待办事项列表
 * 
 * 功能：
 * - 创建待办事项
 * - 标记完成/未完成
 * - 删除待办事项
 * - 查询待办事项
 * 
 * 学习重点：
 * - struct 结构体
 * - array 数组操作
 * - mapping 映射
 * - event 事件
 */

contract TodoList {
    // 定义待办事项结构
    struct Todo {
        string text;      // 待办内容
        bool completed;   // 是否完成
        uint createdAt;   // 创建时间
    }
    
    // 用户的待办事项列表（每个用户独立的列表）
    mapping(address => Todo[]) private userTodos;
    
    // 定义事件
    event TodoCreated(address indexed user, uint indexed todoId, string text);
    event TodoCompleted(address indexed user, uint indexed todoId);
    event TodoDeleted(address indexed user, uint indexed todoId);
    
    // 创建待办事项
    function createTodo(string memory _text) public {
        require(bytes(_text).length > 0, "Todo text cannot be empty");
        
        userTodos[msg.sender].push(Todo({
            text: _text,
            completed: false,
            createdAt: block.timestamp
        }));
        
        uint todoId = userTodos[msg.sender].length - 1;
        emit TodoCreated(msg.sender, todoId, _text);
    }
    
    // 获取待办事项
    function getTodo(uint _todoId) public view returns (
        string memory text,
        bool completed,
        uint createdAt
    ) {
        require(_todoId < userTodos[msg.sender].length, "Todo does not exist");
        
        Todo storage todo = userTodos[msg.sender][_todoId];
        return (todo.text, todo.completed, todo.createdAt);
    }
    
    // 获取所有待办事项（不推荐在生产中使用，可能 Gas 过高）
    function getAllTodos() public view returns (Todo[] memory) {
        return userTodos[msg.sender];
    }
    
    // 获取待办事项数量
    function getTodoCount() public view returns (uint) {
        return userTodos[msg.sender].length;
    }
    
    // 更新待办内容
    function updateTodoText(uint _todoId, string memory _newText) public {
        require(_todoId < userTodos[msg.sender].length, "Todo does not exist");
        require(bytes(_newText).length > 0, "Todo text cannot be empty");
        
        userTodos[msg.sender][_todoId].text = _newText;
    }
    
    // 切换完成状态
    function toggleCompleted(uint _todoId) public {
        require(_todoId < userTodos[msg.sender].length, "Todo does not exist");
        
        Todo storage todo = userTodos[msg.sender][_todoId];
        todo.completed = !todo.completed;
        
        if (todo.completed) {
            emit TodoCompleted(msg.sender, _todoId);
        }
    }
    
    // 删除待办事项
    function deleteTodo(uint _todoId) public {
        require(_todoId < userTodos[msg.sender].length, "Todo does not exist");
        
        // 方法1：用最后一个元素替换要删除的元素（改变顺序，节省 Gas）
        uint lastIndex = userTodos[msg.sender].length - 1;
        userTodos[msg.sender][_todoId] = userTodos[msg.sender][lastIndex];
        userTodos[msg.sender].pop();
        
        emit TodoDeleted(msg.sender, _todoId);
    }
    
    // 获取完成的待办数量
    function getCompletedCount() public view returns (uint) {
        uint completed = 0;
        for (uint i = 0; i < userTodos[msg.sender].length; i++) {
            if (userTodos[msg.sender][i].completed) {
                completed++;
            }
        }
        return completed;
    }
}

