# Private equity allocations with SQL and Power BI

Splits a private equity fund's costs and proceeds between its investors, then shows the results in a Power BI dashboard. Each investor's share depends on how many points they held **on the date of each transaction**.

![Individual overview page of the dashboard](docs/images/individual_overview.png)

## The problem

A fictional private equity firm buys into companies (**costs**) and later receives money back (**proceeds**). Investors hold points in the fund, which should total 1,000. When new investors join, everyone's points change.

The firm wants to see total proceeds, costs and profit, and how profit builds up over time. It needs this for the whole portfolio and for each investor.

*This was a technical case study. The client is fictional and the data is a sample.*

## The result

| Company | Proceeds | Costs | Profit |
| --- | ---: | ---: | ---: |
| Company 4 | 10,248.79 | -66.31 | 10,182.48 |
| Company 5 | 11,361.30 | -4,681.57 | 6,679.73 |
| Company 2 | 4,470.33 | -2,537.67 | 1,932.66 |
| Company 3 | 4,580.47 | -10,108.03 | -5,527.56 |
| Company 1 | 7,496.66 | -16,039.59 | -8,542.93 |
| **Total** | **38,157.55** | **-33,433.17** | **4,724.38** |

The 18 posted transactions became 500 allocation rows, one per investor per transaction. Every transaction's shares add back up to the original amount, to within 0.01.

## How it works

```mermaid
flowchart LR
    A[Excel file] --> B[Staging tables]
    B --> C[vInvestorBalances<br>points held on each date]
    C --> D[vFactAllocation<br>each investor's share]
    D --> E[Checks]
    D --> F[Power BI dashboard]
```

The model is a **star schema**: one fact table joined to Company, Individual and Calendar.

![Star schema in Power BI](docs/images/power_bi_model.png)

## Problems found in the data

| Problem | What I did |
| --- | --- |
| The same industry was written as "Tech" and "Technology" | Grouped them as "Technology" |
| Two investors were both called "Individual 2" | Renamed one to "Individual 22", based on the numbering |
| Two different transactions share one ID | Kept both, because the company, date, type and amount differ |
| Points total 1,000.008 after new investors join, not 1,000 | Divided by the actual total, so the shares still add up |
| Two transactions are still pending | Left them out of the allocation |

These are assumptions a real client would need to confirm. [Approach and findings](docs/approach-and-findings.md) explains each one, along with the limits of the prototype.

## Run it yourself

You need a SQL Server or Azure SQL database, and Power BI Desktop to open the dashboard.

1. Create an empty database and run `sql/00 Create schema.sql`.
2. Run `sql/01 Create tables.sql`, then run `EXEC [stage].[CreateTables]`.
3. Run scripts `02` to `08` in order. The five queries in `07` should return no rows.
4. Open `powerbi/Dashboard.pbix`. It shows the saved data straight away, with no database needed.
5. To refresh it from your own database, open **Transform data > Data source settings > Change source**, and enter your server and database names.

> Script `01` deletes and rebuilds the staging tables, so only run it on a test database.

## What's here

| Folder | Contents |
| --- | --- |
| `sql/` | Scripts numbered in the order they run |
| `powerbi/` | The dashboard, and its [measures as text](powerbi/measures.dax) |
| `data/` | The original Excel file, and my improved version with formulas that write the SQL |
| `docs/` | [Approach and findings](docs/approach-and-findings.md) and the [file load process design](docs/file-load-process-design.md), readable on GitHub |
| `documents/` | The same two write-ups as Word files |

Code is under the [MIT License](LICENSE). The sample data and brief were supplied for the case study.
