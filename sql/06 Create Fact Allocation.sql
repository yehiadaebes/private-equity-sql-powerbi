CREATE OR ALTER VIEW [stage].[vFactAllocation]
AS
-- table assumptions
WITH PositiveBalances AS (
    SELECT
        CompanyName,
        IndividualName,
        TransactionDate,
        TransactionType,
        TransactionAmount,
        InvestorPoints,
        TransactionGuid,
        CompanyGuid,
        IndividualGuid
    FROM [stage].[vInvestorBalances]
    WHERE InvestorPoints > 0
),
BalancesWithTotals AS (
    SELECT *,
        SUM(InvestorPoints) OVER (
            PARTITION BY
                TransactionGuid,
                CompanyGuid,
                TransactionDate,
                TransactionType,
                TransactionAmount
        ) AS TotalPoints

    FROM PositiveBalances
),
Allocated AS (
    SELECT
        *,
        CAST(
            TransactionAmount *
            CAST(
                InvestorPoints /
                NULLIF(
                    CAST(TotalPoints AS DECIMAL(18,8)),
                    0
                )
                AS DECIMAL(18,10)
            )
            AS DECIMAL(19,6)
        ) AS AllocatedAmount
    FROM BalancesWithTotals
)
-- build the table
SELECT
    CompanyName,
    IndividualName,
    TransactionDate,
    TransactionType,
    TransactionAmount,
    InvestorPoints,
    TotalPoints,
    CASE
        WHEN UPPER(LTRIM(RTRIM(TransactionType))) = 'PROCEEDS'
            THEN AllocatedAmount
        ELSE CAST(0 AS DECIMAL(19,6))
    END AS AllocatedProceeds,
    CASE
        WHEN UPPER(LTRIM(RTRIM(TransactionType))) = 'COSTS'
            THEN -AllocatedAmount
        ELSE CAST(0 AS DECIMAL(19,6))
    END AS AllocatedCosts,
    CASE
        WHEN UPPER(LTRIM(RTRIM(TransactionType))) = 'PROCEEDS'
            THEN AllocatedAmount
        WHEN UPPER(LTRIM(RTRIM(TransactionType))) = 'COSTS'
            THEN -AllocatedAmount
    END AS AllocatedProfit,
    TransactionGuid,
    CompanyGuid,
    IndividualGuid
FROM Allocated
GO

-- now select view to check
SELECT * FROM [stage].[vFactAllocation]
ORDER BY
    TransactionDate,
    TransactionGuid,
    CompanyName,
    TRY_CONVERT(INT, REPLACE(IndividualName, 'Individual ', '')) -- correct order