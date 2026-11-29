CREATE DATABASE HR_Analytics;
 USE HR_Analytics;
SELECT DATABASE();

SELECT * FROM fact_employee_hr;

SELECT COUNT(*) AS total_records
FROM fact_employee_hr;

DESCRIBE fact_employee_hr;

SELECT employee_key, COUNT(*) AS duplicate_count
FROM fact_employee_hr
GROUP BY employee_key
HAVING COUNT(*) > 1;
SELECT
    SUM(employee_key IS NULL) AS missing_employee_keys,
    SUM(annual_salary IS NULL) AS missing_salary,
    SUM(attrition_flag IS NULL) AS missing_attrition
FROM fact_employee_hr;
SELECT COUNT(DISTINCT employee_key) AS total_employees
FROM fact_employee_hr;
SELECT COUNT(DISTINCT employee_key) AS employees_left
FROM fact_employee_hr
WHERE attrition_flag = 1;
SELECT
    COUNT(DISTINCT CASE
        WHEN attrition_flag = 1 THEN employee_key
    END) AS employees_left,

    COUNT(DISTINCT employee_key) AS total_employees,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN attrition_flag = 1 THEN employee_key
        END) * 100.0 /
        COUNT(DISTINCT employee_key),
        2
    ) AS attrition_rate
FROM fact_employee_hr;
SELECT ROUND(AVG(annual_salary), 2) AS average_annual_salary
FROM fact_employee_hr;

SELECT ROUND(AVG(job_satisfaction), 2) AS average_job_satisfaction
FROM fact_employee_hr;

SELECT
    d.department_name,
    COUNT(DISTINCT f.employee_key) AS total_employees,
    COUNT(DISTINCT CASE
        WHEN f.attrition_flag = 1 THEN f.employee_key
    END) AS employees_left,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN f.attrition_flag = 1 THEN f.employee_key
        END) * 100.0 /
        COUNT(DISTINCT f.employee_key),
        2
    ) AS attrition_rate
FROM fact_employee_hr f
JOIN dim_department d
    ON f.department_key = d.department_key
GROUP BY d.department_name
ORDER BY attrition_rate DESC;

SELECT
    j.job_role_key,
    COUNT(DISTINCT f.employee_key) AS total_employees,
    COUNT(DISTINCT CASE
        WHEN f.attrition_flag = 1 THEN f.employee_key
    END) AS employees_left,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN f.attrition_flag = 1 THEN f.employee_key
        END) * 100.0 /
        COUNT(DISTINCT f.employee_key),
        2
    ) AS attrition_rate
FROM fact_employee_hr f
JOIN dim_job_role j
    ON f.job_role_key = j.job_role_key
GROUP BY j.job_role_key
ORDER BY attrition_rate DESC;

SELECT
    l.location_key,
    COUNT(DISTINCT f.employee_key) AS total_employees,
    COUNT(DISTINCT CASE
        WHEN f.attrition_flag = 1 THEN f.employee_key
    END) AS employees_left,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN f.attrition_flag = 1 THEN f.employee_key
        END) * 100.0 /
        COUNT(DISTINCT f.employee_key),
        2
    ) AS attrition_rate
FROM fact_employee_hr f
JOIN dim_location l
    ON f.location_key = l.location_key
GROUP BY l.location_key
ORDER BY attrition_rate DESC;

SELECT
    d.department_key,
    ROUND(AVG(f.annual_salary), 2) AS average_salary,
    MAX(f.annual_salary) AS highest_salary,
    MIN(f.annual_salary) AS lowest_salary
FROM fact_employee_hr f
JOIN dim_department d
    ON f.department_key = d.department_key
GROUP BY d.department_key
ORDER BY average_salary DESC;

SELECT
    employee_key,
    annual_salary
FROM fact_employee_hr
WHERE annual_salary > (
    SELECT AVG(annual_salary)
    FROM fact_employee_hr
)
ORDER BY annual_salary DESC;

SELECT
    attrition_flag,
    COUNT(*) AS employee_count,
    ROUND(AVG(annual_salary), 2) AS average_salary
FROM fact_employee_hr
GROUP BY attrition_flag;

SELECT
    CASE
        WHEN overtime_hours_per_month > 0 THEN 'Overtime'
        ELSE 'No Overtime'
    END AS overtime_status,

    COUNT(DISTINCT employee_key) AS total_employees,

    COUNT(DISTINCT CASE
        WHEN attrition_flag = 1 THEN employee_key
    END) AS employees_left,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN attrition_flag = 1 THEN employee_key
        END) * 100.0 /
        COUNT(DISTINCT employee_key),
        2
    ) AS attrition_rate

FROM fact_employee_hr
GROUP BY overtime_status
ORDER BY attrition_rate DESC;

SELECT
    job_satisfaction,
    COUNT(DISTINCT employee_key) AS total_employees,
    COUNT(DISTINCT CASE
        WHEN attrition_flag = 1 THEN employee_key
    END) AS employees_left,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN attrition_flag = 1 THEN employee_key
        END) * 100.0 /
        COUNT(DISTINCT employee_key),
        2
    ) AS attrition_rate
FROM fact_employee_hr
GROUP BY job_satisfaction
ORDER BY job_satisfaction;

SELECT
    CASE
        WHEN years_at_company < 2 THEN '0-1 Years'
        WHEN years_at_company < 5 THEN '2-4 Years'
        WHEN years_at_company < 10 THEN '5-9 Years'
        ELSE '10+ Years'
    END AS tenure_group,

    COUNT(DISTINCT employee_key) AS total_employees,

    COUNT(DISTINCT CASE
        WHEN attrition_flag = 1 THEN employee_key
    END) AS employees_left,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN attrition_flag = 1 THEN employee_key
        END) * 100.0 /
        COUNT(DISTINCT employee_key),
        2
    ) AS attrition_rate

FROM fact_employee_hr
GROUP BY tenure_group
ORDER BY attrition_rate DESC;

WITH department_attrition AS (
    SELECT
        d.department_name,
        COUNT(DISTINCT f.employee_key) AS total_employees,
        COUNT(DISTINCT CASE
            WHEN f.attrition_flag = 1 THEN f.employee_key
        END) AS employees_left,

        ROUND(
            COUNT(DISTINCT CASE
                WHEN f.attrition_flag = 1 THEN f.employee_key
            END) * 100.0 /
            COUNT(DISTINCT f.employee_key),
            2
        ) AS attrition_rate

    FROM fact_employee_hr f
    JOIN dim_department d
        ON f.department_key = d.department_key

    GROUP BY d.department_name
)

SELECT
    department_name,
    total_employees,
    employees_left,
    attrition_rate,
    RANK() OVER (
        ORDER BY attrition_rate DESC
    ) AS attrition_rank
FROM department_attrition;