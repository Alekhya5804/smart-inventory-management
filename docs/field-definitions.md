# Field Definitions

## Product__c

| API Name | Label | Type | Required | Description |
|----------|-------|------|----------|-------------|
| Name | Product Name | Text | Yes | Display name of the product |
| Product_Code__c | Product Code | Text (Unique) | Yes | Unique product identifier |
| Category__c | Category | Picklist | No | Product category (Electronics, Hardware, etc.) |
| Unit_Price__c | Unit Price | Currency | Yes | Price per unit (must be > 0) |
| Quantity_Available__c | Quantity Available | Number | No | Current available stock quantity |
| Reorder_Level__c | Reorder Level | Number | No | Threshold for low-stock alerts |
| Description__c | Description | Long Text | No | Detailed product description |
| Status__c | Status | Picklist | Yes | Active or Inactive |

## Supplier__c

| API Name | Label | Type | Required | Description |
|----------|-------|------|----------|-------------|
| Name | Supplier Name | Text | Yes | Supplier company name |
| Contact_Person__c | Contact Person | Text | No | Primary contact name |
| Email__c | Email | Email | Yes | Supplier email address |
| Phone__c | Phone | Phone | No | Supplier phone number |
| Address__c | Address | Long Text | No | Supplier physical address |
| Supplier_Rating__c | Supplier Rating | Number(3,1) | No | Rating from 1.0 to 5.0 |

## Inventory__c

| API Name | Label | Type | Required | Description |
|----------|-------|------|----------|-------------|
| Name | Inventory Number | Auto Number | Auto | Auto-generated INV-{00000} |
| Product__c | Product | Lookup | Yes | Related product record |
| Current_Stock__c | Current Stock | Number | No | Real-time stock count |
| Stock_Status__c | Stock Status | Picklist | No | In Stock / Low Stock / Out of Stock |
| Last_Updated_Date__c | Last Updated Date | DateTime | No | Timestamp of last stock change |

## Purchase_Order__c

| API Name | Label | Type | Required | Description |
|----------|-------|------|----------|-------------|
| Name | Order Number | Auto Number | Auto | Auto-generated PO-{00000} |
| Supplier__c | Supplier | Lookup | Yes | Related supplier |
| Order_Date__c | Order Date | Date | Yes | Date order was placed |
| Expected_Delivery_Date__c | Expected Delivery Date | Date | No | Anticipated delivery date |
| Total_Amount__c | Total Amount | Currency | No | Sum of all line item totals |
| Status__c | Status | Picklist | Yes | Draft / Approved / Received / Cancelled |

## Purchase_Order_Item__c

| API Name | Label | Type | Required | Description |
|----------|-------|------|----------|-------------|
| Name | Item Number | Auto Number | Auto | Auto-generated POI-{00000} |
| Purchase_Order__c | Purchase Order | Master-Detail | Yes | Parent purchase order |
| Product__c | Product | Lookup | Yes | Product being ordered |
| Quantity__c | Quantity | Number | Yes | Number of units ordered |
| Unit_Price__c | Unit Price | Currency | Yes | Price per unit for this order |
| Line_Total__c | Line Total | Formula (Currency) | Auto | Quantity × Unit Price |

## Stock_Transaction__c

| API Name | Label | Type | Required | Description |
|----------|-------|------|----------|-------------|
| Name | Transaction Number | Auto Number | Auto | Auto-generated STX-{00000} |
| Product__c | Product | Lookup | Yes | Product being transacted |
| Transaction_Type__c | Transaction Type | Picklist | Yes | Stock In or Stock Out |
| Quantity__c | Quantity | Number | Yes | Number of units (must be > 0) |
| Transaction_Date__c | Transaction Date | DateTime | Yes | When transaction occurred |
| Remarks__c | Remarks | Text | No | Optional notes |
