SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [stage].[CreateTables]
AS
BEGIN
    SET NOCOUNT ON
    DROP TABLE IF EXISTS [stage].[Company]
    DROP TABLE IF EXISTS [stage].[Individual]
    DROP TABLE IF EXISTS [stage].[Investor Points]
    DROP TABLE IF EXISTS [stage].[Transactions]

    CREATE TABLE [stage].[Company] (
        [Company Guid] UNIQUEIDENTIFIER NOT NULL,
        [Company Name] NVARCHAR(255) NOT NULL,
        [Industry]     NVARCHAR(255) NULL
    )
    CREATE TABLE [stage].[Individual] (
        [Individual Guid] UNIQUEIDENTIFIER NOT NULL,
        [Individual Name] NVARCHAR(255) NOT NULL
    )

    CREATE TABLE [stage].[Transactions] (
        [StagingRowID] BIGINT IDENTITY(1,1) NOT NULL
            PRIMARY KEY,
        [Transactions Guid]  UNIQUEIDENTIFIER NOT NULL,
        [Company Guid]       UNIQUEIDENTIFIER NOT NULL,
        [Transaction Type]   NVARCHAR(50) NOT NULL,
        [Transaction Status] NVARCHAR(50) NOT NULL,
        [Amount]             DECIMAL(19,2) NOT NULL,
        [Date]               DATE NOT NULL
    )

    CREATE TABLE [stage].[Investor Points] (
        [Date]            DATE NOT NULL,
        [Individual Guid] UNIQUEIDENTIFIER NOT NULL,
        [Investor Name]   NVARCHAR(255) NOT NULL,
        [Allocation]      DECIMAL(20,15) NOT NULL
    )

END
GO

