

create database Insurancedb
use Insurancedb

select* from [dbo].[InsuranceData]

-- top 10 customers based on the net profit they bring to the company

WITH CustomerFinancials AS (
    SELECT 
        CustomerID,
        SUM(PremiumAmount) AS Total_Premium,
        SUM(ClaimAmount) AS Total_Claims,
        (SUM(PremiumAmount) - SUM(ClaimAmount)) AS Net_Profit
    FROM [dbo].[InsuranceData]
    GROUP BY CustomerID
)
SELECT TOP 10
    CustomerID,
    Round(Net_Profit,2) as Net_Profit,
    RANK() OVER (ORDER BY Net_Profit DESC) AS Profitability_Rank
FROM CustomerFinancials;

-- Loss Ratio by Policy Type

WITH PolicyMetrics AS (
    SELECT 
        PolicyType,
        SUM(PremiumAmount) as Total_Revenue,
        SUM(CASE WHEN ClaimStatus = 'Settled' THEN ClaimAmount ELSE 0 END) as Total_Settled_Claims
    FROM [dbo].[InsuranceData]
    GROUP BY PolicyType
)
SELECT 
    PolicyType,
    round(Total_Revenue,2) Total_Revenue,
    round(Total_Settled_Claims,2) Total_Settled_Claims,
    ROUND((Total_Settled_Claims / Total_Revenue) * 100, 2) as Loss_Ratio_Percentage
FROM PolicyMetrics
ORDER BY Loss_Ratio_Percentage DESC;

-- Monthly Trend Analysis claim amaount

SELECT 
    CONVERT(VARCHAR(5), ClaimDate, 120) AS Claim_Month,  -- yyyy-MM
    PolicyType,
    COUNT(ClaimNumber) AS Number_of_Claims,
    Round(SUM(ClaimAmount),2) AS Monthly_Claim_Volume
FROM [dbo].InsuranceData
WHERE ClaimStatus <> 'Rejected'
    AND ClaimDate IS NOT NULL
GROUP BY CONVERT(VARCHAR(5), ClaimDate, 120),PolicyType
ORDER BY Claim_Month asc;