CREATE DATABASE IF NOT EXISTS banking_db;
USE banking_db;

DROP TABLE IF EXISTS bank_transactions;

CREATE TABLE bank_transactions (
    transaction_id     VARCHAR(10)    PRIMARY KEY,
    customer_id        VARCHAR(10)    NOT NULL,
    customer_name      VARCHAR(100)   NOT NULL,
    age                INT,
    gender             VARCHAR(10),
    city               VARCHAR(50),
    account_type       VARCHAR(20),
    transaction_date   DATE,
    transaction_type   VARCHAR(10),
    amount             DECIMAL(15,2),
    balance_after      DECIMAL(15,2),
    merchant_category  VARCHAR(50),
    merchant_name      VARCHAR(100),
    status             VARCHAR(20)
);

 
 
SELECT * FROM bank_transactions LIMIT 10;
 
 
SELECT COUNT(*) AS total_transactions FROM bank_transactions;
 
 
SELECT 
    MIN(transaction_date) AS earliest_date,
    MAX(transaction_date) AS latest_date
FROM bank_transactions;

 
SELECT COUNT(DISTINCT customer_id)       AS unique_customers   FROM bank_transactions;
SELECT COUNT(DISTINCT city)              AS unique_cities       FROM bank_transactions;
SELECT COUNT(DISTINCT account_type)      AS account_types       FROM bank_transactions;
SELECT COUNT(DISTINCT merchant_category) AS spending_categories FROM bank_transactions;

 
SELECT 
    status,
    COUNT(*)                                 AS count,
    ROUND(COUNT(*) * 100.0 / 
          (SELECT COUNT(*) FROM bank_transactions), 2) AS percentage
FROM bank_transactions
GROUP BY status
ORDER BY count DESC;


 
 
SELECT 
    transaction_type,
    COUNT(*)                       AS num_transactions,
    ROUND(SUM(amount), 2)          AS total_amount,
    ROUND(AVG(amount), 2)          AS avg_amount,
    ROUND(MIN(amount), 2)          AS min_amount,
    ROUND(MAX(amount), 2)          AS max_amount
FROM bank_transactions
WHERE status = 'Success'
GROUP BY transaction_type
ORDER BY total_amount DESC;

 
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(*)                               AS num_transactions,
    ROUND(SUM(amount), 2)                  AS total_volume,
    ROUND(AVG(amount), 2)                  AS avg_transaction
FROM bank_transactions
WHERE status = 'Success'
GROUP BY month
ORDER BY month;

 
SELECT 
    DAYNAME(transaction_date)  AS day_of_week,
    COUNT(*)                   AS num_transactions,
    ROUND(SUM(amount), 2)      AS total_amount
FROM bank_transactions
WHERE status = 'Success'
GROUP BY DAYNAME(transaction_date), DAYOFWEEK(transaction_date)
ORDER BY DAYOFWEEK(transaction_date);


 
 
SELECT 
    customer_id,
    customer_name,
    COUNT(*)                  AS num_transactions,
    ROUND(SUM(amount), 2)     AS total_spent,
    ROUND(AVG(amount), 2)     AS avg_transaction,
    MAX(balance_after)        AS latest_balance
FROM bank_transactions
WHERE status = 'Success'
GROUP BY customer_id, customer_name
ORDER BY total_spent DESC
LIMIT 10;

 
SELECT 
    CASE 
        WHEN age BETWEEN 18 AND 30 THEN '18-30 (Young Adults)'
        WHEN age BETWEEN 31 AND 45 THEN '31-45 (Mid Career)'
        WHEN age BETWEEN 46 AND 60 THEN '46-60 (Senior)'
        ELSE '60+ (Retirees)'
    END                          AS age_group,
    COUNT(DISTINCT customer_id)  AS num_customers,
    COUNT(*)                     AS total_transactions,
    ROUND(SUM(amount), 2)        AS total_volume,
    ROUND(AVG(amount), 2)        AS avg_transaction
