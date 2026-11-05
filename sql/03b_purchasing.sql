
/*
    Purchasing and Inventory Coverage Analysis

    Purpose:
    Evaluate whether outstanding supplier purchase orders can address
    products with low inventory coverage and potential stockout risks.

    Methodology:
    1. ProductDemand CTE:
       Calculate average daily sales and estimated days of supply
       using the latest 90 days of invoice data.

    2. OutstandingPurchases CTE:
       Identify open purchase orders, calculate outstanding quantities
       in individual units, and retrieve expected delivery dates.

    3. Final Query:
       Join both CTEs using StockItemID to compare current inventory
       coverage against incoming replenishment quantities.

    Output:
    Product ID, average daily sales, estimated days of supply,
    outstanding units, and expected delivery date.
*/

WITH ProductDemand AS (
    SELECT IL.StockItemID,

  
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

-- Include invoices from the latest 90 calendar dates in the dataset
WHERE I.InvoiceDate >= DATEADD(
    DAY,
    -89,
    (SELECT MAX(InvoiceDate) FROM Sales.Invoices)
)

GROUP BY
    IL.StockItemID

),

OutstandingPurchases AS (
SELECT
    si.StockItemID,
    si.StockItemName,
    s.SupplierName,

    SUM(pol.OrderedOuters) AS OrderedOuters,

    SUM(pol.ReceivedOuters) AS ReceivedOuters,

    SUM(pol.OrderedOuters - pol.ReceivedOuters)
        AS OutstandingOuters,

    si.QuantityPerOuter AS UnitsPerOuter,

    SUM(pol.OrderedOuters - pol.ReceivedOuters)
        * si.QuantityPerOuter AS OutstandingUnits,

    po.ExpectedDeliveryDate

FROM Purchasing.PurchaseOrderLines AS pol

INNER JOIN Purchasing.PurchaseOrders AS po
    ON pol.PurchaseOrderID = po.PurchaseOrderID

INNER JOIN Warehouse.StockItems AS si
    ON pol.StockItemID = si.StockItemID

INNER JOIN Purchasing.Suppliers AS s
    ON po.SupplierID = s.SupplierID

WHERE pol.IsOrderLineFinalized = 0
    AND po.IsOrderFinalized = 0

GROUP BY
    si.StockItemID,
    si.StockItemName,
    s.SupplierName,
    si.QuantityPerOuter,
    po.ExpectedDeliveryDate

HAVING
    SUM(pol.OrderedOuters - pol.ReceivedOuters) > 0

)SELECT
    pd.StockItemID,
    pd.AvgDailySales,
    pd.EstimatedDaysOfSupply,
    op.OutstandingUnits,
    op.ExpectedDeliveryDate
FROM ProductDemand AS pd
INNER JOIN OutstandingPurchases AS op
    ON pd.StockItemID = op.StockItemID

ORDER BY EstimatedDaysOfSupply ASC;