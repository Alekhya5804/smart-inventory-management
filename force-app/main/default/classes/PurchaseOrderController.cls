/**
 * @description Controller for purchase order lifecycle management.
 * @author Alekhya Ratnala
 */
public with sharing class PurchaseOrderController {

  public class PurchaseOrderException extends Exception {}

  /**
   * @description Approves a draft purchase order after validating line items exist.
   */
  @AuraEnabled
  public static Purchase_Order__c approvePurchaseOrder(Id purchaseOrderId) {
    try {
      Purchase_Order__c po = [
        SELECT Id, Status__c, Total_Amount__c
        FROM Purchase_Order__c
        WHERE Id = :purchaseOrderId
        FOR UPDATE
      ];

      if (po.Status__c != 'Draft') {
        throw new PurchaseOrderException(
          'Only Draft purchase orders can be approved. Current status: ' + po.Status__c
        );
      }

      recalculatePurchaseOrderTotals(new Set<Id>{ purchaseOrderId });

      po = [
        SELECT Id, Status__c, Total_Amount__c
        FROM Purchase_Order__c
        WHERE Id = :purchaseOrderId
      ];

      if (po.Total_Amount__c == null || po.Total_Amount__c <= 0) {
        throw new PurchaseOrderException(
          'Purchase Order cannot be approved without line items.'
        );
      }

      po.Status__c = 'Approved';
      update po;
      return po;
    } catch (PurchaseOrderException ex) {
      throw new AuraHandledException(ex.getMessage());
    } catch (Exception ex) {
      throw new AuraHandledException('Error approving purchase order: ' + ex.getMessage());
    }
  }

  /**
   * @description Marks purchase order as received and creates stock-in transactions.
   */
  @AuraEnabled
  public static Purchase_Order__c receivePurchaseOrder(Id purchaseOrderId) {
    try {
      Purchase_Order__c po = [
        SELECT Id, Status__c
        FROM Purchase_Order__c
        WHERE Id = :purchaseOrderId
        FOR UPDATE
      ];

      if (po.Status__c != 'Approved') {
        throw new PurchaseOrderException(
          'Only Approved purchase orders can be received.'
        );
      }

      List<Purchase_Order_Item__c> items = [
        SELECT Id, Product__c, Quantity__c
        FROM Purchase_Order_Item__c
        WHERE Purchase_Order__c = :purchaseOrderId
      ];

      if (items.isEmpty()) {
        throw new PurchaseOrderException('No line items found on this purchase order.');
      }

      List<Stock_Transaction__c> transactions = new List<Stock_Transaction__c>();
      for (Purchase_Order_Item__c item : items) {
        transactions.add(
          new Stock_Transaction__c(
            Product__c = item.Product__c,
            Transaction_Type__c = 'Stock In',
            Quantity__c = item.Quantity__c,
            Transaction_Date__c = System.now(),
            Remarks__c = 'Received from PO: ' + purchaseOrderId
          )
        );
      }

      insert transactions;
      po.Status__c = 'Received';
      update po;
      return po;
    } catch (PurchaseOrderException ex) {
      throw new AuraHandledException(ex.getMessage());
    } catch (Exception ex) {
      throw new AuraHandledException('Error receiving purchase order: ' + ex.getMessage());
    }
  }

  /**
   * @description Recalculates total amount for purchase orders from line items.
   */
  public static void recalculatePurchaseOrderTotals(Set<Id> purchaseOrderIds) {
    if (purchaseOrderIds == null || purchaseOrderIds.isEmpty()) {
      return;
    }

    Map<Id, Decimal> totalsByPo = new Map<Id, Decimal>();
    for (Id poId : purchaseOrderIds) {
      totalsByPo.put(poId, 0);
    }

    for (AggregateResult ar : [
      SELECT Purchase_Order__c poId, SUM(Line_Total__c) total
      FROM Purchase_Order_Item__c
      WHERE Purchase_Order__c IN :purchaseOrderIds
      GROUP BY Purchase_Order__c
    ]) {
      totalsByPo.put((Id) ar.get('poId'), (Decimal) ar.get('total'));
    }

    List<Purchase_Order__c> ordersToUpdate = new List<Purchase_Order__c>();
    for (Id poId : purchaseOrderIds) {
      ordersToUpdate.add(
        new Purchase_Order__c(Id = poId, Total_Amount__c = totalsByPo.get(poId))
      );
    }

    if (!ordersToUpdate.isEmpty()) {
      update ordersToUpdate;
    }
  }

  /**
   * @description Returns recent purchase orders for dashboard display.
   */
  @AuraEnabled(cacheable=true)
  public static List<Purchase_Order__c> getRecentPurchaseOrders() {
    return [
      SELECT
        Id,
        Name,
        Supplier__c,
        Supplier__r.Name,
        Order_Date__c,
        Expected_Delivery_Date__c,
        Total_Amount__c,
        Status__c
      FROM Purchase_Order__c
      ORDER BY CreatedDate DESC
      LIMIT 10
    ];
  }
}
