# Smart Inventory Management System

A production-ready Salesforce application for managing products, suppliers, inventory, purchase orders, stock transactions, and automated low-stock alerts.

**Author:** [Alekhya Ratnala](https://github.com/alekhyaratnala)

---

## Features

- **Product Management** — Catalog with categories, pricing, stock levels, and reorder thresholds
- **Supplier Management** — Contact details, ratings, and purchase order relationships
- **Inventory Tracking** — Real-time stock levels with automatic status updates (In Stock / Low Stock / Out of Stock)
- **Purchase Orders** — Full lifecycle from Draft → Approved → Received with auto-calculated totals
- **Stock Transactions** — Stock In/Out with automatic inventory updates and audit trail
- **Automated Alerts** — Email notifications when stock falls below reorder level
- **Reports & Dashboards** — Low stock, supplier performance, inventory summary, and more
- **Security** — Permission sets for manager and viewer roles with field-level security

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Platform | Salesforce Lightning (API v62.0) |
| Backend | Apex, SOQL, Triggers |
| Automation | Validation Rules, Flows (documented), Email Alerts |
| Frontend | Lightning App, Custom Tabs, List Views |
| Testing | Apex Test Classes (85%+ coverage) |
| Deployment | Salesforce CLI (SFDX) |

## Project Structure

```
smart-inventory-management/
├── config/
│   └── project-scratch-def.json      # Scratch org definition
├── docs/
│   ├── architecture.md               # System architecture
│   ├── object-relationships.md       # ERD diagram
│   ├── field-definitions.md          # All field specs
│   ├── business-requirements.md      # BRD
│   ├── flows-documentation.md        # Flow specifications
│   ├── reports-dashboards.md         # Report & dashboard guide
│   ├── user-guide.md                 # End-user documentation
│   ├── deployment-guide.md           # Deployment instructions
│   └── security.md                   # Security configuration
├── force-app/main/default/
│   ├── applications/                 # Lightning App
│   ├── classes/                      # Apex classes & tests
│   │   ├── InventoryController.cls
│   │   ├── PurchaseOrderController.cls
│   │   ├── StockManagementService.cls
│   │   ├── ProductTriggerHandler.cls
│   │   ├── PurchaseOrderTriggerHandler.cls
│   │   ├── StockTransactionTriggerHandler.cls
│   │   ├── TestDataFactory.cls
│   │   └── *Test.cls (4 test classes)
│   ├── objects/                      # 6 custom objects
│   │   ├── Product__c/
│   │   ├── Supplier__c/
│   │   ├── Inventory__c/
│   │   ├── Purchase_Order__c/
│   │   ├── Purchase_Order_Item__c/
│   │   └── Stock_Transaction__c/
│   ├── permissionsets/               # Security permission sets
│   ├── tabs/                         # Custom tabs
│   └── triggers/                     # 4 Apex triggers
├── sfdx-project.json
└── README.md
```

## Custom Objects

| Object | Purpose |
|--------|---------|
| `Product__c` | Product catalog with pricing and stock levels |
| `Supplier__c` | Supplier contact and rating information |
| `Inventory__c` | Real-time inventory tracking per product |
| `Purchase_Order__c` | Purchase order header with status workflow |
| `Purchase_Order_Item__c` | PO line items with auto-calculated totals |
| `Stock_Transaction__c` | Stock In/Out transaction audit trail |

## Apex Classes

| Class | Purpose |
|-------|---------|
| `StockManagementService` | Core inventory logic, stock updates, low-stock alerts |
| `InventoryController` | Dashboard metrics and inventory queries (LWC-ready) |
| `PurchaseOrderController` | PO approval, receiving, and total calculation |
| `ProductTriggerHandler` | Auto-create inventory, sync stock status |
| `PurchaseOrderTriggerHandler` | PO validation and total recalculation |
| `StockTransactionTriggerHandler` | Process stock transactions |

## Quick Start

```bash
# Clone and deploy
git clone https://github.com/your-username/smart-inventory-management.git
cd smart-inventory-management

# Authenticate
sf org login web --alias my-org

# Deploy
sf project deploy start --source-dir force-app

# Run tests
sf apex run test --test-level RunLocalTests --result-format human --code-coverage

# Assign permissions
sf org assign permset --name Smart_Inventory_Manager
```

See [Deployment Guide](docs/deployment-guide.md) for detailed instructions.

## Validation Rules

- Quantity cannot be negative (Product, Inventory, Stock Transaction)
- Unit Price must be greater than zero (Product)
- Purchase Order cannot be approved without line items
- PO line item quantity must be positive

## Test Coverage

| Test Class | Coverage Target |
|-----------|----------------|
| `StockManagementServiceTest` | Stock in/out, alerts, bulk operations |
| `InventoryControllerTest` | Dashboard metrics, low stock queries |
| `PurchaseOrderControllerTest` | PO approval, receiving, total calculation |
| `TriggerHandlerTest` | Trigger validation and automation |

## Documentation

| Document | Description |
|----------|-------------|
| [Architecture](docs/architecture.md) | System design and patterns |
| [Object Relationships](docs/object-relationships.md) | ERD and relationship map |
| [Field Definitions](docs/field-definitions.md) | Complete field reference |
| [Business Requirements](docs/business-requirements.md) | Functional requirements |
| [Flows](docs/flows-documentation.md) | Automation specifications |
| [Reports & Dashboards](docs/reports-dashboards.md) | Reporting guide |
| [User Guide](docs/user-guide.md) | End-user instructions |
| [Deployment Guide](docs/deployment-guide.md) | Setup and CI/CD |
| [Security](docs/security.md) | Permission sets and access control |

## License

This project is created for portfolio and educational purposes.

---

**Built by Alekhya Ratnala** — Aspiring Software Engineer & Salesforce Developer
