-- =====================================================
-- VUA-SEN307 Week 8 Practical
-- Lab 6: Aggregate Functions, Grouping and Subqueries
-- Morenikeji David Olowo - VUG/SEN/24/11362
-- =====================================================

USE sen_307_11362;

-- =====================================================
-- Recap: Which students have no enrolments? (Week 7 skill)
-- LEFT JOIN keeps every student; students with no match
-- in Enrolment get NULL, so we keep only those rows.
-- =====================================================

SELECT s.student_id, s.full_name
FROM Student s
LEFT JOIN Enrolment e ON s.student_id = e.student_id
WHERE e.student_id IS NULL;

-- =====================================================
-- Part 1: Worked example
-- Students per course, keeping only courses with more
-- than 5 students.
-- COUNT(e.student_id) counts enrolments per course;
-- GROUP BY makes one row per course;
-- HAVING filters those course groups after counting.
-- =====================================================

SELECT c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_title
HAVING COUNT(e.student_id) > 5;

-- =====================================================
-- Task 1: Students enrolled in each course, including
-- courses with zero students, highest first.
--
-- Why does an empty course show 0 and not 1?
-- LEFT JOIN gives an empty course one row with NULL in
-- e.student_id. COUNT(column) ignores NULLs, so it counts 0.
-- COUNT(*) would count that row and wrongly give 1.
-- =====================================================

SELECT c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_title
ORDER BY total_students DESC;

-- =====================================================
-- Task 2: Courses with more than a given number of
-- students, using HAVING (thresholds 3, 5 and 7).
-- HAVING filters groups after COUNT has been calculated;
-- WHERE cannot do this because it runs before grouping.
-- =====================================================

-- Threshold 3
SELECT c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_title
HAVING COUNT(e.student_id) > 3
ORDER BY total_students DESC;

-- Threshold 5
SELECT c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_title
HAVING COUNT(e.student_id) > 5
ORDER BY total_students DESC;

-- Threshold 7
SELECT c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_title
HAVING COUNT(e.student_id) > 7
ORDER BY total_students DESC;

-- =====================================================
-- Task 3: Average number of courses per student,
-- including students with zero courses.
-- Step 1 (inner query): count courses per student.
--   LEFT JOIN keeps students with no enrolments (count 0).
-- Step 2 (outer query): average those counts.
-- The inner query is a derived table, so it needs an alias.
-- =====================================================

-- Step 1: courses per student
SELECT s.student_id, s.full_name, COUNT(e.course_id) AS course_count
FROM Student s
LEFT JOIN Enrolment e ON s.student_id = e.student_id
GROUP BY s.student_id, s.full_name;

-- Step 2: average of those counts
SELECT ROUND(AVG(course_count), 2) AS avg_courses_per_student
FROM (
    SELECT s.student_id, COUNT(e.course_id) AS course_count
    FROM Student s
    LEFT JOIN Enrolment e ON s.student_id = e.student_id
    GROUP BY s.student_id
) AS per_student;

-- =====================================================
-- Task 4 (non-correlated subquery): Students not enrolled
-- in any course.
-- The inner query runs ONCE, producing the list of
-- student_ids that appear in Enrolment; the outer query
-- keeps students NOT IN that list.
-- Same result as Week 7, Task 3 (LEFT JOIN ... IS NULL).
-- =====================================================

SELECT student_id, full_name
FROM Student
WHERE student_id NOT IN (SELECT student_id FROM Enrolment);



SELECT d.dept_name, s.full_name,
       (SELECT COUNT(*) FROM Enrolment e WHERE e.student_id = s.student_id) AS courses
FROM Student s
JOIN Department d ON s.dept_id = d.dept_id
WHERE (SELECT COUNT(*) FROM Enrolment e WHERE e.student_id = s.student_id)
    = (SELECT MAX(sub.cnt)
       FROM (SELECT s2.student_id, s2.dept_id, COUNT(e2.course_id) AS cnt
             FROM Student s2
             LEFT JOIN Enrolment e2 ON s2.student_id = e2.student_id
             GROUP BY s2.student_id, s2.dept_id) AS sub
       WHERE sub.dept_id = s.dept_id)
ORDER BY d.dept_name;
