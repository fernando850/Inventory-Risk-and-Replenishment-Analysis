/*
 * Query: Inventory Stock Overview
 * Database: WideWorldImporters
 *
 * Description:
 * Retrieves current inventory information for each stock item,
 * including quantities on hand, reorder thresholds, target stock
 * levels, unit costs, and estimated inventory values.
 *
 * Calculates:
 * - InventoryValue: Quantity on hand multiplied by last unit cost.
 * - StockStatus: Classifies items as Out of Stock, Below Reorder,
 *   Above Target, or Within Target Range.
 * - IsBelowReorder: Binary flag (1/0) for items requiring replenishment.
 * - IsAboveTarget: Binary flag (1/0) for items exceeding target stock.
 *
 * Data Sources:
 * - Warehouse.StockItems: Product identifiers and names.
 * - Warehouse.StockItemHoldings: Inventory levels and costs.
 *
 * Purpose:
 * Provides a consolidated inventory dataset for Power BI reporting,
 * stock monitoring, and replenishment analysis.
 */
USE WideWorldImporters;
GO

SELECT
    si.StockItemID,
    si.StockItemName,
    sh.QuantityOnHand,
    sh.ReorderLevel,
    sh.TargetStockLevel,
    sh.LastCostPrice,

    CAST(
        sh.QuantityOnHand * sh.LastCostPrice
        AS DECIMAL(18,2)
    ) AS InventoryValue,

    CASE
        WHEN sh.QuantityOnHand = 0
            THEN 'Out of Stock'
        WHEN sh.QuantityOnHand <= sh.ReorderLevel
            THEN 'Below Reorder'
        WHEN sh.QuantityOnHand > sh.TargetStockLevel
            THEN 'Above Target'
        ELSE 'Within Target Range'
    END AS StockStatus,

    CASE
        WHEN sh.QuantityOnHand <= sh.ReorderLevel
            THEN 1
        ELSE 0
    END AS IsBelowReorder,

    CASE
        WHEN sh.QuantityOnHand > sh.TargetStockLevel
            THEN 1
        ELSE 0
    END AS IsAboveTarget

FROM Warehouse.StockItems AS si
INNER JOIN Warehouse.StockItemHoldings AS sh
    ON si.StockItemID = sh.StockItemID

ORDER BY si.StockItemID;
