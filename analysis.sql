USE IATI_Data;
GO
-- CUBE Function
DROP TABLE IF EXISTS #temp_financing_cube;
SELECT sector, providing_org, SUM(budget) AS total_budget,
SUM(disbursement_expenditure) AS total_disbursement
INTO #temp_financing_cube
FROM fct_financing f
JOIN dim_sector s
ON f.sector_id = s.sector_id
JOIN dim_providing_org p
ON f.providing_id = p.providing_id
GROUP BY CUBE (sector, providing_org);
SELECT sector, COALESCE(providing_org, 'Total'),
FORMAT(total_budget, 'C', 'en-US') AS total_budget,
FORMAT(total_disbursement, 'C', 'en-US') AS total_disbursement
FROM #temp_financing_cube
-- WHERE sector != '- No data'
ORDER BY sector, providing_org;
DROP TABLE #temp_financing_cube;
/*
This query aggregates the financing data by sector and providing organization to
understand the total budget allocation and disbursement across various sectors and
the
organizations providing the funds. The CUBE function generates combinations of
sector
and providing organization to allow for detailed analysis of financial flows and
identify
patterns in fund allocation.
*/
-- Ranking Window Function
WITH ranked_reporting_org AS (
SELECT reporting_org, SUM(disbursement_expenditure) AS total_disbursement,
RANK() OVER (ORDER BY SUM(disbursement_expenditure) DESC) AS
disbursement_rank
FROM fct_financing f
JOIN dim_reporting_org r
ON f.reporting_id = r.reporting_id
GROUP BY reporting_org
)
SELECT reporting_org, FORMAT(total_disbursement, 'C', 'en-US') AS
total_disbursement,
disbursement_rank
FROM ranked_reporting_org
ORDER BY disbursement_rank;
/*
This query calculates the total disbursement expenditure for each reporting
organization,
ranks them based on the total disbursement, and formats the results in descending
order.
The use of RANK() provides insight into which reporting organizations are making
the
largest contributions in terms of disbursement.
*/
-- Value Function
WITH disbursement_comparison AS (
SELECT reporting_org, sector, f.reporting_id, disbursement_expenditure,
LAG(disbursement_expenditure) OVER (PARTITION BY s.sector
ORDER BY f.reporting_id) AS previous_disbursement
FROM fct_financing f
JOIN dim_sector s
ON f.sector_id = s.sector_id
JOIN dim_reporting_org r
ON f.reporting_id = r.reporting_id
)
SELECT TOP 10 reporting_org, sector, reporting_id,
FORMAT(disbursement_expenditure, 'C', 'en-US') AS disbursement_expenditure,
FORMAT(previous_disbursement, 'C', 'en-US') AS previous_disbursement
FROM disbursement_comparison
-- WHERE sector != '- No data'
ORDER BY sector, reporting_id;
/*
This query uses the LAG() window function to compare the disbursement expenditure
of
each reporting organization with the disbursement expenditure from the previous
reporting
period (or sequential row). The purpose is to track changes in disbursement over
time for
each reporting organization within a specific sector. This can help identify trends
in
funding and provide early insights into potential issues, such as under or over-
spending.
*/
-- Time Series
WITH moving_average_disbursement AS (
SELECT reporting_org, sector, f.reporting_id, disbursement_expenditure,
AVG(disbursement_expenditure) OVER (
PARTITION BY sector, reporting_org
ORDER BY f.reporting_id
ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
) AS moving_avg_disbursement
FROM fct_financing f
JOIN dim_sector s
ON f.sector_id = s.sector_id
JOIN dim_reporting_org r
ON f.reporting_id = r.reporting_id
)
SELECT TOP 10 reporting_org, sector, reporting_id,
FORMAT(disbursement_expenditure, 'C', 'en-US') AS disbursement_expenditure,
FORMAT(moving_avg_disbursement, 'C', 'en-US') AS moving_avg_disbursement
FROM moving_average_disbursement
-- WHERE sector != '- No data'
ORDER BY sector, reporting_org, reporting_id;
/*
This query calculates the 3-period moving average of disbursement expenditure for
each
reporting organization within each sector. The moving average is calculated over
the past
3 periods of disbursement data. The query uses a window function (AVG) to compute
the
moving average and aggregates the data by sector and reporting organization.
*/
-----------------------------------------------------------------------------------
----------------------------------
/*
Cube Function
This function calculates the total budget and disbursement for each activity and
sector.
The CUBE function generates combinations of activity and sector to provide a
comprehensive
view of the financial data. This allows for detailed analysis of the budget
allocation and
disbursement across various activities and sectors.
*/
DROP TABLE IF EXISTS #ActivitySummary;
CREATE TABLE #ActivitySummary (
activity_id INT,
sector_id INT,
total_budget FLOAT,
total_disbursement FLOAT
);
INSERT INTO #ActivitySummary
SELECT activity_id, sector_id, SUM(budget) AS total_budget,
SUM(disbursement_expenditure) AS total_disbursement
FROM fct_financing
GROUP BY CUBE (activity_id, sector_id);
SELECT COALESCE(CAST(activity_id AS NVARCHAR), 'Total') AS activity_id,
COALESCE(CAST(sector_id AS NVARCHAR), 'Total') AS sector_id,
FORMAT(total_budget, 'C', 'en-US') AS total_budget, FORMAT(total_disbursement,
'C', 'en-US') AS total_disbursement
FROM #ActivitySummary
ORDER BY activity_id, sector_id;
DROP TABLE #ActivitySummary;
/*
Ranking Function
This query calculates the rank of each activity based on the total budget within
each sector.
The RANK() window function assigns a rank to each activity based on the sum of the
budget
within the sector. This allows for the identification of activities with the
highest budget
allocation within each sector.
*/
SELECT activity_id, reporting_id, providing_id, sector_id, receiving_id, type_id,
FORMAT(budget, 'C', 'en-US') AS budget,
FORMAT(disbursement_expenditure, 'C', 'en-US') AS disbursement_expenditure,
RANK() OVER (PARTITION BY sector_id ORDER BY SUM(budget) DESC) AS
rank_by_budget
FROM fct_financing
GROUP BY activity_id, reporting_id, providing_id, sector_id, receiving_id, type_id,
budget, disbursement_expenditure
ORDER BY sector_id, rank_by_budget;
/*
Value Window Function
This query calculates the change in budget for each activity compared to the
previous period.
The LAG() window function is used to retrieve the budget from the previous period,
and the
difference between the current budget and the previous budget is calculated. This
allows for
the analysis of budget changes over time for each activity.
*/
SELECT activity_id, reporting_id, providing_id, sector_id, receiving_id, type_id,
FORMAT(budget, 'C', 'en-US') AS budget,
FORMAT(LAG(budget, 1, 0) OVER (PARTITION BY activity_id ORDER BY activity_id),
'C', 'en-US') AS previous_budget,
FORMAT(budget - LAG(budget, 1, 0) OVER (PARTITION BY activity_id ORDER BY
activity_id), 'C', 'en-US') AS budget_change
FROM fct_financing
ORDER BY activity_id;
/*
Time Series Function
This query calculates the 3-period moving average of the budget for each activity.
The AVG()
window function computes the moving average over the past 3 periods of budget data
for each
activity. This allows for the analysis of the trend in budget allocation for each
activity
over time.
*/
SELECT activity_id, reporting_id, providing_id, sector_id, receiving_id, type_id,
FORMAT(budget, 'C', 'en-US') AS budget,
FORMAT(AVG(budget) OVER (PARTITION BY activity_id ORDER BY activity_id ROWS
BETWEEN 2 PRECEDING AND CURRENT ROW), 'C', 'en-US') AS moving_avg_budget
FROM fct_financing
ORDER BY activity_id;