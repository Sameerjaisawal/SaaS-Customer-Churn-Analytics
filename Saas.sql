create database Saas;
Show Tables;
Use Saas;
SELECT 'Customers' AS Table_Name, COUNT(*) AS Total_Rows FROM Customers
UNION ALL
SELECT 'Product_Usage', COUNT(*) FROM Product_Usage
UNION ALL
SELECT 'Subscriptions', COUNT(*) FROM Subscriptions
UNION ALL
SELECT 'Support_Tickets', COUNT(*) FROM Support_Tickets;

DESCRIBE Customers;

ALTER TABLE Customers
RENAME COLUMN `ï»¿customer_id` TO customer_id;

SELECT
    COUNT(MyUnknownColumn) AS Column1_Data,
    COUNT(`MyUnknownColumn_[0]`) AS Column2_Data
FROM Customers;

SELECT
    `MyUnknownColumn`,
    `MyUnknownColumn_[0]`
FROM Customers
LIMIT 10;

SELECT
SUM(CASE WHEN TRIM(MyUnknownColumn) <> '' THEN 1 ELSE 0 END) AS Column1_NonBlank,
SUM(CASE WHEN TRIM(`MyUnknownColumn_[0]`) <> '' THEN 1 ELSE 0 END) AS Column2_NonBlank
FROM Customers;

ALTER TABLE Customers
DROP COLUMN MyUnknownColumn,
DROP COLUMN `MyUnknownColumn_[0]`;

DESCRIBE Customers;

DESCRIBE Product_Usage;

ALTER TABLE Product_Usage
RENAME COLUMN `ï»¿usage_id` TO usage_id;

DESCRIBE Subscriptions;

ALTER TABLE Subscriptions
RENAME COLUMN `ï»¿subscription_id` TO subscription_id;

describe support_tickets;

ALTER TABLE Support_Tickets
RENAME COLUMN `ï»¿ticket_id` TO ticket_id;

SELECT 'Customers' AS Table_Name, COUNT(*) AS Total_Rows FROM Customers
UNION ALL
SELECT 'Product_Usage', COUNT(*) FROM Product_Usage
UNION ALL
SELECT 'Subscriptions', COUNT(*) FROM Subscriptions
UNION ALL
SELECT 'Support_Tickets', COUNT(*) FROM Support_Tickets;

DESCRIBE Product_Usage;

SELECT DISTINCT is_churned
FROM Customers;

SELECT
    plan_type,
    COUNT(DISTINCT customer_id) AS active_customers,
    SUM(total_amount_paid) AS total_revenue,
    ROUND(
        SUM(total_amount_paid) /
        COUNT(DISTINCT customer_id), 2
    ) AS avg_revenue_per_active_customer
FROM Customers
WHERE is_churned = 'FALSE'
GROUP BY plan_type
ORDER BY avg_revenue_per_active_customer DESC;

SELECT
    c.customer_id,
    c.customer_name,
    SUM(p.total_minutes) AS total_usage_minutes
FROM Customers c
JOIN Product_Usage p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_usage_minutes DESC
LIMIT 5;

