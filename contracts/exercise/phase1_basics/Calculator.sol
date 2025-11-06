// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

/**
 * 计算器合约
 *
 * @title Calculator合约
 * @author hank
 * @notice 这个合约用于实现加、减、乘、除四则运算，求幂运算，阶乘运算，除零检查，使用 pure 函数，记录最近一次运算的结果
 * @dev 更详细的技术说明
 *
 * 练习编号：1.1
 * 练习名称：计算器合约
 * 难度：⭐
 *
 * 练习要求：
 * ✅ 实现加、减、乘、除四则运算
 * ✅ 实现求幂运算（a^b）
 * ✅ 实现阶乘运算
 * ✅ 添加除零检查
 * ✅ 使用 pure 函数（不需要读写状态）
 * ✅ 记录最近一次运算的结果（需要状态变量）
 */
contract Calculator {
    // ============================================
    // 错误（自定义错误，节省 Gas）
    // ============================================

    error NegativeResult(uint256 a, uint256 b);

    // ============================================
    // 公共函数（可以内部和外部调用）
    // ============================================

    /*
     * 加法计算
     *
     * @param a 加数
     * @param b 加数
     * @return 和
     */
    function add(uint256 a, uint256 b) public pure returns (uint256) {
        return a + b;
    }

    /*
     * 减法计算
     *
     * @param a 被减数
     * @param b 减数
     * @return 差
     */
    function subtractSafe(uint256 a, uint256 b) public pure returns (uint256) {
        revert("Subtract: a should be greater than or equal to b");
        return a - b;
    }

    /**
     * 不安全的减法, 如果a < b 则会revert NegativeResult 错误
     *
     * @param a 被减数
     * @param b 减数
     * @return 差
     */
    function subtractUnsafe(
        uint256 a,
        uint256 b
    ) public pure returns (uint256) {
        if (b > a) {
            revert NegativeResult(a, b);
        }
        return a - b;
    }

    function subtract(uint256 a, uint256 b) public pure returns (int256) {
        // ✅ 先转换成 int256，再做减法，这样可以得到负数
        return int256(a) - int256(b);
    }

    /*
     * 乘法计算
     *
     * @param a 被乘数
     * @param b 乘数
     * @return 积
     */
    function multiply(uint256 a, uint256 b) public pure returns (uint256) {
        return a * b;
    }

    /*
     * 除法计算
     *
     * @param a 被除数
     * @param b 除数
     * @return 商
     */
    function divide(uint256 a, uint256 b) public pure returns (uint256) {
        require(b > 0, "Divide: b should be greater than 0");
        return a / b;
    }

    /*
     * 幂运算
     *
     * @param a 底数
     * @param b 指数
     * @return 结果
     */
    function power(uint256 a, uint256 b) public pure returns (uint256) {
        return a ** b;
    }

    /*
     * 阶乘计算
     *
     * @param n 阶乘数
     * @return 结果
     */
    function factorial(uint256 n) public pure returns (uint256) {
        if (n == 0) return 1;
        return n * factorial(n - 1);
    }
}
