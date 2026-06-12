/**
 * @description Trigger on Stock_Transaction__c for inventory updates.
 */
trigger StockTransactionTrigger on Stock_Transaction__c(after insert) {
  if (Trigger.isAfter && Trigger.isInsert) {
    StockTransactionTriggerHandler.handleAfterInsert(Trigger.new);
  }
}
