@IsTest
private class TriggerHandlerTest {
  @IsTest
  static void testPurchaseOrderBeforeUpdateValidation() {
    Supplier__c supplier = TestDataFactory.createSupplier('Trigger Test Supplier');
    Purchase_Order__c po = TestDataFactory.createPurchaseOrder(supplier.Id, 'Draft');

    Boolean exceptionThrown = false;
    Test.startTest();
    try {
      po.Status__c = 'Approved';
      update po;
    } catch (DmlException ex) {
      exceptionThrown = true;
    }
    Test.stopTest();

    System.assert(exceptionThrown, 'Should block approval without items');
  }

  @IsTest
  static void testPurchaseOrderItemTriggersTotalRecalc() {
    Supplier__c supplier = TestDataFactory.createSupplier('PO Item Supplier');
    Product__c product = TestDataFactory.createProduct('Router', 'ROU-001', 149.99);
    Purchase_Order__c po = TestDataFactory.createPurchaseOrder(supplier.Id, 'Draft');

    Test.startTest();
    TestDataFactory.createPurchaseOrderItem(po.Id, product.Id, 3, 149.99);
    Test.stopTest();

    po = [SELECT Total_Amount__c FROM Purchase_Order__c WHERE Id = :po.Id];
    System.assertEquals(449.97, po.Total_Amount__c);
  }

  @IsTest
  static void testProductTriggerCreatesInventory() {
    Test.startTest();
    Product__c product = TestDataFactory.createProduct('Tablet', 'TAB-001', 499.99);
    Test.stopTest();

    Integer invCount = [SELECT COUNT() FROM Inventory__c WHERE Product__c = :product.Id];
    System.assertEquals(1, invCount);
  }
}
