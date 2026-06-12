# Flows Documentation

> **Note:** Flows are documented here for implementation in the Salesforce org. Flow metadata can be built using Flow Builder following these specifications. Core automation is also handled by Apex triggers for complex bulk operations.

---

## Flow 1: Update Inventory on Stock Transaction

| Property | Value |
|----------|-------|
| **API Name** | `Update_Inventory_On_Stock_Transaction` |
| **Type** | Record-Triggered Flow (After Save) |
| **Object** | Stock_Transaction__c |
| **Trigger** | A record is created |

### Logic (Implemented via Apex: `StockTransactionTrigger`)

1. Get related Product record
2. If Transaction Type = "Stock In" → Add quantity to Product.Quantity_Available__c
3. If Transaction Type = "Stock Out" → Subtract quantity (validate sufficient stock)
4. Update Inventory__c Current_Stock__c and Last_Updated_Date__c
5. Evaluate and update Stock_Status__c

---

## Flow 2: Calculate Purchase Order Total

| Property | Value |
|----------|-------|
| **API Name** | `Calculate_Purchase_Order_Total` |
| **Type** | Record-Triggered Flow (After Save) |
| **Object** | Purchase_Order_Item__c |
| **Trigger** | A record is created, updated, or deleted |

### Logic (Implemented via Apex: `PurchaseOrderItemTrigger`)

1. Get all line items for the parent Purchase Order
2. Sum Line_Total__c values
3. Update Purchase_Order__c.Total_Amount__c

---

## Flow 3: Low Stock Email Alert

| Property | Value |
|----------|-------|
| **API Name** | `Low_Stock_Email_Alert` |
| **Type** | Record-Triggered Flow (After Save) |
| **Object** | Inventory__c |
| **Trigger** | A record is created or updated |
| **Entry Condition** | Stock_Status__c = "Low Stock" |

### Logic (Implemented via Apex: `StockManagementService.sendLowStockAlerts`)

1. Check if Stock_Status__c changed to "Low Stock"
2. Get related Product details (Name, Quantity, Reorder Level)
3. Send email to inventory manager with product details
4. Email Subject: "Low Stock Alert: {Product Name}"

### Flow Builder Steps (for manual creation)

```
START (Record-Triggered: Inventory__c, After Save)
  → Decision: Is Stock_Status__c = "Low Stock"?
    → YES:
      → Get Records: Product__c (related)
      → Action: Send Email Alert
        - To: $User.Email
        - Subject: "Low Stock Alert: {!Product.Name}"
        - Body: Product details and reorder recommendation
    → NO: End
END
```

---

## Flow 4: Update Stock Status Automatically

| Property | Value |
|----------|-------|
| **API Name** | `Update_Stock_Status` |
| **Type** | Record-Triggered Flow (After Save) |
| **Object** | Product__c |
| **Trigger** | A record is updated |
| **Entry Condition** | Quantity_Available__c or Reorder_Level__c changed |

### Logic (Implemented via Apex: `ProductTriggerHandler`)

```
IF Current_Stock <= 0:
    Stock_Status = "Out of Stock"
ELSE IF Current_Stock <= Reorder_Level:
    Stock_Status = "Low Stock"
ELSE:
    Stock_Status = "In Stock"
```

### Flow Builder Steps (for manual creation)

```
START (Record-Triggered: Product__c, After Save)
  → Decision: Did Quantity or Reorder Level change?
    → YES:
      → Decision: Evaluate stock level
        → Out of Stock: Update Inventory.Stock_Status__c = "Out of Stock"
        → Low Stock: Update Inventory.Stock_Status__c = "Low Stock"
        → In Stock: Update Inventory.Stock_Status__c = "In Stock"
      → Update Records: Inventory__c
    → NO: End
END
```

---

## Validation Rules (Declarative)

| Object | Rule Name | Condition |
|--------|-----------|-----------|
| Product__c | Quantity_Cannot_Be_Negative | Quantity_Available__c < 0 |
| Product__c | Unit_Price_Must_Be_Positive | Unit_Price__c <= 0 |
| Inventory__c | Current_Stock_Cannot_Be_Negative | Current_Stock__c < 0 |
| Purchase_Order__c | Cannot_Approve_Without_Items | Status = Approved AND Total_Amount <= 0 |
| Purchase_Order_Item__c | Quantity_Must_Be_Positive | Quantity__c <= 0 |
| Stock_Transaction__c | Quantity_Cannot_Be_Negative | Quantity__c <= 0 |
