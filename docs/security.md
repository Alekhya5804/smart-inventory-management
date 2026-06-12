# Security Configuration

## Overview

The Smart Inventory Management System implements defense-in-depth security using Salesforce's layered security model.

## Profiles

| Profile | Object Access | Use Case |
|---------|--------------|----------|
| System Administrator | Full access to all objects and setup | Org administration |
| Standard User | Read access via permission set | General users |

> Profile-level object permissions should grant baseline access. Fine-grained control is via Permission Sets.

## Permission Sets

### Smart_Inventory_Manager
- **Purpose**: Full CRUD access for inventory managers
- **Objects**: All 6 custom objects with Create, Read, Edit, Delete, View All, Modify All
- **Apex Classes**: InventoryController, PurchaseOrderController, StockManagementService
- **Tabs**: All custom tabs visible
- **App**: Smart Inventory Management visible

### Smart_Inventory_Viewer
- **Purpose**: Read-only access for reporting and audit users
- **Objects**: Read and View All on Product, Supplier, Inventory, Purchase Order, Stock Transaction
- **No Create/Edit/Delete** permissions

## Field-Level Security (FLS)

Recommended FLS configuration:

| Field | Manager | Viewer |
|-------|---------|--------|
| Product__c.Unit_Price__c | Read/Edit | Read |
| Product__c.Quantity_Available__c | Read/Edit | Read |
| Purchase_Order__c.Total_Amount__c | Read/Edit | Read |
| Supplier__c.Supplier_Rating__c | Read/Edit | Read |

> All Apex classes use `with sharing` to enforce the running user's record-level access.

## Record-Level Security

| Object | Sharing Model | Description |
|--------|--------------|-------------|
| Product__c | Read/Write | All users can see and edit all products |
| Supplier__c | Read/Write | Open sharing for supplier records |
| Inventory__c | Read/Write | Open sharing for inventory records |
| Purchase_Order__c | Read/Write | Open sharing for purchase orders |
| Purchase_Order_Item__c | Controlled by Parent | Inherits sharing from Purchase Order |
| Stock_Transaction__c | Read/Write | Open sharing for audit trail |

## Sharing Rules (Optional)

For orgs requiring restricted access:

```
Rule: Manager Team Access
Object: Purchase_Order__c
Criteria: Owner in Role "Inventory Manager"
Access: Read/Write to Role "Inventory Team"
```

## Apex Security

- All classes declared `with sharing` to respect user permissions
- `StockManagementService` uses `FOR UPDATE` on product queries to prevent race conditions
- Controllers throw `AuraHandledException` with user-friendly messages (no stack traces exposed)
- Test classes use `@TestSetup` for isolated test data

## Assignment Steps

1. Setup → Permission Sets → Smart_Inventory_Manager → Manage Assignments → Add Users
2. Setup → Permission Sets → Smart_Inventory_Viewer → Manage Assignments → Add Users
3. Verify access by logging in as each user type
