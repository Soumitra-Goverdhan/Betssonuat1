global class Betsson_HiddenContacts_Batch implements Database.Batchable<SObject>, Database.Stateful {
    public String userAccount_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    public String pvip_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_pvipOnContact();
    public String centralCRMApiUserId = '00524000007TcfYAAS';
    public String extraSystemUserId = '005W6000003IwAIIA0';
    
    Set<String> system_OwnerIds = new Set<String>{
        UTIL_OrgSettings.ccrm_settings.UserID__c,
            UTIL_OrgSettings.zecure_settings.UserID__c,
            centralCRMApiUserId,
            extraSystemUserId
            };
                
                global Database.QueryLocator start(Database.BatchableContext bc) {
                    return Database.getQueryLocator([
                        SELECT Id, RecordTypeId,customerGuid__c,Hidden_Contact__c
                        FROM Contact
                        WHERE (RecordTypeId = :pvip_RecordTypeId OR RecordTypeId = :userAccount_RecordTypeId)
                        AND OwnerId  NOT IN :system_OwnerIds AND Hidden_Contact__c = true
                        AND customerGuid__c != null
                    ]);
                }
    
    global void execute(Database.BatchableContext bc, List<Contact> scope) {
        List<Contact> contactsToUpdate = new List<Contact>();
        for (Contact con : scope) {
            con.Hidden_Contact__c=false;
            contactsToUpdate.add(con);
        }
        if (!contactsToUpdate.isEmpty()) Database.update(contactsToUpdate, false);
    }
    
    global void finish(Database.BatchableContext bc) { }
    
}