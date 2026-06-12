# Object Relationship Diagram

## Entity Relationship Diagram

```
┌──────────────────┐         ┌──────────────────────┐
│   Supplier__c    │         │     Product__c       │
│──────────────────│         │──────────────────────│
│ Name             │         │ Name (Product Name)  │
│ Contact_Person   │         │ Product_Code__c      │
│ Email            │         │ Category__c          │
│ Phone            │         │ Unit_Price__c        │
│ Address          │         │ Quantity_Available   │
│ Supplier_Rating  │         │ Reorder_Level__c     │
└────────┬─────────┘         │ Status__c            │
         │                   └──────────┬───────────┘
         │ 1                              │ 1
         │                                │
         │ N                              │ N
┌────────▼─────────┐         ┌────────────▼───────────┐
│ Purchase_Order__c│         │    Inventory__c        │
│──────────────────│         │────────────────────────│
│ Order Number     │         │ Product__c (Lookup)    │
│ Supplier (Lookup)│         │ Current_Stock__c       │
│ Order_Date       │         │ Stock_Status__c        │
│ Expected_Delivery│         │ Last_Updated_Date__c   │
│ Total_Amount     │         └────────────────────────┘
│ Status           │
└────────┬─────────┘                    │ 1
         │ 1                            │
         │                              │ N
         │ N                   ┌────────▼───────────────┐
┌────────▼──────────────┐     │ Stock_Transaction__c   │
│ Purchase_Order_Item__c│     │────────────────────────│
│───────────────────────│     │ Product__c (Lookup)    │
│ Purchase_Order (MD)   │     │ Transaction_Type__c    │
│ Product (Lookup)      │     │ Quantity__c            │
│ Quantity              │     │ Transaction_Date__c    │
│ Unit_Price            │     │ Remarks__c             │
│ Line_Total (Formula)  │     └────────────────────────┘
└───────────────────────┘
```

## Relationship Summary

| Parent Object | Child Object | Relationship Type | Field |
|---------------|-------------|-------------------|-------|
| Supplier__c | Purchase_Order__c | Lookup | Supplier__c |
| Product__c | Inventory__c | Lookup | Product__c |
| Product__c | Stock_Transaction__c | Lookup | Product__c |
| Product__c | Purchase_Order_Item__c | Lookup | Product__c |
| Purchase_Order__c | Purchase_Order_Item__c | Master-Detail | Purchase_Order__c |

## Cardinality

- One **Supplier** can have many **Purchase Orders**
- One **Product** can have one **Inventory** record (1:1 enforced by automation)
- One **Product** can have many **Stock Transactions**
- One **Purchase Order** can have many **Line Items**
- One **Product** can appear on many **Purchase Order Items**
