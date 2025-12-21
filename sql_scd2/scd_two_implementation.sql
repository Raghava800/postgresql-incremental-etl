-- 1. Setup: Employee Dimension (Target)
CREATE TABLE Employee_Dim (
    surrogate_key SERIAL PRIMARY KEY,
    emp_id INT,
    emp_name VARCHAR(100),
    salary DECIMAL(10,2),
    start_date DATE,
    end_date DATE,
    is_active CHAR(1)
);

-- 2. Step 1: EXPIRE old records
-- Close the history for employees who have changed attributes
UPDATE Employee_Dim main
SET 
    is_active = 'N', 
    end_date = stg.start_date - INTERVAL '1 day'
FROM Employee_Staging stg 
WHERE main.emp_id = stg.emp_id 
  AND main.is_active = 'Y' 
  AND (
      main.emp_name IS DISTINCT FROM stg.emp_name OR 
      main.salary IS DISTINCT FROM stg.salary
  );

-- 3. Step 2: INSERT new versions
-- Insert the new active records from staging
INSERT INTO Employee_Dim (emp_id, emp_name, salary, start_date, end_date, is_active)
SELECT 
    emp_id, 
    emp_name, 
    salary, 
    start_date, 
    NULL, -- End date is null for current record
    'Y'   -- Flag as active
FROM Employee_Staging;