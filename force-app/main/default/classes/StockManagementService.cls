/**
 * @description Core service for inventory stock operations, status updates, and low-stock alerts.
 * @author Alekhya Ratnala
 */
public with sharing class StockManagementService {

  public class StockManagementException extends Exception {}

  /**
   * @description Processes stock transactions and updates product and inventory records.
   */
  public static void processStockTransactions(List<Stock_Transaction__c> transactions) {
    if (transactions == null || transactions.isEmpty()) {
      return;
    }

    Set<Id> productIds = new Set<Id>();
    for (Stock_Transaction__c txn : transactions) {
      if (txn.Product__c != null) {
        productIds.add(txn.Product__c);
      }
    }

    if (productIds.isEmpty()) {
      return;
    }

    Map<Id, Product__c> productMap = new Map<Id, Product__c>(
      [
        SELECT Id, Name, Quantity_Available__c, Reorder_Level__c, Status__c
        FROM Product__c
        WHERE Id IN :productIds
        FOR UPDATE
      ]
    );

    Map<Id, Inventory__c> inventoryByProduct = getOrCreateInventoryMap(productIds);
    List<Product__c> productsToUpdate = new List<Product__c>();
    List<Inventory__c> inventoriesToUpdate = new List<Inventory__c>();
    List<Product__c> lowStockProducts = new List<Product__c>();

    for (Stock_Transaction__c txn : transactions) {
      Product__c product = productMap.get(txn.Product__c);
      if (product == null || txn.Quantity__c == null) {
        continue;
      }

      Decimal currentQty =
        product.Quantity_Available__c != null ? product.Quantity_Available__c : 0;
      Decimal newQty = currentQty;

      if (txn.Transaction_Type__c == 'Stock In') {
        newQty = currentQty + txn.Quantity__c;
      } else if (txn.Transaction_Type__c == 'Stock Out') {
        if (currentQty < txn.Quantity__c) {
          throw new StockManagementException(
            'Insufficient stock for product: ' +
              product.Name +
              '. Available: ' +
              currentQty +
              ', Requested: ' +
              txn.Quantity__c
          );
        }
        newQty = currentQty - txn.Quantity__c;
      }

      product.Quantity_Available__c = newQty;
      productsToUpdate.add(product);

      Inventory__c inventory = inventoryByProduct.get(product.Id);
      if (inventory != null) {
        inventory.Current_Stock__c = newQty;
        inventory.Last_Updated_Date__c = System.now();
        inventory.Stock_Status__c = determineStockStatus(
          newQty,
          product.Reorder_Level__c
        );
        inventoriesToUpdate.add(inventory);

        if (inventory.Stock_Status__c == 'Low Stock') {
          lowStockProducts.add(product);
        }
      }
    }

    try {
      if (!productsToUpdate.isEmpty()) {
        update productsToUpdate;
      }
      if (!inventoriesToUpdate.isEmpty()) {
        update inventoriesToUpdate;
      }
      if (!lowStockProducts.isEmpty()) {
        sendLowStockAlerts(lowStockProducts);
      }
    } catch (DmlException ex) {
      throw new StockManagementException(
        'Failed to update inventory: ' + ex.getDmlMessage(0)
      );
    }
  }

  /**
   * @description Updates stock status on inventory records based on product quantities.
   */
  public static void updateStockStatus(Set<Id> productIds) {
    if (productIds == null || productIds.isEmpty()) {
      return;
    }

    Map<Id, Product__c> products = new Map<Id, Product__c>(
      [
        SELECT Id, Quantity_Available__c, Reorder_Level__c
        FROM Product__c
        WHERE Id IN :productIds
      ]
    );

    List<Inventory__c> inventories = [
      SELECT Id, Product__c, Current_Stock__c, Stock_Status__c, Last_Updated_Date__c
      FROM Inventory__c
      WHERE Product__c IN :productIds
    ];

    List<Inventory__c> toUpdate = new List<Inventory__c>();
    for (Inventory__c inv : inventories) {
      Product__c product = products.get(inv.Product__c);
      if (product == null) {
        continue;
      }

      Decimal stock =
        product.Quantity_Available__c != null ? product.Quantity_Available__c : 0;
      inv.Current_Stock__c = stock;
      inv.Stock_Status__c = determineStockStatus(stock, product.Reorder_Level__c);
      inv.Last_Updated_Date__c = System.now();
      toUpdate.add(inv);
    }

    if (!toUpdate.isEmpty()) {
      update toUpdate;
    }
  }

  /**
   * @description Creates inventory records for newly inserted products.
   */
  public static void createInventoryForProducts(List<Product__c> products) {
    List<Inventory__c> inventories = new List<Inventory__c>();

    for (Product__c product : products) {
      Decimal stock =
        product.Quantity_Available__c != null ? product.Quantity_Available__c : 0;
      inventories.add(
        new Inventory__c(
          Product__c = product.Id,
          Current_Stock__c = stock,
          Stock_Status__c = determineStockStatus(stock, product.Reorder_Level__c),
          Last_Updated_Date__c = System.now()
        )
      );
    }

    if (!inventories.isEmpty()) {
      insert inventories;
    }
  }

  /**
   * @description Sends email notifications when products fall below reorder level.
   */
  public static void sendLowStockAlerts(List<Product__c> products) {
    if (products == null || products.isEmpty()) {
      return;
    }

    List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
    String adminEmail = UserInfo.getUserEmail();

    for (Product__c product : products) {
      Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
      mail.setToAddresses(new List<String>{ adminEmail });
      mail.setSubject('Low Stock Alert: ' + product.Name);
      mail.setPlainTextBody(
        'Product "' +
          product.Name +
          '" has fallen below the reorder level.\n\n' +
          'Current Quantity: ' +
          product.Quantity_Available__c +
          '\n' +
          'Reorder Level: ' +
          product.Reorder_Level__c +
          '\n\n' +
          'Please create a purchase order to replenish stock.'
      );
      emails.add(mail);
    }

    if (!emails.isEmpty() && !Test.isRunningTest()) {
      Messaging.sendEmail(emails);
    }
  }

  public static String determineStockStatus(Decimal currentStock, Decimal reorderLevel) {
    Decimal stock = currentStock != null ? currentStock : 0;
    Decimal threshold = reorderLevel != null ? reorderLevel : 0;

    if (stock <= 0) {
      return 'Out of Stock';
    }
    if (stock <= threshold) {
      return 'Low Stock';
    }
    return 'In Stock';
  }

  private static Map<Id, Inventory__c> getOrCreateInventoryMap(Set<Id> productIds) {
    Map<Id, Inventory__c> result = new Map<Id, Inventory__c>();

    for (Inventory__c inv : [
      SELECT Id, Product__c, Current_Stock__c, Stock_Status__c, Last_Updated_Date__c
      FROM Inventory__c
      WHERE Product__c IN :productIds
    ]) {
      result.put(inv.Product__c, inv);
    }

    List<Inventory__c> toInsert = new List<Inventory__c>();
    for (Id productId : productIds) {
      if (!result.containsKey(productId)) {
        Inventory__c newInv = new Inventory__c(
          Product__c = productId,
          Current_Stock__c = 0,
          Stock_Status__c = 'Out of Stock',
          Last_Updated_Date__c = System.now()
        );
        toInsert.add(newInv);
      }
    }

    if (!toInsert.isEmpty()) {
      insert toInsert;
      for (Inventory__c inv : toInsert) {
        result.put(inv.Product__c, inv);
      }
    }

    return result;
  }
}