SELECT
    industry,
    COUNT(*) AS total_customers,
    SUM(CASE
        WHEN is_churned = 'TRUE' THEN 1
        ELSE 0
    END) AS churned_customers,
    ROUND(
        SUM(CASE
            WHEN is_churned = 'TRUE' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS churn_rate_percentage
FROM Customers
GROUP BY industry
ORDER BY churn_rate_percentage DESC;

SELECT
    DATE_FORMAT(STR_TO_DATE(signup_date, '%Y-%m-%d'), '%Y-%m') AS month,
    COUNT(*) AS new_signups,
    SUM(
        CASE
            WHEN is_churned = 'TRUE'
            THEN 1
            ELSE 0
        END
    ) AS churned_customers
FROM Customers
GROUP BY month
ORDER BY month;

SELECT
    MIN(signup_date) AS first_signup_date,
    MAX(signup_date) AS last_signup_date,
    COUNT(*) AS total_customers
FROM Customers;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(signup_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS month,
    COUNT(*) AS new_signups,
    SUM(
        CASE
            WHEN is_churned = 'TRUE' THEN 1
            ELSE 0
        END
    ) AS churned_customers
FROM Customers
GROUP BY month
ORDER BY month;

SELECT
    MIN(STR_TO_DATE(signup_date, '%d-%m-%Y')) AS first_date,
    MAX(STR_TO_DATE(signup_date, '%d-%m-%Y')) AS last_date,
    COUNT(*) AS total_customers,
    SUM(
        STR_TO_DATE(signup_date, '%d-%m-%Y') IS NULL
    ) AS invalid_dates
FROM Customers;

SELECT
    c.customer_id,
    c.customer_name,
    c.churn_date,
    COUNT(p.usage_id) AS logins_before_churn
FROM Customers c
LEFT JOIN Product_Usage p
    ON c.customer_id = p.customer_id
    AND STR_TO_DATE(p.date, '%d-%m-%Y')
        >= DATE_SUB(
            STR_TO_DATE(c.churn_date, '%d-%m-%Y'),
            INTERVAL 1 MONTH
        )
    AND STR_TO_DATE(p.date, '%d-%m-%Y')
        < STR_TO_DATE(c.churn_date, '%d-%m-%Y')
WHERE c.is_churned = 'TRUE'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.churn_date
HAVING COUNT(p.usage_id) = 0;

SELECT
    customer_id,
    SUM(total_minutes) AS total_usage_minutes
FROM Product_Usage
GROUP BY customer_id
ORDER BY total_usage_minutes DESC
LIMIT 5;

SELECT
    COUNT(*) AS matched_records
FROM Customers c
JOIN Product_Usage p
    ON TRIM(c.customer_id) = TRIM(p.customer_id);
    
    SELECT
    p.customer_id,
    MAX(c.customer_name) AS customer_name,
    SUM(p.total_minutes) AS total_usage_minutes
FROM Product_Usage p
JOIN Customers c
    ON p.customer_id = c.customer_id
GROUP BY p.customer_id
ORDER BY total_usage_minutes DESC
LIMIT 5;

SELECT
    industry,
    COUNT(*) AS total_customers,
    SUM(CASE
        WHEN is_churned = 'TRUE' THEN 1
        ELSE 0
    END) AS churned_customers,
    ROUND(
        SUM(CASE
            WHEN is_churned = 'TRUE' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS churn_rate_percentage
FROM Customers
GROUP BY industry
ORDER BY churn_rate_percentage DESC;

SELECT
    DATE_FORMAT(STR_TO_DATE(signup_date, '%Y-%m-%d'), '%Y-%m') AS month,
    COUNT(*) AS new_signups
FROM Customers
GROUP BY month
ORDER BY month;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(churn_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS month,
    COUNT(*) AS monthly_churns
FROM Customers
WHERE is_churned = 'TRUE'
  AND churn_date IS NOT NULL
  AND TRIM(churn_date) <> ''
GROUP BY month
ORDER BY month;

SELECT
    months.month,
    COALESCE(s.new_signups, 0) AS new_signups,
    COALESCE(ch.monthly_churns, 0) AS monthly_churns
FROM
(
    SELECT DATE_FORMAT(
        STR_TO_DATE(signup_date, '%d-%m-%Y'), '%Y-%m'
    ) AS month
    FROM Customers

    UNION

    SELECT DATE_FORMAT(
        STR_TO_DATE(churn_date, '%d-%m-%Y'), '%Y-%m'
    ) AS month
    FROM Customers
    WHERE is_churned = 'TRUE'
) months
LEFT JOIN
(
    SELECT
        DATE_FORMAT(STR_TO_DATE(signup_date, '%d-%m-%Y'), '%Y-%m') AS month,
        COUNT(*) AS new_signups
    FROM Customers
    GROUP BY month
) s ON months.month = s.month
LEFT JOIN
(
    SELECT
        DATE_FORMAT(STR_TO_DATE(churn_date, '%d-%m-%Y'), '%Y-%m') AS month,
        COUNT(*) AS monthly_churns
    FROM Customers
    WHERE is_churned = 'TRUE'
    GROUP BY month
) ch ON months.month = ch.month
ORDER BY months.month;

SELECT
    c.customer_id,
    c.customer_name,
    c.churn_date,
    COUNT(p.usage_id) AS logins_before_churn
FROM Customers c
LEFT JOIN Product_Usage p
    ON c.customer_id = p.customer_id
    AND STR_TO_DATE(p.date, '%d-%m-%Y')
        >= DATE_SUB(
            STR_TO_DATE(c.churn_date, '%d-%m-%Y'),
            INTERVAL 1 MONTH
        )
    AND STR_TO_DATE(p.date, '%d-%m-%Y')
        < STR_TO_DATE(c.churn_date, '%d-%m-%Y')
WHERE c.is_churned = 'TRUE'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.churn_date
HAVING COUNT(p.usage_id) = 0;

SELECT
    st.ticket_type,
    COUNT(*) AS total_tickets,
    COUNT(DISTINCT st.customer_id) AS total_customers
FROM Support_Tickets st
JOIN Customers c
    ON st.customer_id = c.customer_id
WHERE c.is_churned = 'TRUE'
GROUP BY st.ticket_type
ORDER BY total_tickets DESC;

SELECT
    customer_id,
    date,
    logins,
    ROUND(
        AVG(logins) OVER (
            PARTITION BY customer_id
            ORDER BY STR_TO_DATE(date, '%d-%m-%Y')
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ), 2
    ) AS rolling_30_day_avg_logins
FROM Product_Usage
ORDER BY customer_id, STR_TO_DATE(date, '%d-%m-%Y');

SELECT
    customer_id,
    DATE_FORMAT(
        STR_TO_DATE(date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS usage_month,
    ROUND(AVG(total_minutes), 2) AS avg_usage_minutes
FROM Product_Usage
GROUP BY
    customer_id,
    DATE_FORMAT(STR_TO_DATE(date, '%d-%m-%Y'), '%Y-%m')
ORDER BY customer_id, usage_month;

SELECT `date`
FROM Product_Usage
LIMIT 5;

SELECT
    customer_id,
    DATE_FORMAT(
        STR_TO_DATE(`date`, '%d-%m-%Y'),
        '%Y-%m'
    ) AS usage_month,
    ROUND(AVG(total_minutes), 2) AS avg_usage_minutes
FROM Product_Usage
WHERE STR_TO_DATE(`date`, '%d-%m-%Y') IS NOT NULL
GROUP BY
    customer_id,
    DATE_FORMAT(
        STR_TO_DATE(`date`, '%d-%m-%Y'),
        '%Y-%m'
    )
ORDER BY customer_id, usage_month;

WITH monthly_usage AS (
    SELECT
        customer_id,
        STR_TO_DATE(
            CONCAT(
                DATE_FORMAT(
                    STR_TO_DATE(`date`, '%d-%m-%Y'),
                    '%Y-%m'
                ),
                '-01'
            ),
            '%Y-%m-%d'
        ) AS usage_month,
        AVG(total_minutes) AS avg_usage_minutes
    FROM Product_Usage
    WHERE STR_TO_DATE(`date`, '%d-%m-%Y') IS NOT NULL
    GROUP BY customer_id, usage_month
),
usage_comparison AS (
    SELECT
        customer_id,
        usage_month,
        avg_usage_minutes,
        LAG(usage_month) OVER (
            PARTITION BY customer_id
            ORDER BY usage_month
        ) AS previous_month,
        LAG(avg_usage_minutes) OVER (
            PARTITION BY customer_id
            ORDER BY usage_month
        ) AS previous_avg
    FROM monthly_usage
)
SELECT
    customer_id,
    DATE_FORMAT(previous_month, '%Y-%m') AS previous_month,
    DATE_FORMAT(usage_month, '%Y-%m') AS current_month,
    ROUND(previous_avg, 2) AS previous_avg_usage,
    ROUND(avg_usage_minutes, 2) AS current_avg_usage,
    ROUND(previous_avg - avg_usage_minutes, 2) AS usage_drop
FROM usage_comparison
WHERE previous_month = DATE_SUB(usage_month, INTERVAL 1 MONTH)
  AND previous_avg > avg_usage_minutes
ORDER BY usage_drop DESC
LIMIT 1;

SELECT
    s.customer_id,
    SUM(s.amount) AS total_paid,
    COUNT(*) AS subscription_records
FROM Subscriptions s
WHERE s.payment_status = 'Paid'
  AND NOT EXISTS (
      SELECT 1
      FROM Product_Usage p
      WHERE p.customer_id = s.customer_id
  )
GROUP BY s.customer_id
ORDER BY total_paid DESC;


USE Saas;

WITH customer_usage AS (
    SELECT
        c.customer_id,
        c.customer_name,
        COALESCE(SUM(p.total_minutes), 0) AS total_usage_minutes
    FROM Customers c
    LEFT JOIN Product_Usage p
        ON c.customer_id = p.customer_id
    GROUP BY
        c.customer_id,
        c.customer_name
),
average_usage AS (
    SELECT AVG(total_usage_minutes) AS avg_usage
    FROM customer_usage
)
SELECT
    cu.customer_id,
    cu.customer_name,
    cu.total_usage_minutes,
    ROUND(au.avg_usage, 2) AS average_usage
FROM customer_usage cu
CROSS JOIN average_usage au
WHERE cu.total_usage_minutes > au.avg_usage
ORDER BY cu.total_usage_minutes DESC;

DESCRIBE Support_Tickets;


SELECT
    c.customer_id,
    c.customer_name,
    c.signup_date,
    c.churn_date
FROM Customers c
WHERE c.is_churned = 'TRUE'
AND NOT EXISTS (
    SELECT 1
    FROM Support_Tickets st
    WHERE st.customer_id = c.customer_id
    AND STR_TO_DATE(st.ticket_date, '%d-%m-%Y')
        < STR_TO_DATE(c.churn_date, '%d-%m-%Y')
)
ORDER BY STR_TO_DATE(c.churn_date, '%d-%m-%Y');

SELECT
    st.customer_id,
    c.customer_name,
    st.ticket_id,
    st.ticket_date,
    pu.product_name,
    pu.`date` AS usage_date
FROM Support_Tickets st
JOIN Product_Usage pu
    ON st.customer_id = pu.customer_id
   AND STR_TO_DATE(st.ticket_date, '%d-%m-%Y')
       = STR_TO_DATE(pu.`date`, '%d-%m-%Y')
JOIN Customers c
    ON st.customer_id = c.customer_id
ORDER BY st.customer_id;

SELECT
    SUM(CASE
        WHEN c.is_churned = 'TRUE' THEN s.amount
        ELSE 0
    END) AS churned_customer_revenue,
    SUM(s.amount) AS total_subscription_revenue,
    ROUND(
        SUM(CASE
            WHEN c.is_churned = 'TRUE' THEN s.amount
            ELSE 0
        END) * 100.0 / NULLIF(SUM(s.amount), 0),
        2
    ) AS churned_revenue_percentage
FROM Subscriptions s
JOIN Customers c
    ON s.customer_id = c.customer_id
WHERE s.payment_status = 'Paid';

SELECT DISTINCT ticket_status
FROM Support_Tickets;

SELECT
    product_name,
    COUNT(*) AS total_tickets,
    SUM(
        CASE
            WHEN ticket_status = 'Escalated' THEN 1
            ELSE 0
        END
    ) AS escalated_tickets,
    ROUND(
        SUM(
            CASE
                WHEN ticket_status = 'Escalated' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS escalation_percentage
FROM Support_Tickets
GROUP BY product_name
ORDER BY escalation_percentage DESC;

SELECT
    customer_id,
    customer_name,
    DATEDIFF(
        STR_TO_DATE(churn_date, '%d-%m-%Y'),
        STR_TO_DATE(signup_date, '%d-%m-%Y')
    ) AS tenure_days
FROM Customers
WHERE is_churned = 'TRUE'
  AND churn_date IS NOT NULL
  AND signup_date IS NOT NULL
ORDER BY tenure_days;

SELECT
    customer_name,
    signup_date,
    churn_date
FROM Customers
WHERE is_churned = 'TRUE'
  AND signup_date IS NOT NULL
  AND churn_date IS NOT NULL
LIMIT 10;

SELECT
    customer_name,
    signup_date,
    churn_date,
    STR_TO_DATE(signup_date, '%d-%m-%Y') AS converted_signup,
    STR_TO_DATE(churn_date, '%d-%m-%Y') AS converted_churn,
    DATEDIFF(
        STR_TO_DATE(churn_date, '%d-%m-%Y'),
        STR_TO_DATE(signup_date, '%d-%m-%Y')
    ) AS tenure_days
FROM Customers
WHERE is_churned = 'TRUE'
LIMIT 10;

SELECT
    CASE
        WHEN tenure_days <= 30 THEN '0-30 Days'
        WHEN tenure_days <= 90 THEN '31-90 Days'
        WHEN tenure_days <= 180 THEN '91-180 Days'
        ELSE 'Above 180 Days'
    END AS tenure_period,
    COUNT(*) AS churned_customers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM Customers
         WHERE is_churned = 'TRUE'
           AND signup_date IS NOT NULL
           AND churn_date IS NOT NULL),
        2
    ) AS churn_percentage
FROM (
    SELECT
        DATEDIFF(
            STR_TO_DATE(churn_date, '%d-%m-%Y'),
            STR_TO_DATE(signup_date, '%d-%m-%Y')
        ) AS tenure_days
    FROM Customers
    WHERE is_churned = 'TRUE'
      AND signup_date IS NOT NULL
      AND churn_date IS NOT NULL
) AS churn_data
GROUP BY tenure_period
ORDER BY MIN(tenure_days);

SELECT
    customer_id,
    COUNT(*) AS subscription_records,
    SUM(amount) AS total_subscription_amount
FROM Subscriptions
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY subscription_records DESC;

SELECT
    COUNT(*) AS customers_with_multiple_subscriptions,
    SUM(subscription_count) AS total_subscription_records
FROM (
    SELECT
        customer_id,
        COUNT(*) AS subscription_count
    FROM Subscriptions
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS multiple_subscriptions;

SELECT
    p1.customer_id,
    p1.`date`,
    p1.logins,
    ROUND(
        (
            SELECT AVG(p2.logins)
            FROM Product_Usage p2
            WHERE p2.customer_id = p1.customer_id
              AND STR_TO_DATE(p2.`date`, '%d-%m-%Y')
                  BETWEEN DATE_SUB(
                      STR_TO_DATE(p1.`date`, '%d-%m-%Y'),
                      INTERVAL 29 DAY
                  )
                  AND STR_TO_DATE(p1.`date`, '%d-%m-%Y')
        ), 2
    ) AS rolling_30_day_avg_logins
FROM Product_Usage p1
ORDER BY
    p1.customer_id,
    STR_TO_DATE(p1.`date`, '%d-%m-%Y');
    
    SELECT
    st.ticket_type,
    COUNT(DISTINCT st.customer_id) AS total_customers,
    COUNT(DISTINCT
        CASE
            WHEN c.is_churned = 'TRUE'
            THEN st.customer_id
        END
    ) AS churned_customers,
    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN c.is_churned = 'TRUE'
                THEN st.customer_id
            END
        ) * 100.0 /
        NULLIF(COUNT(DISTINCT st.customer_id), 0),
        2
    ) AS churn_percentage
FROM Support_Tickets st
JOIN Customers c
    ON st.customer_id = c.customer_id
GROUP BY st.ticket_type
ORDER BY churn_percentage DESC;

SHOW TABLES;

SHOW DATABASES;

USE Saas;
SHOW TABLES;

SELECT
    plan_type,
    location,
    COUNT(*) AS total_customers,
    SUM(CASE
        WHEN churn_date IS NOT NULL THEN 1
        ELSE 0
    END) AS churned_customers,
    ROUND(
        SUM(CASE
            WHEN churn_date IS NOT NULL THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY plan_type, location
ORDER BY churn_rate DESC;

SELECT
    COUNT(*) AS total_customers,
    SUM(churn_date IS NULL) AS active_customers,
    SUM(churn_date IS NOT NULL) AS churned_customers
FROM customers;

DESCRIBE customers;

SELECT
    is_churned,
    COUNT(*) AS total_customers
FROM customers
GROUP BY is_churned;

SELECT
    plan_type,
    location,
    COUNT(*) AS total_customers,
    SUM(CASE
        WHEN UPPER(TRIM(is_churned)) = 'TRUE' THEN 1
        ELSE 0
    END) AS churned_customers,
    ROUND(
        SUM(CASE
            WHEN UPPER(TRIM(is_churned)) = 'TRUE' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY plan_type, location
ORDER BY churn_rate DESC;

SELECT
    customer_id,
    signup_date,
    churn_date
FROM customers
WHERE UPPER(TRIM(is_churned)) = 'TRUE'
LIMIT 10;

WITH churn_data AS (
    SELECT
        customer_id,
        DATEDIFF(
            STR_TO_DATE(churn_date, '%d-%m-%Y'),
            STR_TO_DATE(signup_date, '%d-%m-%Y')
        ) AS tenure_days
    FROM customers
    WHERE UPPER(TRIM(is_churned)) = 'TRUE'
),
bucket_data AS (
    SELECT
        customer_id,
        tenure_days,
        CASE
            WHEN tenure_days BETWEEN 0 AND 30 THEN '0-30 Days'
            WHEN tenure_days BETWEEN 31 AND 90 THEN '31-90 Days'
            WHEN tenure_days BETWEEN 91 AND 180 THEN '91-180 Days'
            WHEN tenure_days > 180 THEN '180+ Days'
            ELSE 'Invalid Dates'
        END AS churn_window
    FROM churn_data
)
SELECT
    churn_window,
    COUNT(*) AS total_customers,
    ROUND(AVG(tenure_days), 2) AS avg_days
FROM bucket_data
GROUP BY churn_window
ORDER BY CASE churn_window
    WHEN '0-30 Days' THEN 1
    WHEN '31-90 Days' THEN 2
    WHEN '91-180 Days' THEN 3
    WHEN '180+ Days' THEN 4
    ELSE 5
END;

SELECT
    COUNT(*) AS churned_customers,
    ROUND(
        AVG(
            DATEDIFF(
                STR_TO_DATE(churn_date, '%d-%m-%Y'),
                STR_TO_DATE(signup_date, '%d-%m-%Y')
            )
        ), 2
    ) AS overall_avg_churn_days
FROM customers
WHERE UPPER(TRIM(is_churned)) = 'TRUE';

DESCRIBE product_usage;

SELECT
    customer_id,
    date,
    total_minutes,
    logins
FROM product_usage
LIMIT 10;

WITH weekly_usage AS (
    SELECT
        customer_id,
        YEARWEEK(
            STR_TO_DATE(date, '%d-%m-%Y'),
            3
        ) AS usage_week,
        SUM(logins) AS weekly_logins
    FROM product_usage
    GROUP BY
        customer_id,
        YEARWEEK(STR_TO_DATE(date, '%d-%m-%Y'), 3)
),
customer_stats AS (
    SELECT
        customer_id,
        AVG(total_minutes) AS avg_session_time
    FROM product_usage
    GROUP BY customer_id
),
login_stats AS (
    SELECT
        customer_id,
        AVG(weekly_logins) AS avg_weekly_logins
    FROM weekly_usage
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    ROUND(c.avg_session_time, 2) AS avg_session_time,
    ROUND(l.avg_weekly_logins, 2) AS avg_weekly_logins
FROM customer_stats c
JOIN login_stats l
    ON c.customer_id = l.customer_id
WHERE c.avg_session_time > 60
  AND l.avg_weekly_logins > 4
ORDER BY l.avg_weekly_logins DESC;

SELECT
    MAX(total_minutes) AS max_session_time,
    AVG(total_minutes) AS overall_avg_session_time,
    COUNT(DISTINCT customer_id) AS total_customers
FROM product_usage;

SELECT
    COUNT(*) AS customers_above_60
FROM (
    SELECT
        customer_id,
        AVG(total_minutes) AS avg_session_time
    FROM product_usage
    GROUP BY customer_id
    HAVING AVG(total_minutes) > 60
) AS temp;

WITH weekly_usage AS (
    SELECT
        customer_id,
        YEARWEEK(STR_TO_DATE(date, '%d-%m-%Y'), 3) AS usage_week,
        SUM(logins) AS weekly_logins
    FROM product_usage
    GROUP BY
        customer_id,
        YEARWEEK(STR_TO_DATE(date, '%d-%m-%Y'), 3)
),
login_stats AS (
    SELECT
        customer_id,
        AVG(weekly_logins) AS avg_weekly_logins
    FROM weekly_usage
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS customers_above_4_logins
FROM login_stats
WHERE avg_weekly_logins > 4;

WITH weekly_usage AS (
    SELECT
        customer_id,
        YEARWEEK(STR_TO_DATE(date, '%d-%m-%Y'), 3) AS usage_week,
        SUM(logins) AS weekly_logins
    FROM product_usage
    GROUP BY
        customer_id,
        YEARWEEK(STR_TO_DATE(date, '%d-%m-%Y'), 3)
),
customer_stats AS (
    SELECT
        customer_id,
        AVG(total_minutes) AS avg_session_time
    FROM product_usage
    GROUP BY customer_id
),
login_stats AS (
    SELECT
        customer_id,
        AVG(weekly_logins) AS avg_weekly_logins
    FROM weekly_usage
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS power_users
FROM customer_stats c
JOIN login_stats l
    ON c.customer_id = l.customer_id
WHERE c.avg_session_time > 60
  AND l.avg_weekly_logins > 4;
  
  WITH weekly_usage AS (
    SELECT
        customer_id,
        YEARWEEK(STR_TO_DATE(date, '%d-%m-%Y'), 3) AS usage_week,
        SUM(logins) AS weekly_logins
    FROM product_usage
    GROUP BY
        customer_id,
        YEARWEEK(STR_TO_DATE(date, '%d-%m-%Y'), 3)
),
customer_stats AS (
    SELECT
        customer_id,
        AVG(total_minutes) AS avg_session_time
    FROM product_usage
    GROUP BY customer_id
),
login_stats AS (
    SELECT
        customer_id,
        AVG(weekly_logins) AS avg_weekly_logins
    FROM weekly_usage
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    ROUND(c.avg_session_time, 2) AS avg_session_time,
    ROUND(l.avg_weekly_logins, 2) AS avg_weekly_logins
FROM customer_stats c
JOIN login_stats l
    ON c.customer_id = l.customer_id
WHERE c.avg_session_time > 60
ORDER BY l.avg_weekly_logins DESC
LIMIT 10;

SELECT
    customer_id,
    DATE_FORMAT(
        STR_TO_DATE(date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS usage_month,
    SUM(logins) AS monthly_logins
FROM product_usage
GROUP BY
    customer_id,
    DATE_FORMAT(
        STR_TO_DATE(date, '%d-%m-%Y'),
        '%Y-%m'
    )
ORDER BY customer_id, usage_month
LIMIT 15;

WITH monthly_usage AS (
    SELECT
        customer_id,
        DATE_FORMAT(
            STR_TO_DATE(date, '%d-%m-%Y'),
            '%Y-%m-01'
        ) AS usage_month,
        SUM(logins) AS monthly_logins
    FROM product_usage
    GROUP BY
        customer_id,
        DATE_FORMAT(
            STR_TO_DATE(date, '%d-%m-%Y'),
            '%Y-%m-01'
        )
),
login_trend AS (
    SELECT
        customer_id,
        usage_month,
        monthly_logins,
        LAG(usage_month, 1) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev_month,
        LAG(monthly_logins, 1) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev_logins,
        LAG(usage_month, 2) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev2_month,
        LAG(monthly_logins, 2) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev2_logins
    FROM monthly_usage
)
SELECT
    customer_id,
    prev2_month,
    prev2_logins,
    prev_month,
    prev_logins,
    usage_month,
    monthly_logins
FROM login_trend
WHERE prev2_month = DATE_FORMAT(
          DATE_SUB(STR_TO_DATE(usage_month, '%Y-%m-%d'), INTERVAL 2 MONTH),
          '%Y-%m-01'
      )
  AND prev_month = DATE_FORMAT(
          DATE_SUB(STR_TO_DATE(usage_month, '%Y-%m-%d'), INTERVAL 1 MONTH),
          '%Y-%m-01'
      )
  AND prev2_logins > prev_logins
  AND prev_logins > monthly_logins;
  
  WITH monthly_usage AS (
    SELECT
        customer_id,
        DATE_FORMAT(STR_TO_DATE(date, '%d-%m-%Y'), '%Y-%m-01') AS usage_month,
        SUM(logins) AS monthly_logins
    FROM product_usage
    GROUP BY customer_id,
             DATE_FORMAT(STR_TO_DATE(date, '%d-%m-%Y'), '%Y-%m-01')
),
trends AS (
    SELECT *,
        LAG(usage_month, 1) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev_month,
        LAG(monthly_logins, 1) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev_logins,
        LAG(usage_month, 2) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev2_month,
        LAG(monthly_logins, 2) OVER (
            PARTITION BY customer_id ORDER BY usage_month
        ) AS prev2_logins
    FROM monthly_usage
)
SELECT COUNT(DISTINCT customer_id) AS total_at_risk_users
FROM trends
WHERE prev2_month = DATE_FORMAT(
          DATE_SUB(STR_TO_DATE(usage_month, '%Y-%m-%d'), INTERVAL 2 MONTH),
          '%Y-%m-01'
      )
  AND prev_month = DATE_FORMAT(
          DATE_SUB(STR_TO_DATE(usage_month, '%Y-%m-%d'), INTERVAL 1 MONTH),
          '%Y-%m-01'
      )
  AND prev2_logins > prev_logins
  AND prev_logins > monthly_logins;
  
  DESCRIBE customers;
  
  SELECT
    customer_id,
    COUNT(*) AS total_records,
    ROUND(AVG(total_minutes), 2) AS avg_usage_minutes,
    SUM(logins) AS total_logins,
    SUM(features_used) AS total_features_used
FROM product_usage
GROUP BY customer_id
LIMIT 10;

WITH usage_summary AS (
    SELECT
        customer_id,
        AVG(total_minutes) AS avg_usage_minutes,
        SUM(logins) AS total_logins,
        SUM(features_used) AS total_features
    FROM product_usage
    GROUP BY customer_id
),
customer_analysis AS (
    SELECT
        c.customer_id,
        c.is_churned,
        u.avg_usage_minutes,
        CASE
            WHEN u.avg_usage_minutes >= 40 THEN 'High Usage'
            ELSE 'Low Usage'
        END AS usage_category
    FROM customers c
    JOIN usage_summary u
        ON c.customer_id = u.customer_id
)
SELECT
    usage_category,
    COUNT(*) AS total_customers,
    SUM(
        CASE WHEN UPPER(TRIM(is_churned)) = 'TRUE'
        THEN 1 ELSE 0 END
    ) AS churned_customers,
    ROUND(
        SUM(
            CASE WHEN UPPER(TRIM(is_churned)) = 'TRUE'
            THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customer_analysis
GROUP BY usage_category;

SELECT
    UPPER(TRIM(c.is_churned)) AS churn_status,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    ROUND(AVG(u.avg_usage), 2) AS avg_usage_minutes,
    ROUND(AVG(u.total_logins), 2) AS avg_total_logins,
    ROUND(AVG(u.total_features), 2) AS avg_features_used
FROM customers c
JOIN (
    SELECT
        customer_id,
        AVG(total_minutes) AS avg_usage,
        SUM(logins) AS total_logins,
        SUM(features_used) AS total_features
    FROM product_usage
    GROUP BY customer_id
) u
    ON c.customer_id = u.customer_id
GROUP BY UPPER(TRIM(c.is_churned));

SELECT
    CASE
        WHEN avg_usage < 20 THEN 'Below 20 Minutes'
        WHEN avg_usage BETWEEN 20 AND 40 THEN '20-40 Minutes'
        ELSE 'Above 40 Minutes'
    END AS usage_band,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN is_churned = 'TRUE' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(
        SUM(CASE WHEN is_churned = 'TRUE' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS churn_rate
FROM (
    SELECT
        c.customer_id,
        UPPER(TRIM(c.is_churned)) AS is_churned,
        AVG(u.total_minutes) AS avg_usage
    FROM customers c
    JOIN product_usage u
        ON c.customer_id = u.customer_id
    GROUP BY c.customer_id, c.is_churned
) AS customer_usage
GROUP BY usage_band
ORDER BY
    CASE usage_band
        WHEN 'Below 20 Minutes' THEN 1
        WHEN '20-40 Minutes' THEN 2
        ELSE 3
    END;
    
    SELECT
    plan_type,
    COUNT(*) AS total_customers,
    SUM(total_amount_paid) AS total_revenue
FROM customers
GROUP BY plan_type
ORDER BY total_revenue DESC;

SELECT
    plan_type,
    ROUND(SUM(total_amount_paid), 2) AS total_revenue,
    ROUND(
        SUM(total_amount_paid) * 100.0 /
        (SELECT SUM(total_amount_paid) FROM customers),
        2
    ) AS revenue_contribution_pct
FROM customers
GROUP BY plan_type
ORDER BY total_revenue DESC;

SELECT
    plan_type,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_amount_paid), 2) AS total_revenue,
    ROUND(AVG(total_amount_paid), 2) AS avg_revenue_per_customer
FROM customers
GROUP BY plan_type
ORDER BY avg_revenue_per_customer DESC;

DESCRIBE subscriptions;

SELECT
    payment_status,
    COUNT(*) AS total_records
FROM subscriptions
GROUP BY payment_status
ORDER BY total_records DESC;

SELECT
    s.payment_status,
    COUNT(DISTINCT s.customer_id) AS total_customers,
    COUNT(DISTINCT CASE
        WHEN UPPER(TRIM(c.is_churned)) = 'TRUE'
        THEN s.customer_id
    END) AS churned_customers,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN UPPER(TRIM(c.is_churned)) = 'TRUE'
            THEN s.customer_id
        END) * 100.0 /
        COUNT(DISTINCT s.customer_id),
        2
    ) AS churn_rate
FROM subscriptions s
JOIN customers c
    ON s.customer_id = c.customer_id
GROUP BY s.payment_status
ORDER BY churn_rate DESC;

SELECT
    s.payment_status,
    COUNT(DISTINCT s.customer_id) AS total_customers,
    ROUND(AVG(s.amount), 2) AS avg_subscription_amount,
    ROUND(SUM(s.amount), 2) AS total_subscription_amount
FROM subscriptions s
GROUP BY s.payment_status
ORDER BY avg_subscription_amount DESC;

DESCRIBE support_tickets;

SELECT
    product_name,
    COUNT(*) AS total_tickets,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(AVG(resolution_time_hrs), 2) AS avg_resolution_hours
FROM support_tickets
GROUP BY product_name
ORDER BY total_tickets DESC;

SELECT
    product_name,
    ticket_status,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY product_name, ticket_status
ORDER BY product_name, total_tickets DESC;

SELECT
    product_name,
    COUNT(*) AS total_tickets,
    SUM(
        CASE
            WHEN UPPER(TRIM(ticket_status)) = 'ESCALATED'
            THEN 1 ELSE 0
        END
    ) AS escalated_tickets,
    ROUND(
        SUM(
            CASE
                WHEN UPPER(TRIM(ticket_status)) = 'ESCALATED'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS escalation_rate
FROM support_tickets
GROUP BY product_name
ORDER BY escalation_rate DESC;

SELECT
    Customer_Risk_Flag,
    COUNT(*) AS total_customers,
    SUM(
        CASE
            WHEN UPPER(TRIM(is_churned)) = 'TRUE'
            THEN 1 ELSE 0
        END
    ) AS churned_customers,
    ROUND(
        SUM(
            CASE
                WHEN UPPER(TRIM(is_churned)) = 'TRUE'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY Customer_Risk_Flag
ORDER BY churn_rate DESC;

SELECT
    Customer_Segment,
    COUNT(*) AS total_customers,
    SUM(
        CASE
            WHEN UPPER(TRIM(is_churned)) = 'TRUE'
            THEN 1 ELSE 0
        END
    ) AS churned_customers,
    ROUND(
        SUM(
            CASE
                WHEN UPPER(TRIM(is_churned)) = 'TRUE'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY Customer_Segment
ORDER BY churn_rate DESC;

SELECT
    Customer_Status,
    COUNT(*) AS total_customers,
    SUM(
        CASE
            WHEN UPPER(TRIM(is_churned)) = 'TRUE'
            THEN 1 ELSE 0
        END
    ) AS churned_customers,
    ROUND(
        SUM(
            CASE
                WHEN UPPER(TRIM(is_churned)) = 'TRUE'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY Customer_Status
ORDER BY churn_rate DESC;

WITH customer_usage AS (
    SELECT
        customer_id,
        AVG(total_minutes) AS avg_usage
    FROM product_usage
    GROUP BY customer_id
),
customer_analysis AS (
    SELECT
        c.customer_id,
        c.is_churned,
        COALESCE(u.avg_usage, 0) AS avg_usage,
        COALESCE(c.Total_Support_Tickets, 0) AS support_tickets
    FROM customers c
    LEFT JOIN customer_usage u
        ON c.customer_id = u.customer_id
)
SELECT
    CASE
        WHEN avg_usage < 20 AND support_tickets >= 3
            THEN 'Low Usage - High Support'
        WHEN avg_usage < 20
            THEN 'Low Usage'
        WHEN support_tickets >= 3
            THEN 'High Support'
        ELSE 'Normal'
    END AS risk_signal,
    COUNT(*) AS total_customers,
    SUM(
        CASE WHEN UPPER(TRIM(is_churned)) = 'TRUE'
        THEN 1 ELSE 0 END
    ) AS churned_customers,
    ROUND(
        SUM(
            CASE WHEN UPPER(TRIM(is_churned)) = 'TRUE'
            THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customer_analysis
GROUP BY risk_signal
ORDER BY churn_rate DESC;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(start_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS signup_month,
    COUNT(DISTINCT customer_id) AS new_customers
FROM subscriptions
GROUP BY signup_month
ORDER BY signup_month;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(start_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS signup_month,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(
        DISTINCT CASE
            WHEN UPPER(TRIM(is_churned)) = 'FALSE'
            THEN customer_id
        END
    ) AS retained_customers,
    COUNT(
        DISTINCT CASE
            WHEN UPPER(TRIM(is_churned)) = 'TRUE'
            THEN customer_id
        END
    ) AS churned_customers
FROM subscriptions
JOIN customers USING (customer_id)
GROUP BY signup_month
ORDER BY signup_month;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(s.start_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS signup_month,
    COUNT(DISTINCT s.customer_id) AS total_customers,
    COUNT(
        DISTINCT CASE
            WHEN UPPER(TRIM(c.is_churned)) = 'FALSE'
            THEN s.customer_id
        END
    ) AS retained_customers,
    ROUND(
        COUNT(
            DISTINCT CASE
                WHEN UPPER(TRIM(c.is_churned)) = 'FALSE'
                THEN s.customer_id
            END
        ) * 100.0 / COUNT(DISTINCT s.customer_id),
        2
    ) AS retention_rate
FROM subscriptions s
JOIN customers c
    ON s.customer_id = c.customer_id
GROUP BY signup_month
ORDER BY signup_month;

SELECT
    YEAR(STR_TO_DATE(s.start_date, '%d-%m-%Y')) AS signup_year,
    COUNT(DISTINCT s.customer_id) AS total_customers,
    COUNT(
        DISTINCT CASE
            WHEN UPPER(TRIM(c.is_churned)) = 'FALSE'
            THEN s.customer_id
        END
    ) AS retained_customers,
    COUNT(
        DISTINCT CASE
            WHEN UPPER(TRIM(c.is_churned)) = 'TRUE'
            THEN s.customer_id
        END
    ) AS churned_customers,
    ROUND(
        COUNT(
            DISTINCT CASE
                WHEN UPPER(TRIM(c.is_churned)) = 'FALSE'
                THEN s.customer_id
            END
        ) * 100.0 / COUNT(DISTINCT s.customer_id),
        2
    ) AS retention_rate
FROM subscriptions s
JOIN customers c
    ON s.customer_id = c.customer_id
GROUP BY signup_year
ORDER BY signup_year;

SELECT
    COUNT(*) AS total_customers,
    SUM(
        CASE
            WHEN UPPER(TRIM(is_churned)) = 'FALSE'
            THEN 1 ELSE 0
        END
    ) AS retained_customers,
    SUM(
        CASE
            WHEN UPPER(TRIM(is_churned)) = 'TRUE'
            THEN 1 ELSE 0
        END
    ) AS churned_customers,
    ROUND(
        SUM(
            CASE
                WHEN UPPER(TRIM(is_churned)) = 'FALSE'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS overall_retention_rate
FROM customers;

SELECT
    product_name,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(AVG(total_minutes), 2) AS avg_usage_minutes,
    ROUND(AVG(logins), 2) AS avg_logins,
    ROUND(AVG(features_used), 2) AS avg_features,
    SUM(issues_reported) AS total_issues
FROM product_usage
GROUP BY product_name
ORDER BY total_issues DESC;

SELECT
    p.product_name,
    COUNT(DISTINCT p.customer_id) AS total_customers,
    COUNT(
        DISTINCT CASE
            WHEN UPPER(TRIM(c.is_churned)) = 'TRUE'
            THEN p.customer_id
        END
    ) AS churned_customers,
    ROUND(
        COUNT(
            DISTINCT CASE
                WHEN UPPER(TRIM(c.is_churned)) = 'TRUE'
                THEN p.customer_id
            END
        ) * 100.0 / COUNT(DISTINCT p.customer_id),
        2
    ) AS churn_rate
FROM product_usage p
JOIN customers c
    ON p.customer_id = c.customer_id
GROUP BY p.product_name
ORDER BY churn_rate DESC;

SELECT
    product_name,
    COUNT(*) AS total_tickets,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(AVG(resolution_time_hrs), 2) AS avg_resolution_hours,
    SUM(
        CASE
            WHEN LOWER(TRIM(ticket_status)) = 'escalated'
            THEN 1 ELSE 0
        END
    ) AS escalated_tickets
FROM support_tickets
GROUP BY product_name
ORDER BY total_tickets DESC;