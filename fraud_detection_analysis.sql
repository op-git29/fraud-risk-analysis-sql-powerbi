USE frauddetection;
SHOW Tables;

DESCRIBE bank_transactions_data;

ALTER TABLE bank_transactions_data
MODIFY TransactionDate DATETIME;

SELECT TransactionDate FROM bank_transactions_data;

SELECT COUNT(*) AS total_transactions FROM bank_transactions_data;
SELECT distinct COUNT(*) AS total_transactions FROM bank_transactions_data;

SELECT TransactionType , COUNT(*) AS No_of_Transactions
FROM bank_transactions_data
group by TransactionType;

SELECT AVG(TransactionAmount) AS avg_amount,
       MIN(TransactionAmount) AS min_amount,
       MAX(TransactionAmount) AS max_amount
FROM bank_transactions_data;

SELECT AVG(AccountBalance) AS avg_balance,
       MIN(AccountBalance) AS min_balance,
       MAX(AccountBalance) AS max_balance
FROM bank_transactions_data;

SELECT TransactionID, AccountID, TransactionAmount, TransactionDate
FROM bank_transactions_data
ORDER BY TransactionAmount DESC
LIMIT 10;

SELECT TransactionID, AccountID, LoginAttempts, TransactionDate
FROM bank_transactions_data
WHERE LoginAttempts >= 3;

SELECT `IP Address`, COUNT(DISTINCT AccountID) AS num_accounts
FROM bank_transactions_data
GROUP BY `IP Address`
HAVING num_accounts > 3;

SELECT TransactionID, AccountID, TransactionDate, PreviousTransactionDate,
       TIMESTAMPDIFF(MINUTE, PreviousTransactionDate, TransactionDate) AS minutes_diff
FROM bank_transactions_data
WHERE TIMESTAMPDIFF(MINUTE, PreviousTransactionDate, TransactionDate) < 10;

SELECT t.TransactionID,
       t.AccountID,
       t.TransactionAmount,
       t.LoginAttempts,
       TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) AS minutes_diff,
       t.`IP Address`,
       ip_stats.accounts_on_same_ip
FROM bank_transactions_data t
JOIN (
    SELECT `IP Address`, COUNT(DISTINCT AccountID) AS accounts_on_same_ip
    FROM bank_transactions_data
    GROUP BY `IP Address`
) AS ip_stats
ON t.`IP Address` = ip_stats.`IP Address`
WHERE t.TransactionAmount > 500            
   OR t.LoginAttempts >= 3  
   OR TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) < 10
   OR ip_stats.accounts_on_same_ip > 3;
   
WITH ip_stats AS (
    SELECT `IP Address`, COUNT(DISTINCT AccountID) AS accounts_on_same_ip
    FROM bank_transactions_data
    GROUP BY `IP Address`
)
SELECT t.TransactionID,
       t.AccountID,
       t.TransactionAmount,
       t.LoginAttempts,
       t.`IP Address`,
       TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) AS minutes_diff,
       ip_stats.accounts_on_same_ip,
       -- Fraud risk score
       (CASE WHEN t.TransactionAmount > 500 THEN 1 ELSE 0 END +
        CASE WHEN t.LoginAttempts >= 3 THEN 1 ELSE 0 END +
        CASE WHEN TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) < 10 THEN 1 ELSE 0 END +
        CASE WHEN ip_stats.accounts_on_same_ip > 3 THEN 1 ELSE 0 END) AS fraud_risk_score,
       -- Risk level
       CASE 
           WHEN (CASE WHEN t.TransactionAmount > 500 THEN 1 ELSE 0 END +
                 CASE WHEN t.LoginAttempts >= 3 THEN 1 ELSE 0 END +
                 CASE WHEN TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) < 10 THEN 1 ELSE 0 END +
                 CASE WHEN ip_stats.accounts_on_same_ip > 3 THEN 1 ELSE 0 END) >= 3 THEN 'High'
           WHEN (CASE WHEN t.TransactionAmount > 500 THEN 1 ELSE 0 END +
                 CASE WHEN t.LoginAttempts >= 3 THEN 1 ELSE 0 END +
                 CASE WHEN TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) < 10 THEN 1 ELSE 0 END +
                 CASE WHEN ip_stats.accounts_on_same_ip > 3 THEN 1 ELSE 0 END) = 2 THEN 'Medium'
           ELSE 'Low'
       END AS fraud_risk_level
FROM bank_transactions_data t
JOIN ip_stats ON t.`IP Address` = ip_stats.`IP Address`
ORDER BY fraud_risk_score DESC;

DROP TABLE IF EXISTS fraud_analysis;

CREATE TABLE fraud_analysis AS
WITH ip_counts AS (
    SELECT `IP Address`, COUNT(DISTINCT AccountID) AS accounts_on_same_ip
    FROM bank_transactions_data
    GROUP BY `IP Address`
)
SELECT t.*,
       ip.accounts_on_same_ip,
       -- Fraud score
       ( (CASE WHEN t.TransactionAmount > 500 THEN 1 ELSE 0 END) +
         (CASE WHEN t.LoginAttempts >= 3 THEN 1 ELSE 0 END) +
         (CASE WHEN TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) < 10 THEN 1 ELSE 0 END) +
         (CASE WHEN ip.accounts_on_same_ip > 3 THEN 1 ELSE 0 END)
       ) AS fraud_risk_score,
       -- Risk level
       CASE 
           WHEN ( (CASE WHEN t.TransactionAmount > 500 THEN 1 ELSE 0 END) +
                  (CASE WHEN t.LoginAttempts >= 3 THEN 1 ELSE 0 END) +
                  (CASE WHEN TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) < 10 THEN 1 ELSE 0 END) +
                  (CASE WHEN ip.accounts_on_same_ip > 3 THEN 1 ELSE 0 END)
                ) >= 3 THEN 'High'
           WHEN ( (CASE WHEN t.TransactionAmount > 500 THEN 1 ELSE 0 END) +
                  (CASE WHEN t.LoginAttempts >= 3 THEN 1 ELSE 0 END) +
                  (CASE WHEN TIMESTAMPDIFF(MINUTE, t.PreviousTransactionDate, t.TransactionDate) < 10 THEN 1 ELSE 0 END) +
                  (CASE WHEN ip.accounts_on_same_ip > 3 THEN 1 ELSE 0 END)
                ) = 2 THEN 'Medium'
           ELSE 'Low'
       END AS fraud_risk_level
FROM bank_transactions_data t
JOIN ip_counts ip ON t.`IP Address` = ip.`IP Address`;

SELECT * FROM fraud_analysis
WHERE fraud_risk_level = 'High'
ORDER BY fraud_risk_score DESC;

SELECT CustomerOccupation, COUNT(*) AS high_risk_count
FROM fraud_analysis
WHERE fraud_risk_level = 'High'
GROUP BY CustomerOccupation
ORDER BY high_risk_count DESC;

SELECT `IP Address`, COUNT(*) AS high_risk_count
FROM fraud_analysis
WHERE fraud_risk_level = 'High'
GROUP BY `IP Address`
ORDER BY high_risk_count DESC;