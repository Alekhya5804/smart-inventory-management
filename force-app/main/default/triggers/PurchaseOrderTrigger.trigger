/**
 * @description Trigger on Purchase_Order__c for approval validation.
 */
trigger PurchaseOrderTrigger on Purchase_Order__c(before update) {
  if (Trigger.isBefore && Trigger.isUpdate) {
    PurchaseOrderTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
  }
}
