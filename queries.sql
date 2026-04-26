SELECT student_id, first_name, last_name, email
FROM students
ORDER BY last_name, first_name;

SELECT DISTINCT
    s.student_id,
    s.first_name,
    s.last_name
FROM students s
JOIN attendance a ON a.student_id = s.student_id
WHERE a.status = 'absent'
ORDER BY s.last_name;

SELECT
    g.grade_id,
    s.first_name,
    s.last_name,
    sub.name   AS subject,
    g.grade_value,
    g.grade_date
FROM grades g
JOIN students s   ON s.student_id = g.student_id
JOIN subjects sub ON sub.subject_id = g.subject_id
WHERE g.exam_type = 'final'
  AND g.grade_value > 85
ORDER BY g.grade_value DESC;

SELECT
    a.attendance_id,
    s.first_name,
    s.last_name,
    a.lesson_date,
    a.status
FROM attendance a
JOIN students s   ON s.student_id = a.student_id
JOIN subjects sub ON sub.subject_id = a.subject_id
WHERE sub.name = 'Базы данных'
  AND a.lesson_date BETWEEN '2024-03-01' AND '2024-03-31'
ORDER BY a.lesson_date;

SELECT
    s.student_id,
    s.first_name,
    s.last_name,
    s.birth_date
FROM students s
JOIN groups g ON g.group_id = s.group_id
WHERE g.name = 'РПО6-24Р'
ORDER BY s.last_name;

SELECT
    s.student_id,
    s.first_name,
    s.last_name,
    COUNT(*) AS absences_count
FROM attendance a
JOIN students s ON s.student_id = a.student_id
WHERE a.status = 'absent'
GROUP BY s.student_id, s.first_name, s.last_name
ORDER BY absences_count DESC;

SELECT
    sub.name          AS subject,
    ROUND(AVG(g.grade_value), 2) AS avg_grade,
    COUNT(g.grade_id) AS grades_count
FROM grades g
JOIN subjects sub ON sub.subject_id = g.subject_id
GROUP BY sub.subject_id, sub.name
ORDER BY avg_grade DESC;

SELECT
    s.first_name,
    s.last_name,
    ROUND(AVG(g.grade_value), 2) AS avg_grade
FROM grades g
JOIN students s ON s.student_id = g.student_id
GROUP BY s.student_id, s.first_name, s.last_name
HAVING AVG(g.grade_value) < 60
ORDER BY avg_grade;

SELECT
    gr.name         AS group_name,
    COUNT(a.attendance_id) AS total_absences
FROM attendance a
JOIN students s ON s.student_id = a.student_id
JOIN groups gr  ON gr.group_id  = s.group_id
WHERE a.status = 'absent'
GROUP BY gr.group_id, gr.name
HAVING COUNT(a.attendance_id) > 20
ORDER BY total_absences DESC;

SELECT
    gr.name          AS group_name,
    sp.name          AS specialty,
    COUNT(s.student_id) AS students_count
FROM groups gr
JOIN specialties sp ON sp.specialty_id = gr.specialty_id
LEFT JOIN students s ON s.group_id = gr.group_id
GROUP BY gr.group_id, gr.name, sp.name
ORDER BY students_count DESC;

SELECT
    s.first_name,
    s.last_name,
    gr.name    AS group_name,
    sub.name   AS subject,
    a.lesson_date,
    a.status
FROM attendance a
JOIN students s   ON s.student_id = a.student_id
JOIN groups gr    ON gr.group_id  = s.group_id
JOIN subjects sub ON sub.subject_id = a.subject_id
ORDER BY a.lesson_date DESC;

SELECT
    s.first_name,
    s.last_name
FROM students s
LEFT JOIN attendance a
    ON a.student_id = s.student_id AND a.status = 'late'
WHERE a.attendance_id IS NULL
ORDER BY s.last_name;

