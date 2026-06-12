@IsTest
private class PurchaseOrderControllerTest {
  static Supplier__c supplier;
  static Product__c product;

  @TestSetup
  static void setupData() {
    supplier = TestDataFactory.createSupplier('Global Parts Inc');
    product = TestDataFactory.createProduct('Monitor', 'MON-001', 299.99);
  }

  @IsTest
  static void testRecalculatePurchaseOrderTotals() {
    Supplier__c sup = [SELECT Id FROM Supplier__c LIMIT 1];
    Product__c prod = [SELECT Id FROM Product__c LIMIT 1];
    Purchase_Order__c po = TestDataFactory.createPurchaseOrder(sup.Id, 'Draft');
    TestDataFactory.createPurchaseOrderItem(po.Id, prod.Id, 5, 299.99);

    Test.startTest();
    PurchaseOrderController.recalculatePurchaseOrderTotals(new Set<Id>{ po.Id });
    Test.stopTest();

    po = [SELECT Total_Amount__c FROM Purchase_Order__c WHERE Id = :po.Id];
    System.assertEquals(1499.95, po.Total_Amount__c);
  }

  @IsTest
  static void testApprovePurchaseOrder() {
    Supplier__c sup = [SELECT Id FROM Supplier__c LIMIT 1];
    Product__c prod = [SELECT Id FROM Product__c LIMIT 1];
    Purchase_Order__c po = TestDataFactory.createPurchaseOrder(sup.Id, 'Draft');
    TestDataFactory.createPurchaseOrderItem(po.Id, prod.Id, 2, 299.99);

    Test.startTest();
    Purchase_Order__c approved = PurchaseOrderController.approvePurchaseOrder(po.Id);
    Test.stopTest();

    System.assertEquals('Approved', approved.Status__c);
  }

  @IsTest
  static void testApproveWithoutItemsFails() {
    Supplier__c sup = [SELECT Id FROM Supplier__c LIMIT 1];
    Purchase_Order__c po = TestDataFactory.createPurchaseOrder(sup.Id, 'Draft');

    Boolean exceptionThrown = false;
    Test.startTest();
    try {
      PurchaseOrderController.approvePurchaseOrder(po.Id);
    } catch (AuraHandledException ex) {
      exceptionThrown = true;
    }
    Test.stopTest();

    System.assert(exceptionThrown, 'Should fail when no line items exist');
  }

  @IsTest
  static void testReceivePurchaseOrder() {
    Supplier__c sup = [SELECT Id FROM Supplier__c LIMIT 1];
    Product__c prod = [SELECT Id, Quantity_Available__c FROM Product__c LIMIT 1];
    Decimal initialQty = prod.Quantity_Available__c;

    Purchase_Order__c po = TestDataFactory.createPurchaseOrder(sup.Id, 'Draft');
    TestDataFactory.createPurchaseOrderItem(po.Id, prod.Id, 10, 299.99);
    PurchaseOrderController.approvePurchaseOrder(po.Id);

    Test.startTest();
    Purchase_Order__c received = PurchaseOrderController.receivePurchaseOrder(po.Id);
    Test.stopTest();

    System.assertEquals('Received', received.Status__c);
    prod = [SELECT Quantity_Available__c FROM Product__c WHERE Id = :prod.Id];
    System.assertEquals(initialQty + 10, prod.Quantity_Available__c);
  }

  @IsTest
  static void testGetRecentPurchaseOrders() {
    Supplier__c sup = [SELECT Id FROM Supplier__c LIMIT 1];
    TestDataFactory.createPurchaseOrder(sup.Id, 'Draft');

    Test.startTest();
    List<Purchase_Order__c> orders = PurchaseOrderController.getRecentPurchaseOrders();
    Test.stopTest();

    System.assert(orders.size() >= 1);
  }

  @IsTest
  static void testCannotApproveNonDraftOrder() {
    Supplier__c sup = [SELECT Id FROM Supplier__c LIMIT 1];
    Product__c prod = [SELECT Id FROM Product__c LIMIT 1];
    Purchase_Order__c po = TestDataFactory.createPurchaseOrder(sup.Id, 'Draft');
    TestDataFactory.createPurchaseOrderItem(po.Id, prod.Id, 1, 100);
    PurchaseOrderController.approvePurchaseOrder(po.Id);

    Boolean exceptionThrown = false;
    Test.startTest();
    try {
      PurchaseOrderController.approvePurchaseOrder(po.Id);
    } catch (AuraHandledException ex) {
      exceptionThrown = true;
    }
    Test.stopTest();

    System.assert(exceptionThrown);
  }
}
