// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {Calculator} from "./Calculator.sol";
import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";

contract CalculatorTest is Test {
    Calculator calculator;

    function setUp() public {
        calculator = new Calculator();
    }

    function test_calc() public {
        assertEq(calculator.add(1, 2), 3, "Add 1 + 2 should be 3");
        assertEq(calculator.add(0, 0), 0, "Add 0 + 0 should be 0");
        assertEq(calculator.add(1, 0), 1, "Add 1 + 0 should be 1");
        assertEq(
            calculator.add(1, 1e18),
            1e18 + 1,
            "Add 1 + 1e18 should be 1e18 + 1"
        );

        assertEq(calculator.subtract(2, 1), 1, "Subtract 2 - 1 should be 1");
        assertEq(calculator.subtract(1, 1), 0, "Subtract 1 - 1 should be 0");
        assertEq(calculator.subtract(1, 0), 1, "Subtract 1 - 0 should be 1");
        
        // 测试下溢情况：1 - 2 应该 revert（因为 uint256 不能是负数）
        vm.expectRevert(); // 期望下一行会 revert
        calculator.subtractUnsafe(1, 2); // 这会触发下溢保护并 revert
        vm.expectRevert(); // 期望下一行会 revert
        calculator.subtractSafe(1, 2); // 这会触发下溢保护并 revert
        

        assertEq(calculator.multiply(2, 3), 6, "Multiply 2 * 3 should be 6");
        assertEq(calculator.multiply(0, 0), 0, "Multiply 0 * 0 should be 0");
        assertEq(calculator.multiply(1, 0), 0, "Multiply 1 * 0 should be 0");
        assertEq(
            calculator.multiply(1, 1e18),
            1e18,
            "Multiply 1 * 1e18 should be 1e18"
        );

        assertEq(calculator.divide(6, 2), 3, "Divide 6 / 2 should be 3");
        assertEq(calculator.divide(0, 1), 0, "Divide 0 / 1 should be 0");
        assertEq(calculator.divide(1, 1), 1, "Divide 1 / 1 should be 1");
        assertEq(calculator.divide(3, 2), 1, "Divide 3 / 2 should be 1");
        assertEq(calculator.divide(2, 3), 0, "Divide 2 / 3 should be 0");
        assertEq(calculator.divide(1, 1e18), 0, "Divide 1 / 1e18 should be 0");
        assertEq(
            calculator.divide(1e18, 1),
            1e18,
            "Divide 1e18 / 1 should be 1e18"
        );
        assertEq(
            calculator.divide(1e18, 1e18),
            1,
            "Divide 1e18 / 1e18 should be 1"
        );

        assertEq(calculator.power(2, 3), 8, "Power 2 ^ 3 should be 8");
        assertEq(calculator.power(0, 0), 1, "Power 0 ^ 0 should be 1");
        assertEq(calculator.power(1, 0), 1, "Power 1 ^ 0 should be 1");
        assertEq(calculator.power(1, 1), 1, "Power 1 ^ 1 should be 1");
        assertEq(calculator.power(1, 1e18), 1, "Power 1 ^ 1e18 should be 1");
        assertEq(calculator.power(1e18, 0), 1, "Power 1e18 ^ 0 should be 1");
        assertEq(
            calculator.power(1e18, 1),
            1e18,
            "Power 1e18 ^ 1 should be 1e18"
        );

        assertEq(calculator.factorial(3), 6, "Factorial 3 should be 6");
    }

    // function testFuzz_Calc(uint256 a, uint256 b) public {
    //     assertEq(calculator.add(a, b), a + b, "Add a + b should be a + b");
    //     assertEq(
    //         calculator.subtract(a, b),
    //         int256(a - b),
    //         "Subtract a - b should be a - b"
    //     );
    //     assertEq(
    //         calculator.multiply(a, b),
    //         a * b,
    //         "Multiply a * b should be a * b"
    //     );
    //     assertEq(
    //         calculator.divide(a, b),
    //         a / b,
    //         "Divide a / b should be a / b"
    //     );
    //     assertEq(calculator.power(a, b), a ** b, "Power a ^ b should be a ^ b");
    //     assertEq(
    //         calculator.factorial(a),
    //         calculator.factorial(a),
    //         "Factorial a should be factorial a"
    //     );
    // }
}
