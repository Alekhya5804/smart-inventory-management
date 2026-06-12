@IsTest
private class StockManagementServiceTest {
  @TestSetup
  static void setupData() {
    TestDataFactory.createProduct('Laptop', 'LAP-001', 999.99);
    TestDataFactory.createProduct('Mouse', 'MOU-001', 29.99);
  }

  @IsTest
  static void testCreateInventoryForProducts() {
    Product__c product = [
      SELECT Id
      FROM Product__c
      WHERE Product_Code__c = 'LAP-001'
      LIMIT 1
    ];
    List<Inventory__c> inventories = [
      SELECT Id, Product__c, Current_Stock__c
      FROM Inventory__c
      WHERE Product__c = :product.Id
    ];
    System.assertEquals(1, inventories.size(), 'Inventory should be auto-created');
    System.assertEquals(100, inventories[0].Current_Stock__c);
  }

  @IsTest
  static void testStockInTransaction() {
    Product__c product = [
      SELECT Id, Quantity_Available__c
      FROM Product__c
      WHERE Product_Code__c = 'MOU-001'
      LIMIT 1
    ];

    Test.startTest();
    TestDataFactory.createStockTransaction(product.Id, 'Stock In', 50);
    Test.stopTest();

    product = [SELECT Quantity_Available__c FROM Product__c WHERE Id = :product.Id];
    System.assertEquals(150, product.Quantity_Available__c);
  }

  @IsTest
  static void testStockOutTransaction() {
    Product__c product = [
      SELECT Id
      FROM Product__c
      WHERE Product_Code__c = 'LAP-001'
      LIMIT 1
    ];

    Test.startTest();
    TestDataFactory.createStockTransaction(product.Id, 'Stock Out', 30);
    Test.stopTest();

    product = [SELECT Quantity_Available__c FROM Product__c WHERE Id = :product.Id];
    System.assertEquals(70, product.Quantity_Available__c);
  }

  @IsTest
  static void testInsufficientStockThrowsError() {
    Product__c product = [
      SELECT Id
      FROM Product__c
      WHERE Product_Code__c = 'MOU-001'
      LIMIT 1
    ];

    Boolean exceptionThrown = false;
    Test.startTest();
    try {
      TestDataFactory.createStockTransaction(product.Id, 'Stock Out', 500);
    } catch (Exception ex) {
      exceptionThrown = true;
    }
    Test.stopTest();

    System.assert(exceptionThrown, 'Should throw error for insufficient stock');
  }

  @IsTest
  static void testDetermineStockStatus() {
    System.assertEquals('Out of Stock', StockManagementService.determineStockStatus(0, 10));
    System.assertEquals('Low Stock', StockManagementService.determineStockStatus(5, 10));
    System.assertEquals('In Stock', StockManagementService.determineStockStatus(50, 10));
  }

  @IsTest
  static void testUpdateStockStatus() {
    Product__c product = [
      SELECT Id
      FROM Product__c
      WHERE Product_Code__c = 'LAP-001'
      LIMIT 1
    ];
    product.Quantity_Available__c = 5;
    update product;

    Inventory__c inv = [
      SELECT Stock_Status__c
      FROM Inventory__c
      WHERE Product__c = :product.Id
      LIMIT 1
    ];
    System.assertEquals('Low Stock', inv.Stock_Status__c);
  }

  @IsTest
  static void testLowStockAlert() {
    Product__c product = [
      SELECT Id, Name, Quantity_Available__c, Reorder_Level__c
      FROM Product__c
      WHERE Product_Code__c = 'MOU-001'
      LIMIT 1
    ];
    product.Quantity_Available__c = 5;
    product.Reorder_Level__c = 10;

    Test.startTest();
    StockManagementService.sendLowStockAlerts(new List<Product__c>{ product });
    Test.stopTest();

    System.assert(true, 'Low stock alert executed without error');
  }

  @IsTest
  static void testBulkStockTransactions() {
    List<Product__c> products = [SELECT Id FROM Product__c];
    List<Stock_Transaction__c> transactions = new List<Stock_Transaction__c>();

    for (Product__c product : products) {
      transactions.add(
        new Stock_Transaction__c(
          Product__c = product.Id,
          Transaction_Type__c = 'Stock In',
          Quantity__c = 10,
          Transaction_Date__c = System.now()
        )
      );
    }

    Test.startTest();
    insert transactions;
    Test.stopTest();

    System.assertEquals(2, [SELECT COUNT() FROM Stock_Transaction__c]);
  }
}
