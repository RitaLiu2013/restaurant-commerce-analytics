-- Compare consecutive observed months without
-- treating missing outlet records as zero sales.
WITH monthly AS (
 SELECT month, outlet_id, net_sales FROM gold.monthly_outlet_performance
), changes AS (
 SELECT *, LAG(month) OVER (PARTITION BY outlet_id ORDER BY month) AS prev_month,
 LAG(net_sales) OVER (PARTITION BY outlet_id ORDER BY month) AS prev_sales
 FROM monthly
), company AS (
 SELECT month, SUM(net_sales) AS sales FROM monthly GROUP BY month
), company_changes AS (
 SELECT *, LAG(month) OVER (ORDER BY month) AS prev_month,
 sales - LAG(sales) OVER (ORDER BY month) AS company_change FROM company
)
SELECT c.month, c.outlet_id, c.net_sales-c.prev_sales AS outlet_change,
 t.company_change, ROUND(100.0*(c.net_sales-c.prev_sales)/NULLIF(t.company_change,0),2) AS contribution_pct
FROM changes c JOIN company_changes t USING(month)
WHERE DATE_DIFF('month',c.prev_month,c.month)=1
 AND DATE_DIFF('month',t.prev_month,t.month)=1 AND t.company_change < 0
ORDER BY c.month, outlet_change;
