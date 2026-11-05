
-- Purchasing and Replenishment Analysis
-- Identify outstanding purchase orders, calculate pending quantities
-- in outer packages and individual units, and retrieve supplier
-- information and expected delivery dates.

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

ORDER BY
    OutstandingUnits DESC;
