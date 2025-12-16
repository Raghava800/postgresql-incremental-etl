# Incremental ETL Pipeline using PostgreSQL

This project demonstrates a **beginner-friendly incremental ETL pipeline** implemented using **PostgreSQL stored procedures**.

It showcases how real-world ETL pipelines:
- Load only new or updated data
- Avoid duplicates
- Track ETL state using a control table
- Implement UPSERT logic

---

## 🚀 Project Overview

**Scenario**  
Customer data arrives continuously into a source table.  
The goal is to incrementally load this data into a target table while handling updates safely.

---

## 🏗️ Architecture

source_customers → incremental ETL procedure → customers
↓
etl_control (watermark)

yaml
Copy code

---

## 🛠️ Technologies Used

- PostgreSQL
- SQL
- PL/pgSQL (Stored Procedures)

---

## 📊 Tables Used

### 1. source_customers
Stores raw customer data from source systems.

### 2. customers
Stores clean and deduplicated customer data.

### 3. etl_control
Tracks the last successful ETL run timestamp (watermark).

---

## ⚙️ ETL Logic Explained

1. Read last processed timestamp from `etl_control`
2. Select only records updated after last run
3. Insert new records into target table
4. Update existing records using UPSERT (`ON CONFLICT`)
5. Update watermark after successful load

---

## ▶️ How to Run

1. Clone the repository:
```bash
git clone https://github.com/<your-username>/postgresql-incremental-etl.git
Execute the SQL file:

sql
Copy code
sql/incremental_customer_etl.sql
Run the ETL:

sql
Copy code
CALL incremental_customer_etl();
🔁 Incremental Load Example
If a record already exists:

It gets updated
If a new record arrives:

It gets inserted

The ETL can be safely re-run multiple times.

📌 Key Concepts Demonstrated
Incremental ETL

Watermark pattern

UPSERT logic

Stored procedures

Production-style SQL ETL

🎯 Who Is This For?
Beginner Data Engineers

SQL learners

ETL / Data Pipeline enthusiasts

Interview preparation