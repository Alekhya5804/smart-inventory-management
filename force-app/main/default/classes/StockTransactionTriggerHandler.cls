/**
 * @description Handler for Stock_Transaction__c trigger events.
 */
public with sharing class StockTransactionTriggerHandler {
  private static Boolean isExecuting = false;

  public static void handleAfterInsert(List<Stock_Transaction__c> newTransactions) {
    if (isExecuting || newTransactions.isEmpty()) {
      return;
    }

    isExecuting = true;
    try {
      StockManagementService.processStockTransactions(newTransactions);
    } catch (StockManagementService.StockManagementException ex) {
      for (Stock_Transaction__c txn : newTransactions) {
        txn.addError(ex.getMessage());
      }
    } finally {
      isExecuting = false;
    }
  }
}
