# Reports and Dashboards Documentation

## Reports

Create the following reports in Salesforce Setup → Reports after deployment.

### 1. Low Stock Products

| Property | Value |
|----------|-------|
| **Report Type** | Products (Product__c) |
| **Format** | Tabular |
| **Folder** | Smart Inventory Reports |

**Filters:**
- Status = Active
- Quantity Available ≤ Reorder Level

**Columns:** Product Name, Product Code, Category, Quantity Available, Reorder Level, Unit Price

---

### 2. Supplier Performance

| Property | Value |
|----------|-------|
| **Report Type** | Suppliers with Purchase Orders |
| **Format** | Summary (grouped by Supplier) |

**Columns:** Supplier Name, Supplier Rating, Purchase Order Count, Total Amount (sum)

**Sort:** Supplier Rating descending

---

### 3. Inventory Summary

| Property | Value |
|----------|-------|
| **Report Type** | Inventories with Products |
| **Format** | Summary (grouped by Stock Status) |

**Columns:** Inventory Number, Product Name, Current Stock, Stock Status, Last Updated Date

---

### 4. Monthly Stock Transactions

| Property | Value |
|----------|-------|
| **Report Type** | Stock Transactions with Products |
| **Format** | Summary (grouped by Transaction Type, grouped by Month) |

**Filters:** Transaction Date = THIS YEAR

**Columns:** Transaction Number, Product Name, Transaction Type, Quantity, Transaction Date

---

### 5. Purchase Orders by Status

| Property | Value |
|----------|-------|
| **Report Type** | Purchase Orders with Suppliers |
| **Format** | Summary (grouped by Status) |

**Columns:** Order Number, Supplier Name, Order Date, Total Amount, Status

---

## Dashboard: Smart Inventory Dashboard

| Property | Value |
|----------|-------|
| **Folder** | Smart Inventory Reports |
| **Running User** | Dashboard viewer |

### Components

| # | Component | Type | Source Report | Metric |
|---|-----------|------|---------------|--------|
| 1 | Total Products | Metric | All Products | Record Count |
| 2 | Total Suppliers | Metric | All Suppliers | Record Count |
| 3 | Low Stock Items | Metric | Low Stock Products | Record Count |
| 4 | Inventory Value | Metric | Custom (Apex/LWC) | Sum(Qty × Price) |
| 5 | Recent Purchase Orders | Table | Purchase Orders by Status | Top 10 recent |
| 6 | Stock Status Distribution | Donut Chart | Inventory Summary | Group by Stock Status |
| 7 | Monthly Transactions | Bar Chart | Monthly Stock Transactions | Group by Month |
| 8 | PO Status Breakdown | Donut Chart | Purchase Orders by Status | Group by Status |

### Dashboard Layout

```
┌─────────────┬─────────────┬─────────────┬─────────────┐
│ Total       │ Total       │ Low Stock   │ Inventory   │
│ Products    │ Suppliers   │ Items       │ Value       │
├─────────────┴─────────────┼─────────────┴─────────────┤
│ Recent Purchase Orders    │ Stock Status Distribution │
├───────────────────────────┼─────────────────────────┤
│ Monthly Transactions      │ PO Status Breakdown     │
└───────────────────────────┴─────────────────────────┘
```

### Apex-Powered Dashboard Metrics

The `InventoryController.getInventorySummary()` method provides:
- `totalProducts` — count of active products
- `totalSuppliers` — count of suppliers
- `lowStockCount` — products at or below reorder level
- `inventoryValue` — sum of (quantity × unit price)

These can be consumed by a Lightning Web Component on a custom dashboard page.
