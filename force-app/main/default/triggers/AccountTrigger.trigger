trigger AccountTrigger on Account (before insert, after update) {
    if (Trigger.isBefore && Trigger.isInsert) {
        AccountTriggerHandler.CreateAccounts(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        System.debug('Trigger fired');
        AccountTriggerHandler.updateAccount(Trigger.new, Trigger.oldMap);
    }
}