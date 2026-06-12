/**
 * @description Factory class for creating test data across the inventory management system.
 */
@IsTest
public class TestDataFactory {
  public static Supplier__c createSupplier(String name) {
    Supplier__c supplier = new Supplier__c(
      Name = name,
      Contact_Person__c = 'Test Contact',
      Email__c = name.replace(' ', '').toLowerCase() + '@supplier.com',
      Phone__c = '555-0100',
      Address__c = '123 Test Street',
      Supplier_Rating__c = 4.5
    );
    insert supplier;
    return supplier;
  }

  public static Product__c createProduct(String name, String code, Decimal unitPrice) {
    Product__c product = new Product__c(
      Name = name,
      Product_Code__c = code,
      Category__c = 'Electronics',
      Unit_Price__c = unitPrice,
      Quantity_Available__c = 100,
      Reorder_Level__c = 10,
      Description__c = 'Test product description',
      Status__c = 'Active'
    );
    insert product;
    return product;
  }

  public static Purchase_Order__c createPurchaseOrder(Id supplierId, String status) {
    Purchase_Order__c po = new Purchase_Order__c(
      Supplier__c = supplierId,
      Order_Date__c = Date.today(),
      Expected_Delivery_Date__c = Date.today().addDays(7),
      Status__c = status
    );
    insert po;
    return po;
  }

  public static Purchase_Order_Item__c createPurchaseOrderItem(
    Id purchaseOrderId,
    Id productId,
    Decimal quantity,
    Decimal unitPrice
  ) {
    Purchase_Order_Item__c item = new Purchase_Order_Item__c(
      Purchase_Order__c = purchaseOrderId,
      Product__c = productId,
      Quantity__c = quantity,
      Unit_Price__c = unitPrice
    );
    insert item;
    return item;
  }

  public static Stock_Transaction__c createStockTransaction(
    Id productId,
    String transactionType,
    Decimal quantity
  ) {
    Stock_Transaction__c txn = new Stock_Transaction__c(
      Product__c = productId,
      Transaction_Type__c = transactionType,
      Quantity__c = quantity,
      Transaction_Date__c = System.now(),
      Remarks__c = 'Test transaction'
    );
    insert txn;
    return txn;
  }
}
