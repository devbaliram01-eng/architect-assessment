public class AccountTriggerHandler {
    public static void CreateAccounts(List<Account> accountList) {
        for (Account acc : accountList) {
            acc.ShippingState = acc.BillingState;
        }
    }
    
    public static void updateAccount(List<Account> accountList, Map<Id, Account> oldMap) {
        System.debug('Call');
        Set<Id> accountIds = new Set<Id>();
        Map<Id, Account> chainMap = new Map<Id, Account>();
        List<Account> childAccounts = new List<Account>();
        List<Account> accountsToUpdate = new List<Account>();
        
        for (Account acc : accountList) {
            if(acc.Account_Type__c == 'Chain' && acc.Sales_Status__c != oldMap.get(acc.Id).Sales_Status__c){
                accountIds.add(acc.Id);
                chainMap.put(acc.Id, acc); //Map for parent lookup
            }
        }
        if(accountIds.isEmpty()) {
            return;
        }
        
        //Get all child Facility accounts of changed Chains
        
        childAccounts = [Select Id, Sales_Status__c, Chain_Name__c, Account_Type__c from Account Where Account_Type__c = 'Facility'  AND Chain_Name__c IN :accountIds];
        
        for(Account child : childAccounts){
            if(chainMap.containsKey(child.Chain_Name__c)){
                child.Sales_Status__c = chainMap.get(child.Chain_Name__c).Sales_Status__c;                
                accountsToUpdate.add(child);
            }
        }
        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }
        
    }
}