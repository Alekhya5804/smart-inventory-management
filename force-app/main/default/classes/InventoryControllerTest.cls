@IsTest
private class InventoryControllerTest {
  @TestSetup
  static void setupData() {
    TestDataFactory.createSupplier('Acme Supplies');
    TestDataFactory.createProduct('Keyboard', 'KEY-001', 79.99);
    Product__c lowStock = TestDataFactory.createProduct('Cable', 'CAB-001', 9.99);
    lowStock.Quantity_Available__c = 3;
    lowStock.Reorder_Level__c = 10;
    update lowStock;
  }

  @IsTest
  static void testGetInventorySummary() {
    Test.startTest();
    InventoryController.InventorySummary summary = InventoryController.getInventorySummary();
    Test.stopTest();

    System.assertNotEquals(null, summary);
    System.assert(summary.totalProducts >= 2);
    System.assert(summary.totalSuppliers >= 1);
    System.assert(summary.lowStockCount >= 1);
    System.assert(summary.inventoryValue > 0);
  }

  @IsTest
  static void testGetLowStockProducts() {
    Test.startTest();
    List<Product__c> lowStock = InventoryController.getLowStockProducts();
    Test.stopTest();

    System.assert(lowStock.size() >= 1);
  }

  @IsTest
  static void testCalculateInventoryValue() {
    Test.startTest();
    Decimal value = InventoryController.calculateInventoryValue();
    Test.stopTest();

    System.assert(value > 0);
  }

  @IsTest
  static void testGetInventoryRecords() {
    Test.startTest();
    List<Inventory__c> records = InventoryController.getInventoryRecords();
    Test.stopTest();

    System.assert(records.size() >= 2);
  }
}
