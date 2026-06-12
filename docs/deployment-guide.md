# Deployment Guide

## Prerequisites

- [Salesforce CLI](https://developer.salesforce.com/tools/sfdxcli) (sf CLI) installed
- A Salesforce Developer, Sandbox, or Production org
- Git (optional, for version control)

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/your-username/smart-inventory-management.git
cd smart-inventory-management
```

### 2. Authenticate with Salesforce

**Developer Org (scratch org):**
```bash
sf org login web --alias my-dev-org
sf org create scratch --definition-file config/project-scratch-def.json --alias sims-scratch --set-default
```

**Existing Org (sandbox/production):**
```bash
sf org login web --alias my-sandbox --instance-url https://test.salesforce.com
```

### 3. Deploy Metadata

```bash
sf project deploy start --source-dir force-app
```

### 4. Run Apex Tests

```bash
sf apex run test --test-level RunLocalTests --result-format human --code-coverage
```

Expected: All tests pass with ≥ 85% code coverage.

### 5. Assign Permission Sets

```bash
sf org assign permset --name Smart_Inventory_Manager --target-org my-sandbox
```

### 6. Post-Deployment Setup

1. **Assign Lightning App**: Setup → App Manager → Smart Inventory Management → Assign to profiles
2. **Create Reports**: Follow `docs/reports-dashboards.md` to create reports in the org
3. **Create Dashboard**: Build the Smart Inventory Dashboard using the report components
4. **Configure Email**: Setup → Email Administration → Deliverability → Set to "All Email"
5. **Create Flows** (optional): Follow `docs/flows-documentation.md` if you prefer Flow-based automation over Apex

---

## Deployment Options

### Validate Only (Check-only)

```bash
sf project deploy start --source-dir force-app --dry-run
```

### Deploy Specific Components

```bash
sf project deploy start --metadata ApexClass:StockManagementService,ApexClass:InventoryController
```

### Deploy with Tests

```bash
sf project deploy start --source-dir force-app --test-level RunSpecifiedTests --tests StockManagementServiceTest InventoryControllerTest PurchaseOrderControllerTest TriggerHandlerTest
```

---

## CI/CD Pipeline (GitHub Actions Example)

```yaml
name: Salesforce CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Salesforce CLI
        run: npm install -g @salesforce/cli

      - name: Authenticate
        run: sf org login jwt --client-id ${{ secrets.SF_CLIENT_ID }} --jwt-key-file server.key --username ${{ secrets.SF_USERNAME }} --alias ci-org

      - name: Deploy
        run: sf project deploy start --source-dir force-app --test-level RunLocalTests --target-org ci-org
```

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Deployment fails on validation rules | Ensure custom objects deploy before validation rules |
| Test failures on stock transactions | Check trigger execution order; ensure test data has sufficient stock |
| Permission errors | Assign `Smart_Inventory_Manager` permission set |
| Email alerts not sending | Check email deliverability settings in Setup |
| Master-Detail deploy error | Deploy `Purchase_Order__c` before `Purchase_Order_Item__c` |

---

## Package Structure

```
force-app/main/default/
├── applications/     # Lightning App
├── classes/          # Apex classes + tests
├── objects/          # Custom objects, fields, validation rules, list views
├── permissionsets/   # Permission sets
├── tabs/             # Custom tabs
└── triggers/         # Apex triggers
```

## API Version

This project uses **API v62.0** (Winter '25). Update `sfdx-project.json` and class meta.xml files if deploying to an older org.
