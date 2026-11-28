/* ============================================================
   Project : Student Dropout Analysis
   Author  : Yohana Hiruy
   Database: students_home
   Table   : student_raw  (12,000 students, 23 columns)
   Tool    : MySQL 8.0 / MySQL Workbench
   Purpose : Validate the data, build a clean analysis view,
             and answer 6 business questions about dropout.
   ============================================================ */

USE students_home;

/* ------------------------------------------------------------
   SECTION 1: DATA VALIDATION
   ------------------------------------------------------------ */

-- 1.1 Row count
SELECT COUNT(*) AS total_rows FROM student_raw;

-- 1.2 Column types
DESCRIBE student_raw;

-- 1.3 Duplicate student IDs 
SELECT student_id, COUNT(*) AS n
FROM student_raw
GROUP BY student_id
HAVING COUNT(*) > 1;

-- 1.4 Null check on key columns
SELECT
    SUM(dropout IS NULL)         AS null_dropout,
    SUM(attendance_pct IS NULL)  AS null_attendance,
    SUM(sem1_gpa IS NULL)        AS null_sem1_gpa,
    SUM(program IS NULL)         AS null_program
FROM student_raw;

-- 1.5 Overall dropout rate
SELECT dropout,
       COUNT(*) AS students,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM student_raw
GROUP BY dropout;

/* ------------------------------------------------------------
   SECTION 2: CLEAN ANALYSIS VIEW (used later by Power BI)
   ------------------------------------------------------------ */

CREATE OR REPLACE VIEW students_clean AS
SELECT
    s.*,
    CASE WHEN dropout = 1 THEN 'Dropped out' ELSE 'Stayed' END AS status,
    CASE
        WHEN attendance_pct <= 60 THEN '1. <=60'
        WHEN attendance_pct <= 70 THEN '2. 60-70'
        WHEN attendance_pct <= 80 THEN '3. 70-80'
        WHEN attendance_pct <= 90 THEN '4. 80-90'
        ELSE '5. 90-100'
    END AS attendance_band,
    CASE
        WHEN part_time_job_hours = 0   THEN '1. none'
        WHEN part_time_job_hours <= 10 THEN '2. 1-10 hrs'
        WHEN part_time_job_hours <= 20 THEN '3. 11-20 hrs'
        ELSE '4. 21+ hrs'
    END AS work_load,
    CASE
        WHEN sem1_gpa <= 1.5 THEN '1. <=1.5'
        WHEN sem1_gpa <= 2.0 THEN '2. 1.5-2.0'
        WHEN sem1_gpa <= 2.5 THEN '3. 2.0-2.5'
        WHEN sem1_gpa <= 3.0 THEN '4. 2.5-3.0'
        WHEN sem1_gpa <= 3.5 THEN '5. 3.0-3.5'
        ELSE '6. 3.5-4.0'
    END AS sem1_gpa_band,
    CASE
        WHEN stress_index <= 3 THEN '1. Low (<=3)'
        WHEN stress_index <= 5 THEN '2. Moderate (3-5)'
        WHEN stress_index <= 7 THEN '3. High (5-7)'
        ELSE '4. Very high (7+)'
    END AS stress_band,
    ROUND(sem2_gpa - sem1_gpa, 2) AS gpa_change
FROM student_raw;

/* ------------------------------------------------------------
   SECTION 3: ANALYSIS QUESTIONS
   ------------------------------------------------------------ */

-- Q1. Does the program matter?
SELECT program,
       COUNT(*)                     AS students,
       SUM(dropout)                 AS dropouts,
       ROUND(100 * AVG(dropout), 1) AS dropout_pct
FROM student_raw
GROUP BY program
ORDER BY dropout_pct DESC;

-- Q2. Do money and background factors matter?
SELECT 'scholarship' AS factor, scholarship AS value,
       COUNT(*) AS students, ROUND(100 * AVG(dropout), 1) AS dropout_pct
FROM student_raw GROUP BY scholarship
UNION ALL
SELECT 'tuition_debt', tuition_debt,
       COUNT(*), ROUND(100 * AVG(dropout), 1)
FROM student_raw GROUP BY tuition_debt
UNION ALL
SELECT 'first_generation', first_generation,
       COUNT(*), ROUND(100 * AVG(dropout), 1)
FROM student_raw GROUP BY first_generation;

-- Q3. How strongly does attendance predict dropout?
SELECT attendance_band,
       COUNT(*)                     AS students,
       ROUND(100 * AVG(dropout), 1) AS dropout_pct
FROM students_clean
GROUP BY attendance_band
ORDER BY attendance_band;

-- Q4. Does working while studying hurt?
SELECT work_load,
       COUNT(*)                     AS students,
       ROUND(100 * AVG(dropout), 1) AS dropout_pct
FROM students_clean
GROUP BY work_load
ORDER BY work_load;

-- Q5. Is first-semester GPA an early warning sign?
SELECT sem1_gpa_band,
       COUNT(*)                     AS students,
       ROUND(100 * AVG(dropout), 1) AS dropout_pct
FROM students_clean
GROUP BY sem1_gpa_band
ORDER BY sem1_gpa_band;

-- Q6. What do dropouts look like vs. students who stay?
SELECT status,
       COUNT(*)                              AS students,
       ROUND(AVG(attendance_pct), 1)         AS avg_attendance,
       ROUND(AVG(study_hours_week), 1)       AS avg_study_hrs,
       ROUND(AVG(lms_logins_week), 1)        AS avg_lms_logins,
       ROUND(AVG(stress_index), 1)           AS avg_stress,
       ROUND(AVG(part_time_job_hours), 1)    AS avg_job_hrs,
       ROUND(AVG(high_school_gpa), 2)        AS avg_hs_gpa,
       ROUND(AVG(admission_score), 1)        AS avg_admission,
       ROUND(AVG(sem1_credits_passed_pct), 1) AS avg_credits_passed
FROM students_clean
GROUP BY status;

/* ============================================================
   KEY FINDINGS
   - Overall dropout rate: 22%
   - Program, gender, international status: little effect (about +/-2 pts)
   - Attendance: dropout falls from 86% (<=60) to 1.4% (90+)
   - Sem 1 GPA: 93% dropout at <=1.5, 0.1% above 3.5
   - Work hours: 12.7% (none) rising to 42.4% (21+ hrs/week)
   - Scholarship: 13% dropout vs 25% without
   - Tuition debt: 31% dropout vs 20.5% without
   ============================================================ */