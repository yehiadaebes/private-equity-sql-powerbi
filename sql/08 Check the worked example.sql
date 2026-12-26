SELECT
    CompanyName,
    IndividualName,
    TransactionDate,
    TransactionType,
    TransactionAmount,
    InvestorPoints,
    TotalPoints,
    AllocatedCosts,
    AllocatedProceeds

FROM [stage].[vFactAllocation]

WHERE IndividualName = 'Individual 1'
AND TransactionGuid IN
(
    'CC64866C-3D5F-9DF0-778D-378A55284D40',
    'C881EEF5-69D0-70ED-1455-FD08B36D0E52'
)
ORDER BY TransactionDate