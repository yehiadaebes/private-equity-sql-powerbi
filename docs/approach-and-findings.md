# Approach and findings

*The same text as `documents/Document and Presentation.docx`, so it can be read on GitHub.*

This document explains how I understood the source data, prepared and modelled it in SQL, tested the allocations, and built the Power BI report. It also records the assumptions, issues and improvements identified during the prototype.

## Understanding the Data

In summary, the data shows transactions for companies, with amounts divided among investors according to the points they hold on the transaction date.

I first reviewed the supplied Excel data. It contains four data tabs—Company, Individual, Transactions and Investor Points—and two worked example tabs, Example Allocation and Example Allocation 2.

We first look at the company, individual and transaction tabs, each of which includes a GUID intended to identify entries. GUIDs are intended to identify records and will be used for joins where appropriate. However, their uniqueness must be checked because the transaction data contains a duplicate GUID. In the real world, companies or individuals can share the same name, and names may be entered inconsistently. GUIDs are used to distinguish records, subject to checking that they are unique and consistent.

### Company

In the Company tab, we see that there are three industry labels listed, but these represent only two groups, because Tech and Technology should be the same. Therefore for Company 1 and Company 5, with the GUIDs below, “Tech” was replaced with “Technology” to ensure continuity.

C5F0B684-A755-007E-1FC8-75DF249F936E

2DC3E16B-725B-7DBC-8A4E-350DCB4644C4

### Individual

In the Individual tab, since in this case study the individuals are numbered, we should expect them all to be unique. However, one record appears to be labelled Individual 2 instead of Individual 22. Therefore I have edited it for the Guid below. This is an assumption based on the sample and should be confirmed with the client.

5C4CB929-19C0-0390-9980-20C10EB07D5A

### Transactions

The Transactions tab contains transactions against companies. To use an example to understand the data better, we have the first posted cost transaction with amount 7382.64 which was made on 31/01/2015. From the Company Guid we know this is company 1. To find out how much of that amount belongs to an investor, we should look at their points for that specific date.

The brief requires allocations for posted transactions only. I moved the two pending transactions lower down the Excel sheet and loaded only the posted transactions into my prototype table.

The supplied amounts are positive. I will treat costs as negative in reporting and validate the sign convention for future files. The supplied amounts were left positive in my edited Excel file. The expected sign of future source amounts would need to be confirmed with the client.

We can see that there is actually a duplicate Transactions Guid, that being written below. A duplicate check in Excel identified one duplicated GUID. I retained both records because the amount, transaction type and date differ, but we must be aware of this when ingesting and analysing the data.

CAC705BC-9141-85EA-7612-967420AE52E0

If changes are needed after loading, the Excel file can be corrected and reloaded, or the data can be updated in SQL. For production, corrections should follow an agreed, auditable process rather than undocumented edits.

### Investor Points

The table and supplied Excel formulae show how many points each individual holds in the investment. The investment contains a total of 1000 points. In the first table (rows 1-27), we can see how much each individual holds out of the 1000 points. For example Individual 1 holds 74.66 out of the total 1000, equalling 7.466% of the entire investment. Cell G2 shows the amount of the first transaction being 7382.64, with cell H2 calculating how much belongs to Individual 1 – that being 7382.64 \* 7.466% = 551.19

The Excel data gave us 30 different individuals to identify, and the first table shows only the first 25 investors, effective from 31<sup>st</sup> December 2014. I also used the assumed name “Individual 22” instead of “Individual 2” in this tab. We can see that all their values add up to 1000, which can be done by highlighting all the values, to which the bottom of the Excel window shows a sum of 1000.

The second table (rows 28-59) now includes all 30 individuals and begins on the 15<sup>th</sup> July 2016. We start with five new investors and then the original 25. The total sum this time is 0.01 and cell D59 shows 1000.00811174169, but we expect this to be exactly zero and 1000 respectively. We need to take into account this slightly larger total allocation of 1000. A zero sum would imply that no investor points were created or destroyed and that they were simply transferred between individuals. The original 25 all have negative values as their points are all going towards the new 5 individuals.

For Individual 1, the displayed values give approximately 74.66 − 16.98 = 57.68 points. Using the more precise SQL balance of 57.67825105, the proceeds for the 8,646.13 transaction are approximately 8,646.13 × 57.67825105 ÷ 1,000.00811176 = 498.69. The calculation uses the actual revised points total rather than exactly 1,000.

### Example Allocation 2

This is a worked example for one transaction, which I replicated for all posted transactions in SQL. This Excel tab serves to show our understanding of the allocation process.

Earlier we saw that Individual 1 has their allocation revised from 74.66 back to 57.68, and this amount is shown in cell J11. We can check another random individual. Let that be individual 22, using the assumed name correction. Individual 22 starts with 47.48 and with a change of -10.80 means their new allocation is now 36.68, which checks out in cell J32.

