-- Calculate total sales, average daily sales, and estimated days of supply
-- using the most recent 90 days of invoice data.

SELECT
    IL.StockItemID,

    S.StockItemName,

  
    SUM(IL.Quantity) AS UnitsSoldLast90Days,

    -- Average daily sales over 90 days
    CAST(
        SUM(IL.Quantity) / 90.0
        AS DECIMAL(12, 2)
    ) AS AvgDailySales,

    -- Estimated days current inventory will last at the average sales rate
    CAST(
        MAX(SI.QuantityOnHand) /
        SUM(IL.Quantity / 90.0)
        AS DECIMAL(12, 2)
    ) AS EstimatedDaysOfSupply

FROM Sales.InvoiceLines AS IL

JOIN Sales.Invoices AS I
    ON IL.InvoiceID = I.InvoiceID

JOIN Warehouse.StockItemHoldings AS SI
    ON IL.StockItemID = SI.StockItemID

JOIN Warehouse.StockItems AS S
    ON IL.StockItemID = S.StockItemID

-- Include invoices from the latest 90 calendar dates in the dataset
WHERE I.InvoiceDate >= DATEADD(
    DAY,
    -89,
    (SELECT MAX(InvoiceDate) FROM Sales.Invoices)
)

GROUP BY
    IL.StockItemID, S.StockItemName

ORDER BY
    EstimatedDaysOfSupply ASC;
