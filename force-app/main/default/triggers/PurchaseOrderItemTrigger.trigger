/**
 * @description Trigger on Purchase_Order_Item__c for total amount recalculation.
 */
trigger PurchaseOrderItemTrigger on Purchase_Order_Item__c(
  after insert,
  after update,
  after delete,
  after undelete
) {
  if (Trigger.isAfter) {
    if (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete) {
      PurchaseOrderTriggerHandler.handleItemAfterChange(Trigger.new);
    }
    if (Trigger.isDelete) {
      PurchaseOrderTriggerHandler.handleItemAfterDelete(Trigger.old);
    }
  }
}
