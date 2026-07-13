USE AmexAnalyticsV2;
GO

BULK INSERT customers
FROM 'C:\AmexData\customers_cleaned.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

BULK INSERT accounts
FROM 'C:\AmexData\accounts_cleaned.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

BULK INSERT transactions
FROM 'C:\AmexData\transactions_cleaned.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

BULK INSERT payments
FROM 'C:\AmexData\payments_cleaned.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);



    SELECT 'customers' AS table_name, COUNT(*) AS row_count
    FROM customers
UNION ALL
    SELECT 'accounts', COUNT(*)
    FROM accounts
UNION ALL
    SELECT 'transactions', COUNT(*)
    FROM transactions
UNION ALL
    SELECT 'payments', COUNT(*)
    FROM payments;