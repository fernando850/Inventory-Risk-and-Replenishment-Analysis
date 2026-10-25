-- Identify products at or below their reorder level
SELECT
    si.StockItemName,
    sih.QuantityOnHand,
    sih.ReorderLevel,
    sih.ReorderLevel - sih.QuantityOnHand AS UnitsBelowReorder
FROM Warehouse.StockItems AS si
INNER JOIN Warehouse.StockItemHoldings AS sih
    ON si.StockItemID = sih.StockItemID
WHERE sih.QuantityOnHand <= sih.ReorderLevel
ORDER BY UnitsBelowReorder DESC;