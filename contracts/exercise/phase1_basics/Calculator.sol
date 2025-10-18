// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

contract Calculator {
    error NegativeResult(uint256 a, uint256 b);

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
    function subtractUnsafe(uint256 a, uint256 b) public pure returns (uint256) {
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