FROM bank_transactions
WHERE status = 'Success'
GROUP BY age_group
ORDER BY total_volume DESC;

 
SELECT 
    gender,
    COUNT(DISTINCT customer_id)  AS num_customers,
    COUNT(*)                     AS total_transactions,
    ROUND(SUM(amount), 2)        AS total_amount,
    ROUND(AVG(amount), 2)        AS avg_transaction_amount
FROM bank_transactions
WHERE status = 'Success'
GROUP BY gender;

 
SELECT 
    customer_id,
    customer_name,
    city,
    account_type,
    MAX(balance_after) AS peak_balance
FROM bank_transactions
WHERE status = 'Success'
GROUP BY customer_id, customer_name, city, account_type
HAVING peak_balance > 500000
ORDER BY peak_balance DESC;


 
 
SELECT 
    account_type,
    COUNT(DISTINCT customer_id)  AS num_customers,
    COUNT(*)                     AS total_transactions,
    ROUND(SUM(amount), 2)        AS total_volume,
    ROUND(AVG(amount), 2)        AS avg_transaction,
    ROUND(AVG(balance_after), 2) AS avg_balance
FROM bank_transactions
WHERE status = 'Success'
GROUP BY account_type
ORDER BY total_volume DESC;

 
SELECT 
    account_type,
    SUM(CASE WHEN transaction_type = 'Credit' THEN amount ELSE 0 END) AS total_credits,
    SUM(CASE WHEN transaction_type = 'Debit'  THEN amount ELSE 0 END) AS total_debits,
    ROUND(
        SUM(CASE WHEN transaction_type = 'Credit' THEN amount ELSE 0 END) /
        NULLIF(SUM(CASE WHEN transaction_type = 'Debit' THEN amount ELSE 0 END), 0)
    , 2) AS credit_to_debit_ratio
FROM bank_transactions
WHERE status = 'Success'
GROUP BY account_type;


 
SELECT 
    merchant_category,
    COUNT(*)                  AS num_transactions,
    ROUND(SUM(amount), 2)     AS total_spent,
    ROUND(AVG(amount), 2)     AS avg_spent,
    ROUND(SUM(amount) * 100.0 / 
          (SELECT SUM(amount) FROM bank_transactions 
           WHERE status = 'Success' AND transaction_type = 'Debit'), 2
    ) AS pct_of_total_spending
FROM bank_transactions
WHERE status = 'Success' AND transaction_type = 'Debit'
GROUP BY merchant_category
ORDER BY total_spent DESC;

 
SELECT 
    merchant_name,
    merchant_category,
    COUNT(*)               AS num_transactions,
    ROUND(SUM(amount), 2)  AS total_amount
FROM bank_transactions
WHERE status = 'Success' AND transaction_type = 'Debit'
GROUP BY merchant_name, merchant_category
ORDER BY num_transactions DESC
LIMIT 10;

 
SELECT 
    gender,
    merchant_category,
    ROUND(SUM(amount), 2)  AS total_spent,
    COUNT(*)               AS num_transactions
FROM bank_transactions
WHERE status = 'Success' AND transaction_type = 'Debit'
GROUP BY gender, merchant_category
ORDER BY gender, total_spent DESC;


 

 
SELECT 
    city,
    COUNT(DISTINCT customer_id)  AS num_customers,
    COUNT(*)                     AS num_transactions,
    ROUND(SUM(amount), 2)        AS total_volume,
    ROUND(AVG(amount), 2)        AS avg_transaction
FROM bank_transactions
WHERE status = 'Success'
GROUP BY city
ORDER BY total_volume DESC;

-- 6.2  Top city per merchant category
SELECT 
    city,
    merchant_category,
    ROUND(SUM(amount), 2) AS total_spent
