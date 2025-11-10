// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {Test, console2} from "forge-std/Test.sol";
import {StudentGrades} from "../phase1_basics/StudentGrades.sol";

contract StudentGradesTest is Test {
    StudentGrades public studentGrades;

    function setUp() public {
        studentGrades = new StudentGrades();
    }

    function test_addStudent() public {
        studentGrades.addStudent("John Doe", 12345);
        assertEq(studentGrades.getStudentCount(), 1);
        (bytes32 name, uint no) = studentGrades.getStudent(12345);
        assertEq(name, "John Doe");
        assertEq(no, 12345);
    }

    function test_addScore() public {
        studentGrades.addStudent("John Doe", 12345);
        studentGrades.addScore(12345, 1, 85);
        assertEq(studentGrades.getStudentScore(12345, 1), 85);
        (bytes32 name, uint no) = studentGrades.getStudent(12345);
        assertEq(name, "John Doe");
        assertEq(no, 12345);
    }

    function test_getStudentScore() public {
        studentGrades.addStudent("John Doe", 12345);
        studentGrades.addScore(12345, 1, 85);
        assertEq(studentGrades.getStudentScore(12345, 1), 85);
    }

    function test_getStudentAverageScore() public {
        studentGrades.addStudent("John Doe", 12345);
        uint16 s1 = 80;
        uint16 s2 = 90;
        uint16 s3 = 80;
        studentGrades.addScore(12345, 1, s1);
        studentGrades.addScore(12345, 2, s2);
        studentGrades.addScore(12345, 3, s3);
        assertEq(
            studentGrades.getStudentAverageScore(12345),
            (s1 + s2 + s3) / 3
        );
    }

    function test_getCourseAverageScore() public {
        studentGrades.addStudent("John Doe", 12345);
        uint16 s1 = 80;
        uint16 s2 = 90;
        uint16 s3 = 80;
        studentGrades.addScore(12345, 1, s1);
        studentGrades.addScore(12345, 2, s2);
        studentGrades.addScore(12345, 3, s3);
        studentGrades.addStudent("Jim Green", 12346);
        uint16 s4 = 70;
        uint16 s5 = 60;
        uint16 s6 = 50;
        studentGrades.addScore(12346, 1, s4);
        studentGrades.addScore(12346, 2, s5);
        studentGrades.addScore(12346, 3, s6);
        assertEq(studentGrades.getCourseAverageScore(1), (s1 + s4) / 2);
        assertEq(studentGrades.getCourseAverageScore(2), (s2 + s5) / 2);
        assertEq(studentGrades.getCourseAverageScore(3), (s3 + s6) / 2);
    }

    function test_getStudentCount() public {
        studentGrades.addStudent("John Doe", 12345);
        assertEq(studentGrades.getStudentCount(), 1);
        studentGrades.addStudent("Jim Green", 12346);
        assertEq(studentGrades.getStudentCount(), 2);
    }

    function test_deleteStudent() public {
        studentGrades.addStudent("John Doe", 12345);
        studentGrades.addStudent("Jim Green", 12346);
        assertEq(studentGrades.getStudentCount(), 2);
        studentGrades.deleteStudent(12345);
        assertEq(studentGrades.getStudentCount(), 1);
        studentGrades.deleteStudent(12346);
        assertEq(studentGrades.getStudentCount(), 0);
    }

    function test_getStudent() public {
        studentGrades.addStudent("John Doe", 12345);
        (bytes32 name, uint no) = studentGrades.getStudent(12345);
        assertEq(name, "John Doe");
        assertEq(no, 12345);
    }

    function _prepareData() public {
        studentGrades.addStudent("John Doe", 12345);
        // 总分: 255
        studentGrades.addScore(12345, 1, 85);
        studentGrades.addScore(12345, 2, 90);
        studentGrades.addScore(12345, 3, 80);
        // 总分: 185
        studentGrades.addStudent("Jim Green", 12346);
        studentGrades.addScore(12346, 1, 75);
        studentGrades.addScore(12346, 2, 60);
        studentGrades.addScore(12346, 3, 50);
        // 总分: 190
        studentGrades.addStudent("Tom Brown", 12347);
        studentGrades.addScore(12347, 1, 70);
        studentGrades.addScore(12347, 2, 65);
        studentGrades.addScore(12347, 3, 55);
        console2.log("John Doe total score: %s", studentGrades.getStudentTotalScore(12345));
        console2.log("Jim Green total score: %s", studentGrades.getStudentTotalScore(12346));
        console2.log("Tom Brown total score: %s", studentGrades.getStudentTotalScore(12347));
    }

    function test_getStudentRankByCourseScore() public {
        _prepareData();
        assertEq(studentGrades.getStudentRankByCourseScore(12345, 1), 1);
        assertEq(studentGrades.getStudentRankByCourseScore(12345, 2), 1);
        assertEq(studentGrades.getStudentRankByCourseScore(12345, 3), 1);
        assertEq(studentGrades.getStudentRankByCourseScore(12346, 1), 2);
        assertEq(studentGrades.getStudentRankByCourseScore(12346, 2), 3);
        assertEq(studentGrades.getStudentRankByCourseScore(12346, 3), 3);
        assertEq(studentGrades.getStudentRankByCourseScore(12347, 1), 3);
        assertEq(studentGrades.getStudentRankByCourseScore(12347, 2), 2);
        assertEq(studentGrades.getStudentRankByCourseScore(12347, 3), 2);
    }
    
    function test_getStudentRankByTotalScore() public {
        _prepareData();
        assertEq(studentGrades.getStudentRankByTotalScore(12345), 1);
        assertEq(studentGrades.getStudentRankByTotalScore(12346), 3);
        assertEq(studentGrades.getStudentRankByTotalScore(12347), 2);
    }
}
