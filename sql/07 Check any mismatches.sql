-- check if any entries are null
SELECT * FROM [stage].[vFactAllocation]
WHERE CompanyName IS NULL
OR IndividualName IS NULL

-- check duplicates
SELECT
    [Transactions Guid],
    [Company Guid],
    [Date],
    [Transaction Type],
    [Amount],
    COUNT(*)
FROM [stage].[Transactions]
WHERE UPPER(LTRIM(RTRIM([Transaction Status]))) = 'POSTED'
GROUP BY
    [Transactions Guid],
    [Company Guid],
    [Date],
    [Transaction Type],
    [Amount]
HAVING COUNT(*) > 1

-- check investor points are not negative
SELECT * FROM [stage].[vInvestorBalances]
WHERE InvestorPoints < 0

-- Check tolerance because our total is not exactly 1000
SELECT
    TransactionGuid,
    CompanyGuid,
    TransactionDate,
    TransactionType,
    TransactionAmount,
    MAX(TotalPoints) AS TotalPoints
FROM [stage].[vFactAllocation]
GROUP BY
    TransactionGuid,
    CompanyGuid,
    TransactionDate,
    TransactionType,
    TransactionAmount
HAVING ABS(MAX(TotalPoints) - 1000.0) > 0.05

-- check that all posted transaction has investor rows 
-- and allocations add back to original
SELECT
    t.[Transactions Guid],
    t.[Company Guid],
    t.[Date],
    t.[Transaction Type],
    t.[Amount] AS OriginalAmount,
    COUNT(f.IndividualGuid) AS InvestorRows,
    SUM (f.AllocatedProceeds - f.AllocatedCosts) AS AllocatedAmount
FROM [stage].[Transactions] AS t
LEFT JOIN [stage].[vFactAllocation] AS f
    ON  f.TransactionGuid = t.[Transactions Guid]
    AND f.CompanyGuid = t.[Company Guid]
    AND f.TransactionDate = t.[Date]
    AND f.TransactionType = t.[Transaction Type]
    AND f.TransactionAmount = t.[Amount]
WHERE UPPER(LTRIM(RTRIM(t.[Transaction Status]))) = 'POSTED'
GROUP BY
    t.[Transactions Guid],
    t.[Company Guid],
    t.[Date],
    t.[Transaction Type],
    t.[Amount]
HAVING COUNT(f.IndividualGuid) = 0
OR ABS(t.[Amount] - SUM(f.AllocatedProceeds - f.AllocatedCosts)) > 0.01