Cell J36 actually is approximately 1000.00811174169 just as we saw in the last tab.

The rightmost table calculates each individual’s allocated amount using their revised points as a fraction of the actual total in cell J36. For example, the formula in N11 uses the transaction amount multiplied by J11 divided by J36. Cell N36 sums the individual allocations.

## SQL Database and Loading Data

After getting an understanding of the Excel data and making some improvements for consistency, I connected to the Azure SQL database. Upon inspecting the database, it looks like there already exists four staging tables, the same ones we saw in the Excel file, including the discrepancies I identified before making changes to my copy. Since I made changes to the data, I needed to re-ingest them into the SQL database.

I followed a workflow process as if these staging tables didn’t exist, and created them from scratch given my newfound understanding of the transaction and investor data. The file ‘01 Create tables.sql’ defines a stored procedure called \[stage\].\[CreateTables\] which, when executed, drops and recreates the stage tables and ensures the columns follow my definitions, even if they are the same as the originals.

In order to populate the tables, as I would when going from Excel to SQL, I wrote Excel formulae to generate a valid SQL query to copy directly into a new query window in SSMS, formatting the entries as strings and a full row of data for each line for the INSERT INTO and VALUES clauses. This can be found in ‘02 Update tables.sql’. Note that we include a DELETE FROM statement before each so the query can be run multiple times without accumulating duplicate rows.

![Excel formulas that write the SQL insert statements](images/excel_sql_formulas.png)

‘03 Select tables.sql’ is to check that the tables have been populated correctly. Also we can see our edits, such as “Individual 22” changed from “Individual 2”. We can use the query in ‘04 Count rows per table.sql’ to check the row counts of all four tables to compare loaded row counts with the intended source rows. Note that I removed two rows from the transaction table because they were labelled as pending.

![Query results showing the four loaded tables](images/loaded_tables.png)

### Kimball-Style Modelling

Kimball modelling separates descriptive information, held in dimensions, from measurable events, held in a fact. For this prototype, we are mainly analysing transactions allocated to individual investors. The grain of my allocation will be one posted transaction allocated to one individual investor.

The company, individual, and date information are ways to filter these allocated data. The financial values are the allocated proceeds and costs and profits. I used SQL views to create the allocation data to be connected to the Power BI dashboard. Indeed this is a Kimball-style prototype rather than a full production workflow.

### Creating the SQL Views

The first view I created is \[stage\].\[vInvestorBalances\] which was done in ‘05 Create Investor Balances.sql’. The purpose of this view is to see how many investor points each individual has held when each transaction occurred. The Investor Points table contains the original allocations and subsequent changes. Therefore for each transaction the view joins the transaction to all point records on or before the transaction date. Then these records are summed for each individual. For example, Individual 1 started with 74.66 points out of 1000 and afterwards was adjusted down to 57.68 points. Transactions dated on or after this adjustment use the new balance.

![First rows of the investor balances view](images/investor_balances_view.png)

This view groups the results by transaction and individual GUID. Because I found that the transaction GUID was duplicated for one example, specifically CAC705BC-9141-85EA-7612-967420AE52E0, I had to use a combination of transaction GUID, company GUID, date, transaction type, and amounts to distinguish the transactions in this sample.

An important code to note is TRY_CONVERT(INT, REPLACE(IndividualName, 'Individual ', '')) to ensure we can order the individual names correctly since the numbers are treated as strings now. This is a one-off function for this case only.

We move on to the next and more important view called \[stage\].\[vFactAllocation\] created from ‘06 Create Fact Allocation.sql’. This takes the balances that were calculated in the first view and allocates each transaction amount across the individuals with points held on their investments.

![First rows of the fact allocation view](images/fact_allocation_view.png)

The following is the main calculation made in that view:

Individual allocation = (transaction value \* individual points) / total effective points

Total effective points in this case is usually 1000 but since we had a value of 1000.00811176, I had to add the TotalPoints columns and use this for the calculation rather than hardcoding 1000 into the formula. This is an assumption that should be confirmed with the client.

More importantly, the view separates the amounts into AllocatedProceeds, AllocatedCosts, and AllocatedProfit, with costs shown as negative. Profit is allocated proceeds plus signed allocated costs; this is equivalent to proceeds minus costs when costs are expressed as positive amounts.

Company and Individual names were retained in the view output so we can inspect the data in the dashboard, and the GUIDs are retained for identification and relationships.

### Validation of Data

Go to the queries ‘07 Check any mismatches.sql’ and ‘08 Check the worked example.sql’ to see the several checks being made. This is to validate the allocations to see if they are reasonable and if they reconciled with the source transactions. The main points to check are the following in the order shown in the queries:

1.  Null entries: We need to ensure the second view \[stage\].\[vFactAllocation\] has no null company or individual names, which helps identify unmatched names in the joined output.

