## 1. Stock Alerts — Reorder Level Analysis

**Objective:** Identify products with inventory levels at or below their established reorder thresholds to highlight potential replenishment needs.

**Methodology:** Using SQL, I joined the `Warehouse.StockItems` and `Warehouse.StockItemHoldings` tables to compare each product's current stock (`QuantityOnHand`) against its reorder level (`ReorderLevel`).

### Key Findings

The analysis identified two products below their reorder thresholds:

| Product | Quantity on Hand | Reorder Level | Units Below |
|---|---:|---:|---:|
| Shipping carton (Brown) 305×305×305mm | 38 | 50 | 12 |
| "The Gu" red shirt XML tag t-shirt (White) 5XL | 3 | 5 | 2 |

### Business Insights

Both products have reached their reorder thresholds, indicating a potential need for replenishment. The shipping carton is 12 units below its threshold, while the t-shirt is 2 units below. Before recommending additional purchases, outstanding supplier orders, recent demand, and target stock levels should be evaluated to avoid unnecessary overstocking.

**SQL Script:** [01_stock_alerts.sql](sql/01_stock_alerts.sql)

## 2. Product Demand and Inventory Coverage

**Objective:** Analyze recent product sales to estimate average daily demand and inventory coverage, identifying products at potential risk of stockouts or excess inventory.

**Methodology:** Using SQL, I joined `Sales.InvoiceLines`, `Sales.Invoices`, and `Warehouse.StockItemHoldings` to calculate each product's total units sold during the final 90 days of available invoice data. Average daily sales were calculated by dividing total sales by 90, while estimated days of supply were calculated by dividing current inventory (`QuantityOnHand`) by average daily sales.

### Key Findings

The analysis identified nine products with less than 1.5 days of estimated inventory coverage:

| StockItemID | Units Sold (90 Days) | Avg. Daily Sales | Days of Supply |
|---|---:|---:|---:|
| 86 | 1,680 | 18.67 | 0.16 |
| 80 | 3,336 | 37.07 | 0.54 |
| 184 | 5,700 | 63.33 | 0.60 |
| 78 | 1,668 | 18.53 | 0.86 |
| 193 | 3,744 | 41.60 | 1.20 |
| 95 | 3,288 | 36.53 | 1.31 |
| 98 | 1,596 | 17.73 | 1.41 |
| 204 | 1,510 | 16.78 | 1.43 |
| 77 | 1,632 | 18.13 | 1.49 |

### Business Insights

Nine products showed critically low estimated inventory coverage, with StockItemID 86 having only 0.16 days of supply remaining at its historical sales rate. In contrast, several other products showed exceptionally high coverage, including estimates exceeding 90,000 days, suggesting potential excess inventory or inconsistencies in the sample data. These findings highlight the importance of evaluating demand alongside inventory levels, while further investigation of supplier lead times, outstanding purchase orders, and inventory data accuracy is necessary before recommending replenishment actions.

**SQL Script:** [02_demand_coverage.sql](sql/02_demand_coverage.sql)

## 3. Purchasing and Replenishment Analysis

**Objective:** Identify outstanding supplier purchase orders and evaluate whether incoming inventory can address products at risk of stockouts.

**Methodology:** Using SQL, I joined `Purchasing.PurchaseOrders`, `Purchasing.PurchaseOrderLines`, `Purchasing.Suppliers`, and `Warehouse.StockItems` to identify outstanding purchasing quantities and expected delivery dates. Purchase quantities were converted from outer packages into individual units using `QuantityPerOuter`. I then used Common Table Expressions (CTEs) to combine these results with the demand and inventory coverage analysis from Day 2.

### Key Findings

The analysis identified nine products with outstanding purchase orders, corresponding to the same nine products with less than 1.5 days of estimated inventory coverage.

| StockItemID | Days of Supply | Outstanding Units | Expected Delivery |
|---|---:|---:|---|
| 86 | 0.16 | 45,216 | Jun 20, 2016 |
| 80 | 0.54 | 21,972 | Jun 20, 2016 |
| 184 | 0.60 | 41,850 | Jun 20, 2016 |
| 78 | 0.86 | 44,004 | Jun 20, 2016 |
| 193 | 1.20 | 67,296 | Jun 20, 2016 |
| 95 | 1.31 | 21,924 | Jun 20, 2016 |
| 98 | 1.41 | 44,604 | Jun 20, 2016 |
| 204 | 1.43 | 32,600 | Jun 20, 2016 |
| 77 | 1.49 | 40,812 | Jun 20, 2016 |

### Business Insights

All nine low-coverage products have outstanding purchase orders expected on June 20, 2016, four days after the latest recorded invoice. Assuming inventory balances correspond to June 16, these products may experience temporary stockouts before replenishment arrives. Additionally, outstanding purchasing quantities substantially exceed historical 90-day sales volumes, raising concerns about potential overstocking after delivery. These findings suggest a need to review purchasing quantities, delivery timing, and inventory data consistency before making replenishment decisions.

