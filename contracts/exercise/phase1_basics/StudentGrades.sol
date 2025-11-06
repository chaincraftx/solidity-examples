// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

/**
 * @title 合约名称
 * @author 你的名字
 * @notice 这个合约用于 [简短描述]
 * @dev 更详细的技术说明
 *
 * 练习编号：X.X
 * 练习名称：XXX
 * 难度：⭐⭐⭐
 *
 * 练习要求：
 * ✅ 要求1
 * ✅ 要求2
 * ✅ 要求3
 *
 * 学习重点：
 * - 知识点1
 * - 知识点2
 */
contract StudentGrades {
    event StudentAdded(bytes32 name, uint no, uint courseId, uint16 score);
    
    event StudentDeleted(uint no);
    
    error StudentNotFound(uint no);

    struct Student {
        bytes32 name;
        uint no;
        uint totalScore; // 总成绩
        uint courseCount; // 课程数量（用于计算平均成绩）
        mapping(uint => uint16) scores; // 课程ID: 成绩
    }
    
    struct Course {
        uint id;
        bytes32 name;
        uint totalScore; // 该课程所有学生的总成绩
        uint studentCount; // 该课程的学生数量（用于计算平均成绩）
    }
    
    modifier onlyTeacher() {
        require(msg.sender == owner, "Only teacher can call this function");
        _;
    }
    
    address public owner;

    uint[] private courseIds;
    uint public studentCount;

    constructor() {
        owner = msg.sender;
    }

    mapping(uint => Student) private students;
    mapping(uint => Course) private courses;

    /**
     * 添加学生（首次添加）
     * @notice 如果学生已存在，请使用 addScore 添加成绩
     */
    function addStudent(bytes32 name, uint no) public onlyTeacher {
        require(no > 0, unicode"学号不能为空");
        Student storage student = students[no];
        if (student.no > 0) {
            revert StudentNotFound(no); // 学生已存在，使用 addScore 添加成绩
        }
        student.name = name;
        student.no = no;
        student.totalScore = 0;
        student.courseCount = 0;
        studentCount++;
        emit StudentAdded(name, no, 0, 0);
    }
    
    /**
     * 为学生添加成绩
     * @notice 可以为已存在学生添加新课程成绩，或更新已有课程成绩
     */
    function addScore(uint no, uint courseId, uint16 score) public onlyTeacher {
        require(no > 0, unicode"学号不能为空");
        require(score >= 0 && score <= 100, unicode"成绩必须在0-100之间");
        require(courseId > 0, unicode"课程ID不能为0");
        
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no); // 学生不存在，请先使用 addStudent 添加学生
        }
        
        // 更新学生成绩
        uint16 oldScore = student.scores[courseId];
        student.scores[courseId] = score;
        
        // 如果是新课程，增加课程计数
        if (oldScore == 0) {
            student.courseCount++;
        }
        
        // 更新学生总成绩
        student.totalScore = student.totalScore + score - oldScore;
        
        // 更新课程信息
        Course storage course = courses[courseId];
        if (course.id == 0) {
            // 新课程，添加到课程列表
            course.id = courseId;
            course.totalScore = score;
            course.studentCount = 1;
            courseIds.push(courseId);
        } else {
            // 更新课程总成绩
            if (oldScore == 0) {
                course.studentCount++;
            }
            course.totalScore = course.totalScore + score - oldScore;
        }
        
        emit StudentAdded(student.name, no, courseId, score);
    }
    
    /**
     * 删除学生
     * @notice
     */
    function deleteStudent(uint no) public onlyTeacher {
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        
        // 先更新课程信息（在删除学生之前）
        for (uint i = 0; i < courseIds.length; i++) {
            uint courseId = courseIds[i];
            uint16 score = student.scores[courseId];
            if (score > 0) {
                Course storage course = courses[courseId];
                course.totalScore -= score;
                course.studentCount--;
            }
        }
        
        // 然后删除学生
        delete students[no];
        studentCount--;

        emit StudentDeleted(no);
    }
    
    /**
     * 查询学生信息
     * @notice
     */
    function getStudent(uint no) public view returns (bytes32 name, uint studentNo) {
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        return (student.name, student.no);
    }
    
    /**
     * 查询学生成绩
     * @param no 学号
     * @param courseId 课程ID
     * @return score 成绩
     */
    function getStudentScore(uint no, uint courseId) public view returns (uint16 score) {
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        return student.scores[courseId];
    }
    
    /**
     * 查询学生总成绩
     * @param no 学号
     * @return totalScore 总成绩
     */
    function getStudentTotalScore(uint no) public view returns (uint totalScore) {
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        return student.totalScore;
    }
    
    /**
     * 查询学生平均成绩
     * @param no 学号
     * @return averageScore 平均成绩
     */
    function getStudentAverageScore(uint no) public view returns (uint16 averageScore) {
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        if (student.courseCount == 0) {
            return 0;
        }
        return uint16(student.totalScore / student.courseCount);
    }
    
    /**
     * 查询课程平均成绩
     * @param courseId 课程ID
     * @return averageScore 平均成绩
     */
    function getCourseAverageScore(uint courseId) public view returns (uint16 averageScore) {
        Course storage course = courses[courseId];
        if (course.id == 0) {
            return 0; // 课程不存在
        }
        if (course.studentCount == 0) {
            return 0; // 防止除零
        }
        return uint16(course.totalScore / course.studentCount);
    }
    
    /**
     * 查询学生总人数
     */
    function getStudentCount() public view returns (uint count) {
        return studentCount;
    }
}
