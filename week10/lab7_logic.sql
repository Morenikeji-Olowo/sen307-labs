/*


    NAME: Morenikeji David Olowo
    Matric Number: VUG/SEN/24/11362

    Database: sen_307_11362

*/

USE sen_307_11362;


/* =========================================================
   PART 1: VIEW — student_course_summary
   ========================================================= */

CREATE OR REPLACE VIEW student_course_summary AS
SELECT
    s.student_id,
    s.matric_no,
    s.full_name,
    COUNT(e.course_id) AS total_courses
FROM Student s
LEFT JOIN Enrolment e
    ON s.student_id = e.student_id
GROUP BY
    s.student_id,
    s.matric_no,
    s.full_name;

-- Display the view, with students having the most courses first.
SELECT *
FROM student_course_summary
ORDER BY total_courses DESC;

-- List only students registered for 3 or more courses.
SELECT *
FROM student_course_summary
WHERE total_courses >= 3
ORDER BY total_courses DESC;




/* =========================================================
   PART 2: STORED PROCEDURE — enroll_student
   ========================================================= */

DROP PROCEDURE IF EXISTS enroll_student;

DELIMITER //

CREATE PROCEDURE enroll_student(
    IN p_student_id INT,
    IN p_course_id INT
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Enrolment
        WHERE student_id = p_student_id
          AND course_id = p_course_id
    ) THEN

        INSERT INTO Enrolment (student_id, course_id)
        VALUES (p_student_id, p_course_id);

        SELECT 'Enrolment successful' AS message;

    ELSE

        SELECT 'Student is already registered for this course' AS message;

    END IF;
END //

DELIMITER ;

-- Find a student/course pair that is not already enrolled.
-- Use one of the returned pairs for the two CALL tests below.
SELECT
    s.student_id,
    s.full_name,
    c.course_id,
    c.course_title
FROM Student s
CROSS JOIN Course c
WHERE NOT EXISTS (
    SELECT 1
    FROM Enrolment e
    WHERE e.student_id = s.student_id
      AND e.course_id = c.course_id
)
LIMIT 10;

-- First call: expected "Enrolment successful".
-- CALL enroll_student(19, 2);

-- Second call with the same IDs: expected duplicate message.
-- CALL enroll_student(19, 2);


/* =========================================================
   PART 3: TRIGGER — maximum capacity of 40 students
   ========================================================= */

DROP TRIGGER IF EXISTS trg_enrolment_capacity;

DELIMITER //

CREATE TRIGGER trg_enrolment_capacity
BEFORE INSERT ON Enrolment
FOR EACH ROW
BEGIN
    DECLARE current_count INT;

    SELECT COUNT(*) INTO current_count
    FROM Enrolment
    WHERE course_id = NEW.course_id
      AND academic_session = NEW.academic_session;

    IF current_count >= 40 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Enrolment rejected: course has reached its maximum capacity of 40 students';
    END IF;
END //

DELIMITER ;

-- Verify that the trigger exists.
SHOW TRIGGERS LIKE 'Enrolment';


/* =========================================================
   PART 4: TRIGGER TEST
   ========================================================= */

-- Create 40 temporary test students.
-- Run this section only once per test cycle.
-- If CAP students already exist, clean them up before rerunning.

-- SET SESSION cte_max_recursion_depth = 1000;
--
-- INSERT INTO Student (matric_no, full_name)
-- WITH RECURSIVE seq(n) AS (
--     SELECT 1
--     UNION ALL
--     SELECT n + 1 FROM seq WHERE n < 40
-- )
-- SELECT
--     CONCAT('CAP', LPAD(n, 4, '0')),
--     CONCAT('Capacity Test ', n)
-- FROM seq;

-- Calculate how many temporary students are needed to bring
-- Course 3 to exactly 40 enrolments for 2026/2027.
-- SET @needed = 40 - (
--     SELECT COUNT(*)
--     FROM Enrolment
--     WHERE course_id = 3
--       AND academic_session = '2026/2027'
-- );
--
-- PREPARE fill FROM
-- 'INSERT INTO Enrolment (student_id, course_id, academic_session)
--  SELECT student_id, 3, ''2026/2027''
--  FROM Student
--  WHERE matric_no LIKE ''CAP%''
--  ORDER BY student_id
--  LIMIT ?';
--
-- EXECUTE fill USING @needed;
-- DEALLOCATE PREPARE fill;
--
-- Verify that the course has exactly 40 enrolments.
-- SELECT COUNT(*) AS students_in_course_3
-- FROM Enrolment
-- WHERE course_id = 3
--   AND academic_session = '2026/2027';

-- Attempt the 41st enrolment. Expected: Error 1644 from the trigger.
-- CALL enroll_student(
--     (SELECT student_id FROM Student WHERE matric_no = 'CAP0040'),
--     3
-- );


/* =========================================================
   PART 4 CLEANUP: remove temporary test data
   ========================================================= */

-- SET SQL_SAFE_UPDATES = 0;
--
-- DELETE FROM Enrolment
-- WHERE student_id IN (
--     SELECT student_id
--     FROM Student
--     WHERE matric_no LIKE 'CAP%'
-- );
--
-- DELETE FROM Student
-- WHERE matric_no LIKE 'CAP%';
--
-- SET SQL_SAFE_UPDATES = 1;

-- Verify that temporary test students have been removed.
SELECT COUNT(*) AS remaining_test_students
FROM Student
WHERE matric_no LIKE 'CAP%';

-- Expected result after cleanup: 0.

