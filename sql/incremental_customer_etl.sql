/* ============================================================
   1. SOURCE TABLE (RAW DATA)
   ------------------------------------------------------------
   This table represents raw incoming data from source systems
   like applications, APIs, files, etc.
   ============================================================ */

CREATE TABLE source_customers (
    customer_id INT,          -- Unique ID from source system
    name TEXT,                -- Customer name (raw)
    email TEXT,               -- Customer email (raw)
    updated_at TIMESTAMP      -- Last updated time in source
);



/* ============================================================
   2. INSERT SAMPLE DATA INTO SOURCE TABLE
   ------------------------------------------------------------
   Initial data to simulate historical load
   ============================================================ */

INSERT INTO source_customers (customer_id, name, email, updated_at)
VALUES
(1, 'Ravi', 'ravi@gmail.com', '2024-12-01 10:00:00'),
(2, 'Anita', 'anita@gmail.com', '2024-12-01 11:00:00');



/* ============================================================
   3. TARGET TABLE (CLEAN / FINAL DATA)
   ------------------------------------------------------------
   Stores deduplicated, latest customer records
   ============================================================ */

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,  -- Primary key required for UPSERT
    name TEXT,                     -- Clean customer name
    email TEXT,                    -- Clean customer email
    updated_at TIMESTAMP           -- Latest update timestamp
);



/* ============================================================
   4. ETL CONTROL TABLE (WATERMARK TABLE)
   ------------------------------------------------------------
   Stores last successful ETL run time
   Used for incremental loading
   ============================================================ */

CREATE TABLE etl_control (
    process_name TEXT PRIMARY KEY, -- Name of ETL process
    last_run_time TIMESTAMP        -- Last processed timestamp
);



/* ============================================================
   5. INITIALIZE CONTROL TABLE
   ------------------------------------------------------------
   Using very old date so first run loads all data
   ============================================================ */

INSERT INTO etl_control (process_name, last_run_time)
VALUES ('customer_etl', '1900-01-01');



/* ============================================================
   6. STORED PROCEDURE: INCREMENTAL ETL LOGIC
   ------------------------------------------------------------
   Steps:
   1. Read last_run_time (watermark)
   2. Load only new/updated records
   3. UPSERT into target table
   4. Update watermark
   ============================================================ */

CREATE OR REPLACE PROCEDURE incremental_customer_etl()
LANGUAGE plpgsql
AS
$$
DECLARE
    v_last_run TIMESTAMP;  -- Variable to store last ETL run time
BEGIN

    -- Step 1: Get last successful run time from control table
    SELECT last_run_time
    INTO v_last_run
    FROM etl_control
    WHERE process_name = 'customer_etl';


    -- Step 2: Insert new or updated records into target table
    -- INSERT ... SELECT is used for ETL
    -- WHERE clause ensures incremental load
    -- ON CONFLICT implements UPSERT logic
    INSERT INTO customers (customer_id, name, email, updated_at)
    SELECT
        customer_id,
        name,
        email,
        updated_at
    FROM source_customers
    WHERE updated_at > v_last_run
    ON CONFLICT (customer_id)
    DO UPDATE SET
        name = EXCLUDED.name,
        email = EXCLUDED.email,
        updated_at = EXCLUDED.updated_at;


    -- Step 3: Update watermark after successful load
    UPDATE etl_control
    SET last_run_time = (
        SELECT MAX(updated_at) FROM source_customers
    )
    WHERE process_name = 'customer_etl';


    -- Step 4: Log success message
    RAISE NOTICE 'Incremental ETL completed successfully';

END;
$$;



/* ============================================================
   7. PRE-RUN VALIDATION
   ============================================================ */

-- Check source data
SELECT * FROM source_customers;

-- Check target table before ETL
SELECT * FROM customers;

-- Check control table (watermark)
SELECT * FROM etl_control;



/* ============================================================
   8. RUN THE ETL
   ============================================================ */

CALL incremental_customer_etl();



/* ============================================================
   9. POST-RUN VALIDATION
   ============================================================ */

SELECT * FROM customers;



/* ============================================================
   10. TESTING INCREMENTAL LOAD (OPTIONAL)
   ------------------------------------------------------------
   Uncomment to test incremental behavior
   ============================================================ */

-- INSERT INTO source_customers VALUES
-- (2, 'Anita Sharma', 'anita.sharma@gmail.com', now()),
-- (3, 'Vikram', 'vikram@gmail.com', now());

-- CALL incremental_customer_etl();

-- SELECT * FROM customers;
