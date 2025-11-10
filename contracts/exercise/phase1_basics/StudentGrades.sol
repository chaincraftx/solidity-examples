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
    error StudentAlreadyExists(uint no);
    error InvalidInput(string message);

    struct Student {
        bytes32 name;
        uint no;
        uint totalScore; // 总成绩
        uint courseCount; // 课程数量（用于计算平均成绩）
        uint[] courseIds; // 学生选课的课程ID列表（用于遍历和删除）
        mapping(uint => uint16) scores; // 课程ID: 成绩
        mapping(uint => bool) hasCourse; // 标记学生是否选了某门课程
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
    uint[] private studentIds;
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
        if (no == 0) {
            revert InvalidInput(unicode"学号不能为空");
        }
        // 检查姓名是否为空（bytes32 全为 0）
        if (name == bytes32(0)) {
            revert InvalidInput(unicode"姓名不能为空");
        }
        Student storage student = students[no];
        if (student.no > 0) {
            revert StudentAlreadyExists(no);
        }
        student.name = name;
        student.no = no;
        student.totalScore = 0;
        student.courseCount = 0;

        studentCount++;
        studentIds.push(no);

        emit StudentAdded(name, no, 0, 0);
    }
    
    /**
     * 为学生添加成绩
     * @notice 可以为已存在学生添加新课程成绩，或更新已有课程成绩
     */
    function addScore(uint no, uint courseId, uint16 score) public onlyTeacher {
        if (no == 0) {
            revert InvalidInput(unicode"学号不能为空");
        }
        if (score > 100) {
            revert InvalidInput(unicode"成绩必须在0-100之间");
        }
        if (courseId == 0) {
            revert InvalidInput(unicode"课程ID不能为0");
        }
        
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        
        // 检查是否是新课程
        bool isNewCourse = !student.hasCourse[courseId];
        uint16 oldScore = student.scores[courseId];
        
        // 更新学生成绩
        student.scores[courseId] = score;
        student.hasCourse[courseId] = true;
        
        // 如果是新课程，增加课程计数并添加到列表
        if (isNewCourse) {
            student.courseCount++;
            student.courseIds.push(courseId);
        }
        
        // 更新学生总成绩（防止下溢）
        if (score >= oldScore) {
            student.totalScore += (score - oldScore);
        } else {
            // 确保不会下溢
            require(student.totalScore >= (oldScore - score), "Total score underflow");
            student.totalScore -= (oldScore - score);
        }
        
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
            if (isNewCourse) {
                course.studentCount++;
            }
            // 防止下溢
            if (score >= oldScore) {
                course.totalScore += (score - oldScore);
            } else {
                require(course.totalScore >= (oldScore - score), "Course total score underflow");
                course.totalScore -= (oldScore - score);
            }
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
        // 使用学生的课程列表，而不是所有课程，提高 Gas 效率
        for (uint i = 0; i < student.courseIds.length; i++) {
            uint courseId = student.courseIds[i];
            uint16 score = student.scores[courseId];
            
            Course storage course = courses[courseId];
            // 防止下溢
            require(course.totalScore >= score, "Course total score underflow");
            course.totalScore -= score;
            
            require(course.studentCount > 0, "Course student count underflow");
            course.studentCount--;
            
            // 如果课程没有学生了，可以考虑清理（可选）
            // 这里保留课程信息，因为可能还有其他用途
        }
        
        // 然后删除学生
        for (uint i = 0; i < studentIds.length; i++) {
            if (studentIds[i] == no) {
                studentIds[i] = studentIds[studentIds.length - 1];
                studentIds.pop();
                break;
            }
        }
        delete students[no];
        require(studentCount > 0, "Student count underflow");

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
    
    /**
     * 按照总成绩查询排名
     */
    function getStudentRankByTotalScore(uint no) public view returns (uint rank) {
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        uint totalScore = student.totalScore;
        uint _rank = 1;
        for (uint i = 0; i < studentIds.length; i++) {
            if (students[studentIds[i]].totalScore > totalScore && studentIds[i] != no) {
                _rank++;
            }
        }
        return _rank;
    }
    
    /**
     * 按照课程查询学生排名
     */
    function getStudentRankByCourseScore(uint no, uint courseId) public view returns (uint rank) {
        Student storage student = students[no];
        if (student.no == 0) {
            revert StudentNotFound(no);
        }
        uint score = student.scores[courseId];
        uint _rank = 1;
        for (uint i = 0; i < studentIds.length; i++) {
            if (students[studentIds[i]].scores[courseId] > score && studentIds[i] != no) {
                _rank++;    
            }
        }
        return _rank;
    }
}
