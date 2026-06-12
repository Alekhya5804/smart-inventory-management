# User Guide — Smart Inventory Management System

## Getting Started

### Accessing the Application

1. Log in to Salesforce
2. Click the **App Launcher** (waffle icon) in the top-left
3. Search for **Smart Inventory Management**
4. Click to open the application

### Navigation

The app includes tabs for:
- **Products** — Manage your product catalog
- **Suppliers** — Manage supplier information
- **Inventory** — View real-time stock levels
- **Purchase Orders** — Create and manage purchase orders
- **Stock Transactions** — Record stock movements

---

## Managing Products

### Creating a Product

1. Navigate to the **Products** tab
2. Click **New**
3. Fill in required fields:
   - Product Name
   - Product Code (must be unique)
   - Unit Price (must be greater than zero)
   - Status (Active/Inactive)
4. Optionally set Category, Quantity Available, Reorder Level, and Description
5. Click **Save**

> An Inventory record is automatically created when you save a new product.

### Viewing Low Stock Products

1. Go to **Products** tab
2. Select the **Low Stock Products** list view
3. Products where quantity is at or below reorder level are displayed

---

## Managing Suppliers

### Creating a Supplier

1. Navigate to the **Suppliers** tab
2. Click **New**
3. Enter Supplier Name and Email (required)
4. Add Contact Person, Phone, Address, and Rating
5. Click **Save**

---

## Inventory Management

### Viewing Inventory

1. Navigate to the **Inventory** tab
2. View all inventory records with:
   - Current Stock levels
   - Stock Status (In Stock / Low Stock / Out of Stock)
   - Last Updated Date

> Inventory records are updated automatically when stock transactions occur.

---

## Purchase Orders

### Creating a Purchase Order

1. Navigate to **Purchase Orders** tab
2. Click **New**
3. Select a **Supplier** and set **Order Date**
4. Set **Expected Delivery Date** (optional)
5. Status defaults to **Draft**
6. Click **Save**

### Adding Line Items

1. Open the Purchase Order record
2. Scroll to the **Purchase Order Items** related list
3. Click **New**
4. Select a **Product**, enter **Quantity** and **Unit Price**
5. Click **Save**
6. The **Total Amount** on the PO updates automatically

### Approving a Purchase Order

1. Ensure at least one line item exists
2. Change **Status** to **Approved**
3. System validates that line items exist before allowing approval

### Receiving a Purchase Order

1. Open an **Approved** purchase order
2. Use the **Receive Purchase Order** action (or change status to Received)
3. System automatically creates **Stock In** transactions for all line items
4. Product quantities are updated

---

## Stock Transactions

### Recording Stock In

1. Navigate to **Stock Transactions** tab
2. Click **New**
3. Select the **Product**
4. Set Transaction Type to **Stock In**
5. Enter **Quantity** and optional **Remarks**
6. Click **Save**

### Recording Stock Out

1. Follow the same steps as Stock In
2. Set Transaction Type to **Stock Out**
3. System validates sufficient stock is available
4. If insufficient stock, an error message is displayed

---

## Low Stock Alerts

When a product's stock falls to or below its reorder level:
- The Inventory **Stock Status** changes to **Low Stock**
- An email notification is sent to the inventory manager
- The product appears in the **Low Stock Products** list view and report

---

## Tips

- Always set a **Reorder Level** on products to enable low-stock alerts
- Use **Draft** status for purchase orders until all items are added
- Stock transactions provide a complete audit trail of inventory movements
- Check the **Smart Inventory Dashboard** for a quick overview of KPIs
