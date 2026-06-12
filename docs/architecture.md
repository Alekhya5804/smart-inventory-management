# Smart Inventory Management System — Architecture

## Overview

The Smart Inventory Management System is a Salesforce-native application built on the Lightning Platform. It provides end-to-end inventory lifecycle management including product cataloging, supplier relationships, real-time stock tracking, purchase order workflows, and automated low-stock alerts.

## Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  Lightning App │ Custom Tabs │ List Views │ Record Pages    │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│                    AUTOMATION LAYER                          │
│  Record-Triggered Flows │ Validation Rules │ Email Alerts     │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│                    BUSINESS LOGIC LAYER                      │
│  InventoryController │ PurchaseOrderController              │
│  StockManagementService │ Trigger Handlers                   │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│                    DATA LAYER                                │
│  Product__c │ Supplier__c │ Inventory__c                    │
│  Purchase_Order__c │ Purchase_Order_Item__c                 │
│  Stock_Transaction__c                                        │
└─────────────────────────────────────────────────────────────┘
```

## Design Patterns

| Pattern | Implementation |
|---------|----------------|
| Trigger Handler | `ProductTriggerHandler`, `PurchaseOrderTriggerHandler`, `StockTransactionTriggerHandler` |
| Service Layer | `StockManagementService` centralizes inventory business logic |
| Controller Layer | `InventoryController`, `PurchaseOrderController` for UI/API access |
| Test Data Factory | `TestDataFactory` for reusable test data creation |
| Bulkification | All triggers and services process collections, not single records |
| Recursion Prevention | Static `isExecuting` flags in trigger handlers |

## Key Business Flows

### Stock Transaction Flow
1. User creates a `Stock_Transaction__c` record (Stock In / Stock Out)
2. `StockTransactionTrigger` fires after insert
3. `StockManagementService.processStockTransactions()` updates `Product__c.Quantity_Available__c`
4. Corresponding `Inventory__c` record is updated with new stock and status
5. If stock falls below reorder level, email alert is sent

### Purchase Order Flow
1. User creates `Purchase_Order__c` in Draft status
2. User adds `Purchase_Order_Item__c` line items
3. `PurchaseOrderItemTrigger` recalculates `Total_Amount__c`
4. User approves PO → validation ensures items exist
5. On receive → Stock In transactions are auto-created

### Product Creation Flow
1. User creates `Product__c` record
2. `ProductTrigger` auto-creates linked `Inventory__c` record
3. Stock status is calculated based on initial quantity and reorder level

## Security Model

- **Profiles**: Standard Salesforce profiles with object-level permissions
- **Permission Sets**: `Smart_Inventory_Manager` (full CRUD), `Smart_Inventory_Viewer` (read-only)
- **Sharing Model**: Read/Write on all custom objects except `Purchase_Order_Item__c` (Controlled by Parent)
- **Field-Level Security**: Configured via permission sets

## Governor Limit Considerations

- SOQL queries are bulkified with `IN` clauses and maps
- DML operations use lists, never single-record updates in loops
- Email sending is batched in a single `Messaging.sendEmail()` call
- Recursion guards prevent infinite trigger loops

## Technology Stack

- **Platform**: Salesforce Lightning (API v62.0)
- **Language**: Apex, SOQL
- **Automation**: Flows (documented), Validation Rules, Triggers
- **UI**: Lightning Experience, Custom Tabs, List Views
- **Deployment**: Salesforce CLI (SFDX)
