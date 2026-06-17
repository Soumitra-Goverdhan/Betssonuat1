public class Batch_UpdateContactOMSCount implements Database.Batchable<sObject>, Schedulable {

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new Batch_UpdateContactOMSCount(),2000);
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {

        User apiUser = [SELECT Id FROM User WHERE Name = 'Central CRM API' LIMIT 1];
        Id apiUserOwnerId = apiUser.Id;
        
        String soql = 'SELECT Id, OMS_Count_Last_7_Days__c FROM Contact ' +
                      'WHERE OwnerId != :apiUserOwnerId ' +
                      'AND RealmContact__c = false ' +
                      'AND ZecureContact__c = false';
                      
        return Database.getQueryLocator(soql);
    }

   
    public void execute(Database.BatchableContext bc, List<Contact> scope) {
        Map<Id, Contact> contactMap = new Map<Id, Contact>(scope);
        List<Contact> contactsToUpdate = new List<Contact>();

        List<AggregateResult> aggregateResults = [
            SELECT Contact__c, SUM(OMS_Count_In_a_Day__c) totalOMS
            FROM ConversationSession__c
            WHERE Contact__c IN :contactMap.keySet()
            AND Channel__c = 'OMS'
            AND CreatedDate = LAST_N_DAYS:7
            GROUP BY Contact__c
        ];

        Map<Id, Decimal> omsSumMap = new Map<Id, Decimal>();
        for (AggregateResult ar : aggregateResults) {
            Id contactId = (Id)ar.get('Contact__c');
            
            Decimal totalOMS = (Decimal)ar.get('totalOMS');
            omsSumMap.put(contactId, (totalOMS != null ? totalOMS : 0));
        }

        for (Contact c : scope) {
            Decimal newCount = omsSumMap.get(c.Id);
            if (newCount == null) {
                newCount = 0;
            }

            if (c.OMS_Count_Last_7_Days__c != newCount) {
                c.OMS_Count_Last_7_Days__c = newCount;
                contactsToUpdate.add(c);
            }
        }

        if (!contactsToUpdate.isEmpty()) {
            try {
                update contactsToUpdate;
            } catch (Exception e) {
                System.debug('Error updating contacts in batch: ' + e.getMessage());
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
     
    }
}