USE AmexAnalyticsV2;
GO

-- ===================================================================
-- Q1: Which customer segments generate the most transaction revenue?
-- ===================================================================
SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_id)      AS num_customers,
    COUNT(t.transaction_id)            AS num_transactions,
    SUM(t.amount)                      AS total_revenue,
    ROUND(AVG(t.amount), 2)            AS avg_transaction_amount
FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.customer_segment
ORDER BY total_revenue DESC;

-- ===================================================================
-- Q2: Spending breakdown by merchant category
-- ===================================================================
SELECT
    merchant_category,
    COUNT(*)                                     AS num_transactions,
    SUM(amount)                                   AS total_spend,
    ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 2) AS pct_of_total_spend
FROM transactions
GROUP BY merchant_category
ORDER BY total_spend DESC;


-- ===================================================================
-- Q3: Month-over-month transaction trend
-- ===================================================================
SELECT
    FORMAT(transaction_date, 'yyyy-MM') AS txn_month,
    COUNT(*)                            AS num_transactions,
    SUM(amount)                         AS total_spend
FROM transactions
GROUP BY FORMAT(transaction_date, 'yyyy-MM')
ORDER BY txn_month;


-- ===================================================================
-- Q4: Delinquency rate by customer segment
-- ===================================================================
SELECT
    c.customer_segment,
    COUNT(p.payment_id)                                           AS total_payments,
    SUM(CASE WHEN p.paid_on_time = 0 THEN 1 ELSE 0 END)           AS late_payments,
    ROUND(100.0 * SUM(CASE WHEN p.paid_on_time = 0 THEN 1 ELSE 0 END)
        / COUNT(p.payment_id), 2)                                 AS late_payment_pct
FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN payments p ON a.account_id = p.account_id
GROUP BY c.customer_segment
ORDER BY late_payment_pct DESC;


-- ===================================================================
-- Q5: Top 10 highest-value customers by total spend
-- ===================================================================
SELECT TOP 10
    c.customer_id,
    c.first_name + ' ' + c.last_name  AS customer_name,
    c.customer_segment,
    SUM(t.amount)                     AS total_spend
FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_segment
ORDER BY total_spend DESC;


-- ===================================================================
-- Q6: Refined fraud cluster detection (3+ high-value txns within 30 min)
-- ===================================================================
WITH
    ranked_txns
    AS
    (
        SELECT
            account_id, transaction_id, transaction_date, amount,
            LAG(transaction_date) OVER (PARTITION BY account_id ORDER BY transaction_date) AS prev_txn_time
        FROM transactions
        WHERE amount > 500
    ),
    flagged
    AS
    (
        SELECT *,
            DATEDIFF(MINUTE, prev_txn_time, transaction_date) AS minutes_since_prev
        FROM ranked_txns
        WHERE DATEDIFF(MINUTE, prev_txn_time, transaction_date) <= 30
    )
SELECT account_id, COUNT(*) AS cluster_size, MIN(transaction_date) AS cluster_start, SUM(amount) AS cluster_total
FROM flagged
GROUP BY account_id
HAVING COUNT(*) >= 2
ORDER BY cluster_total DESC;


-- ===================================================================
-- Q7: Average transaction size and credit utilization by card type
-- ===================================================================
SELECT
    a.card_type,
    COUNT(DISTINCT a.account_id)         AS num_accounts,
    ROUND(AVG(t.amount), 2)              AS avg_transaction_amount,
    ROUND(AVG(a.credit_limit), 2)        AS avg_credit_limit,
    ROUND(SUM(t.amount) / COUNT(DISTINCT a.account_id), 2) AS avg_total_spend_per_account
FROM accounts a
    JOIN transactions t ON a.account_id = t.account_id
GROUP BY a.card_type
ORDER BY avg_transaction_amount DESC;