SELECT
    s.first_name,
    s.last_name,
    sub.name AS subject,
    COUNT(*)                                                   AS total_lessons,
    SUM(CASE WHEN a.status = 'present' THEN 1 ELSE 0 END)     AS present_count,
    ROUND(
        SUM(CASE WHEN a.status = 'present' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        1
    )                                                          AS attendance_pct
FROM attendance a
JOIN students s   ON s.student_id  = a.student_id
JOIN subjects sub ON sub.subject_id = a.subject_id
GROUP BY s.student_id, s.first_name, s.last_name, sub.subject_id, sub.name
ORDER BY attendance_pct;

SELECT
    s.first_name,
    s.last_name,
    gr.name              AS group_name,
    sp.name              AS specialty,
    ROUND(AVG(g.grade_value), 2) AS avg_grade
FROM grades g
JOIN students s    ON s.student_id  = g.student_id
JOIN groups gr     ON gr.group_id   = s.group_id
JOIN specialties sp ON sp.specialty_id = gr.specialty_id
GROUP BY s.student_id, s.first_name, s.last_name, gr.name, sp.name
ORDER BY avg_grade DESC
LIMIT 5;

SELECT
    sub.name            AS subject,
    COUNT(a.attendance_id) AS absences
FROM attendance a
JOIN subjects sub ON sub.subject_id = a.subject_id
WHERE a.status = 'absent'
GROUP BY sub.subject_id, sub.name
ORDER BY absences DESC;

SELECT
    gr.name              AS group_name,
    gr.shift,
    COUNT(*)             AS total_records,
    SUM(CASE WHEN a.status = 'present' THEN 1 ELSE 0 END) AS present,
    SUM(CASE WHEN a.status = 'absent'  THEN 1 ELSE 0 END) AS absent,
    SUM(CASE WHEN a.status = 'late'    THEN 1 ELSE 0 END) AS late
FROM attendance a
JOIN students s ON s.student_id = a.student_id
JOIN groups gr  ON gr.group_id  = s.group_id
GROUP BY gr.group_id, gr.name, gr.shift
ORDER BY gr.shift, gr.name;

SELECT
    s.first_name,
    s.last_name,
    ROUND(AVG(CASE WHEN g.exam_type = 'midterm' THEN g.grade_value END), 2) AS avg_midterm,
    ROUND(AVG(CASE WHEN g.exam_type = 'final'   THEN g.grade_value END), 2) AS avg_final
FROM grades g
JOIN students s ON s.student_id = g.student_id
GROUP BY s.student_id, s.first_name, s.last_name
HAVING AVG(CASE WHEN g.exam_type = 'final'   THEN g.grade_value END) >
       AVG(CASE WHEN g.exam_type = 'midterm' THEN g.grade_value END)
ORDER BY s.last_name;

SELECT
    sp.name              AS specialty,
    g.exam_type,
    ROUND(AVG(g.grade_value), 2) AS avg_grade,
    MIN(g.grade_value)   AS min_grade,
    MAX(g.grade_value)   AS max_grade
FROM grades g
JOIN students s     ON s.student_id    = g.student_id
JOIN groups gr      ON gr.group_id     = s.group_id
JOIN specialties sp ON sp.specialty_id = gr.specialty_id
GROUP BY sp.specialty_id, sp.name, g.exam_type
ORDER BY sp.name, g.exam_type;

SELECT
    s.first_name,
    s.last_name
FROM students s
JOIN grades g ON g.student_id = s.student_id
WHERE NOT EXISTS (
    SELECT 1 FROM attendance a WHERE a.student_id = s.student_id
)
GROUP BY s.student_id, s.first_name, s.last_name;

SELECT
    s.student_id,
    s.first_name,
    s.last_name,
    gr.name                              AS group_name,
    ROUND(AVG(g.grade_value), 2)         AS avg_grade,
    COUNT(DISTINCT a.attendance_id)      AS total_lessons_attended,
    ROUND(
        SUM(CASE WHEN a.status = 'present' THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(a.attendance_id), 0),
        1
    )                                    AS attendance_pct
FROM students s
LEFT JOIN grades g     ON g.student_id  = s.student_id
LEFT JOIN attendance a ON a.student_id  = s.student_id
JOIN groups gr         ON gr.group_id   = s.group_id
GROUP BY s.student_id, s.first_name, s.last_name, gr.name
ORDER BY avg_grade DESC NULLS LAST;

SELECT
    s.first_name,
    s.last_name,
    gr.name                            AS group_name,
    ROUND(AVG(g.grade_value), 2)       AS avg_grade,
    RANK() OVER (
        PARTITION BY gr.group_id
        ORDER BY AVG(g.grade_value) DESC
    )                                  AS rank_in_group
FROM grades g
JOIN students s ON s.student_id = g.student_id
JOIN groups gr  ON gr.group_id  = s.group_id
GROUP BY s.student_id, s.first_name, s.last_name, gr.group_id, gr.name
ORDER BY gr.name, rank_in_group;

SELECT
    a.lesson_date,
    COUNT(*)       AS daily_absences,
    SUM(COUNT(*)) OVER (ORDER BY a.lesson_date) AS cumulative_absences
FROM attendance a
WHERE a.status = 'absent'
GROUP BY a.lesson_date
ORDER BY a.lesson_date;

SELECT
    g.grade_date,
    ROUND(AVG(g.grade_value), 2)         AS daily_avg_grade,
    ROUND(
        AVG(AVG(g.grade_value)) OVER (
            ORDER BY g.grade_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    )                                    AS moving_avg_7
FROM grades g
GROUP BY g.grade_date
ORDER BY g.grade_date;

SELECT
    TO_CHAR(g.grade_date, 'YYYY-MM')                AS month,
    ROUND(AVG(g.grade_value), 2)                     AS avg_grade,
    ROUND(
        AVG(g.grade_value) - LAG(AVG(g.grade_value)) OVER (ORDER BY TO_CHAR(g.grade_date, 'YYYY-MM')),
        2
    )                                                AS delta_from_prev_month
FROM grades g
GROUP BY TO_CHAR(g.grade_date, 'YYYY-MM')
ORDER BY month;

WITH ranked AS (
    SELECT
        s.first_name,
        s.last_name,
        sp.name                       AS specialty,
        ROUND(AVG(g.grade_value), 2)  AS avg_grade,
        DENSE_RANK() OVER (
            PARTITION BY sp.specialty_id
            ORDER BY AVG(g.grade_value) DESC
        )                             AS dr
    FROM grades g
    JOIN students s     ON s.student_id    = g.student_id
    JOIN groups gr      ON gr.group_id     = s.group_id
    JOIN specialties sp ON sp.specialty_id = gr.specialty_id
    GROUP BY s.student_id, s.first_name, s.last_name, sp.specialty_id, sp.name
)
SELECT first_name, last_name, specialty, avg_grade
FROM ranked
WHERE dr = 1;

WITH student_attendance AS (
    SELECT
        s.student_id,
        s.first_name,
        s.last_name,
        ROUND(
            SUM(CASE WHEN a.status = 'present' THEN 1 ELSE 0 END) * 100.0
            / NULLIF(COUNT(*), 0),
            1
        ) AS att_pct
    FROM attendance a
    JOIN students s ON s.student_id = a.student_id
    GROUP BY s.student_id, s.first_name, s.last_name
),
overall_avg AS (
    SELECT AVG(att_pct) AS avg_att FROM student_attendance
)
SELECT
    sa.first_name,
    sa.last_name,
    sa.att_pct,
    ROUND(oa.avg_att, 1) AS overall_avg_pct
FROM student_attendance sa, overall_avg oa
WHERE sa.att_pct < oa.avg_att
ORDER BY sa.att_pct;

WITH att_stats AS (
    SELECT
        student_id,
        ROUND(
            SUM(CASE WHEN status = 'present' THEN 1 ELSE 0 END) * 100.0
            / NULLIF(COUNT(*), 0),
            1
        ) AS att_pct
    FROM attendance
    GROUP BY student_id
),
grade_stats AS (
    SELECT
        student_id,
        ROUND(AVG(grade_value), 2) AS avg_grade
    FROM grades
    WHERE exam_type = 'final'
    GROUP BY student_id
)
SELECT
    s.first_name,
    s.last_name,
    a.att_pct,
    g.avg_grade
FROM students s
JOIN att_stats   a ON a.student_id = s.student_id
JOIN grade_stats g ON g.student_id = s.student_id
WHERE a.att_pct > 80 AND g.avg_grade < 60
ORDER BY g.avg_grade;

WITH risky AS (
    SELECT
        subject_id,
        COUNT(DISTINCT student_id) AS risky_students
    FROM grades
    WHERE grade_value < 60
    GROUP BY subject_id
)
SELECT
    sub.name         AS subject,
    r.risky_students
FROM risky r
JOIN subjects sub ON sub.subject_id = r.subject_id
ORDER BY r.risky_students DESC
LIMIT 3;

WITH monthly AS (
    SELECT
        TO_CHAR(lesson_date, 'YYYY-MM') AS month,
        ROUND(
            SUM(CASE WHEN status = 'present' THEN 1 ELSE 0 END) * 100.0
            / NULLIF(COUNT(*), 0),
            1
        ) AS monthly_att_pct
    FROM attendance
    GROUP BY TO_CHAR(lesson_date, 'YYYY-MM')
)
SELECT
    month,
    monthly_att_pct,
    ROUND(
        AVG(monthly_att_pct) OVER (ORDER BY month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
        1
    ) AS cumulative_avg_pct
FROM monthly
ORDER BY month;

WITH att AS (
    SELECT
        student_id,
        ROUND(
            SUM(CASE WHEN status = 'present' THEN 1 ELSE 0 END) * 100.0
            / NULLIF(COUNT(*), 0), 1
        ) AS att_pct
    FROM attendance
    GROUP BY student_id
),
gr AS (
    SELECT student_id, ROUND(AVG(grade_value), 2) AS avg_grade
    FROM grades
    GROUP BY student_id
)
SELECT
    ROW_NUMBER() OVER (ORDER BY (0.6 * g.avg_grade + 0.4 * a.att_pct) DESC) AS rank,
    s.first_name,
    s.last_name,
    grp.name                                      AS group_name,
    g.avg_grade,
    a.att_pct,
    ROUND(0.6 * g.avg_grade + 0.4 * a.att_pct, 2) AS composite_score
FROM students s
JOIN gr   g   ON g.student_id = s.student_id
JOIN att  a   ON a.student_id = s.student_id
JOIN groups grp ON grp.group_id = s.group_id
ORDER BY composite_score DESC;