FROM bank_transactions
WHERE status = 'Success' AND transaction_type = 'Debit'
GROUP BY city, merchant_category
ORDER BY city, total_spent DESC;


 
SELECT 
    customer_id,
    customer_name,
    transaction_date,
    amount,
    transaction_type,
    SUM(CASE WHEN transaction_type = 'Credit' THEN amount 
             WHEN transaction_type = 'Debit'  THEN -amount 
             ELSE 0 END) 
        OVER (PARTITION BY customer_id ORDER BY transaction_date) AS running_balance
FROM bank_transactions
WHERE status = 'Success'
ORDER BY customer_id, transaction_date;

 
SELECT 
    customer_id,
    customer_name,
    city,
    ROUND(SUM(amount), 2) AS total_amount,
    RANK() OVER (ORDER BY SUM(amount) DESC) AS spending_rank
FROM bank_transactions
WHERE status = 'Success'
GROUP BY customer_id, customer_name, city
ORDER BY spending_rank;

 
WITH monthly_volume AS (
    SELECT 
        DATE_FORMAT(transaction_date, '%Y-%m') AS month,
        ROUND(SUM(amount), 2) AS total_volume
    FROM bank_transactions
    WHERE status = 'Success'
    GROUP BY month
)
SELECT 
    month,
    total_volume,
    LAG(total_volume) OVER (ORDER BY month)  AS prev_month_volume,
    ROUND(
        (total_volume - LAG(total_volume) OVER (ORDER BY month)) * 100.0 /
        NULLIF(LAG(total_volume) OVER (ORDER BY month), 0)
    , 2) AS mom_growth_pct
FROM monthly_volume
ORDER BY month;

 
WITH city_category AS (
    SELECT 
        city,
        merchant_category,
        ROUND(SUM(amount), 2)                                       AS total_spent,
        RANK() OVER (PARTITION BY city ORDER BY SUM(amount) DESC)   AS rnk
    FROM bank_transactions
    WHERE status = 'Success' AND transaction_type = 'Debit'
    GROUP BY city, merchant_category
)
SELECT city, merchant_category, total_spent
FROM city_category
WHERE rnk = 1
ORDER BY total_spent DESC;

 
WITH customer_stats AS (
    SELECT 
        customer_id,
        customer_name,
        MIN(transaction_date)              AS first_txn,
        MAX(transaction_date)              AS last_txn,
        COUNT(*)                           AS num_transactions,
        ROUND(SUM(amount), 2)              AS total_volume,
        ROUND(AVG(amount), 2)              AS avg_ticket,
        DATEDIFF(MAX(transaction_date), 
                 MIN(transaction_date))    AS customer_lifespan_days
    FROM bank_transactions
    WHERE status = 'Success'
    GROUP BY customer_id, customer_name
)
SELECT 
    *,
    ROUND(total_volume / NULLIF(customer_lifespan_days, 0) * 365, 2) AS annualised_value
FROM customer_stats
ORDER BY total_volume DESC;


 
SELECT 
    customer_id,
    customer_name,
    COUNT(*) AS failed_transactions,
    SUM(amount) AS failed_amount
FROM bank_transactions
WHERE status = 'Failed'
GROUP BY customer_id, customer_name
ORDER BY failed_transactions DESC;

 
SELECT *
FROM bank_transactions
WHERE amount > 2 * (SELECT AVG(amount) FROM bank_transactions WHERE status = 'Success')
  AND status = 'Success'
ORDER BY amount DESC;

 
SELECT 
    customer_id,
    customer_name,
    ROUND(SUM(CASE WHEN transaction_type='Debit' THEN amount ELSE 0 END), 2) AS total_debits,
    ROUND(AVG(balance_after), 2)                                             AS avg_balance,
    ROUND(
        SUM(CASE WHEN transaction_type='Debit' THEN amount ELSE 0 END) /
        NULLIF(AVG(balance_after), 0) * 100, 2
    )                                                                         AS debit_balance_ratio_pct
FROM bank_transactions
WHERE status = 'Success'
GROUP BY customer_id, customer_name
HAVING debit_balance_ratio_pct > 50
ORDER BY debit_balance_ratio_pct DESC;

 