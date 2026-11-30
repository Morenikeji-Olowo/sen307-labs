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