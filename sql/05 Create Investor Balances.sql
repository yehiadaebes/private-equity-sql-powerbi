CREATE OR ALTER VIEW [stage].[vInvestorBalances]
AS
-- table assumptions
WITH InvestorBalances AS
(
    SELECT
        t.[Transactions Guid] AS TransactionGuid,
        t.[Company Guid] AS CompanyGuid,
        t.[Date] AS TransactionDate,
        t.[Transaction Type] AS TransactionType,
        t.[Amount] AS TransactionAmount,
        p.[Individual Guid] AS IndividualGuid,
        CAST(
            SUM(p.[Allocation])
            AS DECIMAL(18,8)
        ) AS InvestorPoints
    FROM [stage].[Transactions] AS t
    INNER JOIN [stage].[Investor Points] AS p
        ON p.[Date] <= t.[Date]
    WHERE UPPER(LTRIM(RTRIM(t.[Transaction Status]))) = 'POSTED'
    GROUP BY
        t.[Transactions Guid],
        t.[Company Guid],
        t.[Date],
        t.[Transaction Type],
        t.[Amount],
        p.[Individual Guid]
)
-- build view
SELECT
    c.[Company Name] AS CompanyName,
    i.[Individual Name] AS IndividualName,
    b.TransactionDate,
    b.TransactionType,
    b.TransactionAmount,
    b.InvestorPoints,
    b.TransactionGuid,
    b.CompanyGuid,
    b.IndividualGuid
FROM InvestorBalances AS b
LEFT JOIN [stage].[Company] AS c
    ON c.[Company Guid] = b.CompanyGuid
LEFT JOIN [stage].[Individual] AS i
    ON i.[Individual Guid] = b.IndividualGuid;
GO

-- now select view
SELECT * FROM [stage].[vInvestorBalances]
ORDER BY
    TransactionDate,
    TransactionGuid,
    CompanyName,
    TRY_CONVERT(INT, REPLACE(IndividualName, 'Individual ', ''))