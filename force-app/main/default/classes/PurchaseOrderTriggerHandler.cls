/**
 * @description Handler for Purchase_Order__c and Purchase_Order_Item__c trigger events.
 */
public with sharing class PurchaseOrderTriggerHandler {
  private static Boolean isExecuting = false;

  public static void handleBeforeUpdate(
    List<Purchase_Order__c> newOrders,
    Map<Id, Purchase_Order__c> oldMap
  ) {
    for (Purchase_Order__c po : newOrders) {
      Purchase_Order__c oldPo = oldMap.get(po.Id);
      if (po.Status__c == 'Approved' && oldPo.Status__c != 'Approved') {
        if (po.Total_Amount__c == null || po.Total_Amount__c <= 0) {
          po.Status__c.addError(
            'Purchase Order cannot be approved without line items.'
          );
        }
      }
    }
  }

  public static void handleItemAfterChange(List<Purchase_Order_Item__c> items) {
    if (isExecuting || items.isEmpty()) {
      return;
    }

    Set<Id> poIds = new Set<Id>();
    for (Purchase_Order_Item__c item : items) {
      if (item.Purchase_Order__c != null) {
        poIds.add(item.Purchase_Order__c);
      }
    }

    if (!poIds.isEmpty()) {
      isExecuting = true;
      try {
        PurchaseOrderController.recalculatePurchaseOrderTotals(poIds);
      } finally {
        isExecuting = false;
      }
    }
  }

  public static void handleItemAfterDelete(List<Purchase_Order_Item__c> items) {
    handleItemAfterChange(items);
  }
}
