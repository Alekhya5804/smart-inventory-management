/**
 * @description Trigger on Product__c for inventory creation and stock status sync.
 */
trigger ProductTrigger on Product__c(after insert, after update) {
  if (Trigger.isAfter) {
    if (Trigger.isInsert) {
      ProductTriggerHandler.handleAfterInsert(Trigger.new);
    }
    if (Trigger.isUpdate) {
      ProductTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }
  }
}
