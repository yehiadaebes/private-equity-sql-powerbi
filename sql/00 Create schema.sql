-- Run this first on an empty database. The other scripts expect a schema called stage
IF SCHEMA_ID('stage') IS NULL
    EXEC('CREATE SCHEMA [stage]')
GO