2.  Check duplicates: Check that the selected combination of transaction GUID, company GUID, date, type and amount is not duplicated among posted transactions.

3.  Negative points: We don’t want any individuals to have an overall negative allocation. Negative values are acceptable as adjustments but not as overall balances.

4.  Total points: Because we don’t have exactly 1000 total points all the time, we need to ensure they are not too different to 1000. Therefore we included a tolerance of 0.05 for the total points.

5.  Reconcile transactions: Checking that each posted transaction has allocation rows and that these amounts sum back to the original amount with a tolerance of 0.01.

For all five checks above, we expect empty outputs (zero rows). If we see any rows, we know which entries to investigate. Note that the tolerances are prototype assumptions and not confirmed business rules.

![All five checks return no rows](images/checks_return_nothing.png)

There is one more check and that is the worked example of individual 1 we witnessed in the excel file. We simply compare their allocations against the examples provided in the source Excel file.

![Worked example matching the source workbook](images/worked_example_check.png)

So far, I found no issues to stop me from creating a BI dashboard. The five exception queries shown returned no rows, but the data assumptions and production limitations below still need client review.

## Building the Power BI Dashboard

After preparing the \[stage\].\[vFactAllocation\] view and reconciling the output, I connected Power BI Desktop to the Azure SQL database to load the view, along with the Company and Individual tables. Indeed this dashboard is a prototype and not intended for a full production workflow.

In order to support reporting by date, I needed a new Calendar table, which can be made using the DAX query:

Calendar =

CALENDAR (

    MIN ('vFactAllocation'\[TransactionDate\]),

    MAX ('vFactAllocation'\[TransactionDate\])

)

### Relationships and Measures

Power BI initially connected the Company and Individual tables to the view by name rather than GUID. I corrected these relationships and checked that they were active. Also the new Calendar table I made connects with the TransactionDate column of the view.

![Star schema in Power BI: one fact table joined to Company, Individual and Calendar](images/power_bi_model.png)

I created new measures on the view. They are the following:

1.  Total Proceeds = SUM ('vFactAllocation'\[AllocatedProceeds\])

2.  Total Costs = SUM ('vFactAllocation'\[AllocatedCosts\])

3.  Total Profit = SUM ('vFactAllocation'\[AllocatedProfit\])

4.  Cumulative Profit is calculated by the following DAX query:

Cumulative Profit =

VAR CurrentDate =

    MAX ('Calendar'\[Date\])

RETURN

    CALCULATE (

        \[Total Profit\],

        FILTER (

            ALL ('Calendar'),

            'Calendar'\[Date\] \<= CurrentDate

        )  
)

In the Individual table, sorting names as strings gives an order such as 1, 10, 11, 12. Therefore a new column was added called Investor Sort Number which is used to help sort the names correctly for display reasons. Again, this is just a one-off case.

### Portfolio and Individual Views

The portfolio overview shows total proceeds, costs and profits. Also it shows cumulative profits over time and total profits by company. Slicers were added to help filter the companies and dates to allow the user to explore the figures more. This page summarises the combined allocations across individuals.

The individual overview adds an individual list slicer alongside the same measures from the portfolio overview to add an extra level of granularity. If no investor is selected, all of them are included in the calculations.

The cumulative chart from the year hierarchy was changed to the date field so that changes within a selected year can be seen. The cumulative measure is intended to include earlier history up to each displayed date and, consequently, when filtering to a later period, the ending value may differ from a profit card restricted to that period. This behaviour should be checked in the final report.

![Portfolio overview page of the dashboard](images/portfolio_overview.png)

![Individual overview page of the dashboard](images/individual_overview.png)

### Findings, Limitations and Future Improvements

The worked-example check shows Individual 1’s allocated cost as −551.189706 and later proceeds as 498.689612, rounded to −551.19 and 498.69. The Individual Overview screenshot shows their total profit as −106.50 for the selected filters.

The duplicated transaction GUID was retained because the records differ. The composite fields distinguish this sample, but not two genuine transactions with identical values across those fields. A client-approved identifier is needed. The Individual 22 label is an assumption to confirm.

I used the actual point total as the denominator and a 0.05-point test tolerance. Normalisation can hide an incorrect total, so the allocation rule, tolerance and rounding policy need client agreement. A brief heading refers to 2015, but its example and workbook use 15 July 2016; I followed the workbook and would confirm the date.

The prototype excludes pending transactions from staging, so reconciliation covers the loaded posted data, not every workbook row. Production should retain the original file and pending records and filter posted transactions during reporting preparation.

The table-creation procedure drops and recreates tables, and the load script deletes and reinserts their contents. These destructive operations are not production-safe. I would propose controlled loading, validation, error logging, notifications and safe retries, as described in the process design.

Further improvements include persistent dimensions and facts with appropriate keys, client-maintained industry mappings, historical attribute handling, automated tests, access controls and monitoring. Confirm the unspecified currency before applying a symbol.
