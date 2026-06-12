/**
 * @description Handler for Product__c trigger events.
 */
public with sharing class ProductTriggerHandler {
  private static Boolean isExecuting = false;

  public static void handleAfterInsert(List<Product__c> newProducts) {
    if (isExecuting || newProducts.isEmpty()) {
      return;
    }
    isExecuting = true;
    try {
      StockManagementService.createInventoryForProducts(newProducts);
    } finally {
      isExecuting = false;
    }
  }

  public static void handleAfterUpdate(
    List<Product__c> newProducts,
    Map<Id, Product__c> oldMap
  ) {
    if (isExecuting) {
      return;
    }

    Set<Id> productIds = new Set<Id>();
    for (Product__c product : newProducts) {
      Product__c oldProduct = oldMap.get(product.Id);
      if (
        product.Quantity_Available__c != oldProduct.Quantity_Available__c ||
        product.Reorder_Level__c != oldProduct.Reorder_Level__c
      ) {
        productIds.add(product.Id);
      }
    }

    if (!productIds.isEmpty()) {
      isExecuting = true;
      try {
        StockManagementService.updateStockStatus(productIds);
      } finally {
        isExecuting = false;
      }
    }
  }
}
