# Business Requirements Document

## Project: Smart Inventory Management System

**Author:** Alekhya Ratnala  
**Version:** 1.0  
**Date:** June 2026

---

## 1. Executive Summary

The Smart Inventory Management System is a Salesforce CRM application designed to help businesses manage their product inventory, supplier relationships, and purchase order workflows. The system automates stock tracking, provides low-stock alerts, and maintains a complete audit trail of all stock movements.

## 2. Business Objectives

- Centralize product and supplier information in a single platform
- Automate inventory updates when stock transactions occur
- Prevent stockouts through automated reorder-level alerts
- Streamline purchase order creation, approval, and receiving
- Provide real-time visibility into inventory value and stock status
- Maintain audit trail of all stock movements

## 3. Functional Requirements

### 3.1 Product Management
- FR-001: Users shall create, read, update products with name, code, category, price, and stock levels
- FR-002: System shall enforce unique product codes
- FR-003: System shall prevent negative quantities and zero/negative unit prices
- FR-004: Products can be marked Active or Inactive

### 3.2 Supplier Management
- FR-005: Users shall manage supplier contact information and ratings
- FR-006: Suppliers shall be linkable to purchase orders

### 3.3 Inventory Management
- FR-007: System shall auto-create inventory records when products are created
- FR-008: Inventory stock status shall update automatically (In Stock, Low Stock, Out of Stock)
- FR-009: Last updated timestamp shall be maintained on every stock change

### 3.4 Purchase Order Management
- FR-010: Users shall create purchase orders in Draft status
- FR-011: Users shall add line items with product, quantity, and unit price
- FR-012: System shall auto-calculate line totals and PO total amount
- FR-013: Purchase orders cannot be approved without line items
- FR-014: Receiving a PO shall create Stock In transactions automatically
- FR-015: PO status workflow: Draft → Approved → Received (or Cancelled)

### 3.5 Stock Transaction Management
- FR-016: Users shall record Stock In and Stock Out transactions
- FR-017: Stock Out shall be blocked when insufficient stock is available
- FR-018: Stock transactions shall automatically update product and inventory quantities

### 3.6 Automation & Alerts
- FR-019: Email notification when stock falls below reorder level
- FR-020: Validation rules enforce data integrity at the field level
- FR-021: Apex triggers handle complex business logic with bulkification

### 3.7 Reporting & Dashboards
- FR-022: Low Stock Products report
- FR-023: Supplier Performance report
- FR-024: Inventory Summary report
- FR-025: Monthly Stock Transactions report
- FR-026: Purchase Orders by Status report
- FR-027: Dashboard with KPI components

## 4. Non-Functional Requirements

- NFR-001: Apex test coverage ≥ 85%
- NFR-002: All Apex code shall be bulkified for governor limit compliance
- NFR-003: System shall support Lightning Experience UI
- NFR-004: Role-based access via permission sets
- NFR-005: Deployable via Salesforce CLI (SFDX)

## 5. User Roles

| Role | Access Level | Permission Set |
|------|-------------|----------------|
| Inventory Manager | Full CRUD on all objects | Smart_Inventory_Manager |
| Inventory Viewer | Read-only access | Smart_Inventory_Viewer |
| System Admin | Full access + configuration | System Administrator profile |

## 6. Assumptions & Constraints

- Deployed on Salesforce Enterprise or Developer Edition
- Email deliverability configured in the org
- Single currency org (multi-currency not in scope for v1.0)