**SQL Scripts:**
- [03_purchasing.sql](sql/03_purchasing.sql) — Outstanding purchase orders and incoming inventory quantities.
- [03b_purchasing_analysis.sql](sql/03b_purchasing.sql) — Combined purchasing and inventory coverage analysis using CTEs.

## 4. Inventory Stock Overview

**Objective:** Consolidate inventory information into a single dataset to evaluate stock levels, inventory values, and potential replenishment or overstocking risks.

**Methodology:** Using SQL, I joined `Warehouse.StockItems` and `Warehouse.StockItemHoldings` to retrieve each product's current inventory, reorder threshold, target stock level, and last recorded unit cost.

I calculated inventory value by multiplying `QuantityOnHand` by `LastCostPrice` and used `CASE` statements to classify inventory into four categories:

- **Out of Stock:** No units currently available.
- **Below Reorder:** Inventory at or below the reorder threshold.
- **Within Target Range:** Inventory above the reorder threshold but at or below the target stock level.
- **Above Target:** Inventory exceeding the target stock level.

I also created two binary indicators, `IsBelowReorder` and `IsAboveTarget`, to support inventory monitoring and KPI calculations in Power BI.

### Key Findings

The consolidated dataset provides a product-level overview of inventory conditions, allowing the identification of products requiring replenishment and those potentially carrying excess stock.

The analysis also enables inventory value calculations and stock status comparisons across the product catalog.

### Business Insights

Evaluating inventory against both reorder thresholds and target stock levels provides a more comprehensive view of inventory health than focusing solely on low-stock products.

Products below their reorder thresholds may require replenishment, while those exceeding their target levels warrant further investigation for potential overstocking. However, purchasing decisions should also consider historical demand, supplier lead times, and outstanding purchase orders.

**SQL Script:** [04_stock_overview.sql](sql/04_stock_overview.sql)

---

## 5. Product Category Analysis

**Objective:** Organize inventory by product category to support category-level analysis, reporting, and inventory performance comparisons.

**Methodology:** Using SQL, I joined `Warehouse.StockItemStockGroups` and `Warehouse.StockGroups` to identify the stock groups associated with each product.

The resulting dataset contains `StockItemID`, `StockGroupID`, and `StockGroupName`, enabling relationships between inventory records and product categories in Power BI.

Because products can belong to multiple stock groups, the dataset preserves these many-to-many relationships.

### Key Findings

The analysis establishes a mapping between products and their associated stock groups, allowing inventory information to be filtered and analyzed by category.

Some products belong to multiple categories, meaning category-level inventory totals may overlap.

### Business Insights

Category-level analysis helps identify which product groups contribute most to inventory value and where replenishment or excess stock risks are concentrated.

However, because individual products may belong to multiple stock groups, category totals should not be added together to calculate overall inventory value. Doing so could result in double-counting.

**SQL Script:** [05_product_groups.sql](sql/05_product_groups.sql)

---

## 6. Power BI — Inventory Health & Replenishment Dashboard

**Objective:** Transform the SQL analysis into an interactive dashboard that supports inventory monitoring, replenishment decisions, and identification of stock-related risks.

**Methodology:** I imported the SQL datasets into Power BI and established relationships using `StockItemID`.

I used DAX measures and calculated columns to develop inventory KPIs, classify products by risk, and support interactive filtering.

The dashboard includes:

- **Inventory KPIs:** Total inventory value, low-stock SKUs, low-stock percentage, units sold in the last 90 days, and outstanding purchase order units.
- **Inventory Status:** Classification of products based on current inventory levels, reorder thresholds, target stock levels, and estimated days of supply.
- **Demand Coverage:** Visualization of estimated days of supply to highlight products at risk of stockouts.
- **Product-Level Analysis:** Detailed inventory table displaying quantities on hand, reorder levels, target levels, days of supply, and inventory status.
- **Interactive Filters:** Product category and inventory status slicers for targeted analysis.

### Key Findings

The dashboard consolidates inventory, demand, and purchasing information into a single analytical view.

It enables users to identify products with limited inventory coverage, monitor outstanding replenishment quantities, and investigate products potentially carrying excess inventory.

### Business Insights

Integrating inventory levels, historical sales, and purchasing information provides a more complete picture of inventory health.

While low inventory levels may indicate replenishment needs, incoming purchase orders and demand patterns must also be considered to avoid unnecessary purchasing.

The dashboard demonstrates how SQL and Power BI can transform operational data into actionable insights for inventory planning and management.

**Dashboard Files:**
- [Power BI Dashboard](dashboard/Inventory%20Dashboard.pbix)
- [Dashboard PDF](dashboard/Inventory%20Dashboard.pdf)