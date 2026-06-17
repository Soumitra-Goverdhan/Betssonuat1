//To be deleted.
global class RealmContactAssignmentBatch implements Database.Batchable<SObject>,Schedulable {
    
    private static final Central_CRM__c ccrm_settings = Central_CRM__c.getOrgDefaults();
    private static final Zecure_CRM__c zecure_settings = Zecure_CRM__c.getOrgDefaults();
    private static final BatchJob__c batch_settings = BatchJob__c.getOrgDefaults();
    private Integer batchSize = 25;
    private String operation = '';
    private String soqlQuery = '';
    
    // Constructor to determine which batch to run
    public RealmContactAssignmentBatch() {
        this('REALM_NEWASSIGNMENT', 25);
    }
    
    public void execute(SchedulableContext sc) {
        RealmContactAssignmentBatch batch = new RealmContactAssignmentBatch();
        Database.executeBatch(batch,25);
    }
    
    public RealmContactAssignmentBatch(String operation, Integer batchSize) {
        this.batchSize = batchSize;
        this.operation = operation;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        Set<String> VIP_SEGMENTS = new Set<String>{
            System.Label.SEGMENT_VIP_KEYACCOUNT, 
            System.Label.SEGMENT_VIP_DIAMOND
        };
        
        String userAccount_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        
        soqlQuery = 'SELECT Id, RecordTypeId,Preferred_KAM__c, CreatedDate, RealmContact__c, First_Deposit_Date__c,Previous_KAM__c, ' +
            'Execute_Batch_Assignment__c, Product_Segment__c, OwnerId, KAM_Profile__c,KAM_Removal_TimeStamp__c, ' +
            'customerGuid__c, Country__c, Brand_Name__c, Status_Update_Date__c, Monthly_Segment__c ' +
            'FROM Contact ' +
            'WHERE RecordTypeId = :userAccount_RecordTypeId ' +
            'AND Monthly_Segment__c IN :VIP_SEGMENTS ' +
            'AND RealmContact__c = true ';
        
        if (operation == 'REALM_NEWASSIGNMENT') {
            soqlQuery += 'AND KAM_Profile__c = null ' +
                         'AND CreatedDate = LAST_N_DAYS:31 ';
        } else if (operation == 'REALM_REASSIGNMENT') {
            soqlQuery += 'AND Execute_Batch_Assignment__c = true ';
        }
        
        soqlQuery += 'AND customerGuid__c != null';
        
        System.debug('soqlQuery: ' + soqlQuery);
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> contacts) {
        if (operation == 'REALM_NEWASSIGNMENT') {
            List<Contact> tobeAssigned = new List<Contact>();
            for (Contact objCon : contacts) {
                if ((objCon.First_Deposit_Date__c != null && 
                     (objCon.First_Deposit_Date__c.date().daysBetween(Date.today()) >= 30)) || 
                    (objCon.CreatedDate.date().daysBetween(Date.today()) >= 30)) {
                    if (objCon.Execute_Batch_Assignment__c == true) {
                        objCon.Execute_Batch_Assignment__c = false;
                    }
                    tobeAssigned.add(objCon);
                }
            }
            
            if (!tobeAssigned.isEmpty()) {
                Betsson_Contact_Assignment_SVC.executeContactAssignmentRulesPreferences(tobeAssigned);
            }      
        } else if (operation == 'REALM_REASSIGNMENT') {
            List<Contact> contactsToUpdate = new List<Contact>();
            
            if (!contacts.isEmpty()) Betsson_Contact_Assignment_SVC.executeContactAssignmentRulesPreferences(contacts);
            
            
            for (Contact objCon : contacts) {
                System.debug('objCon: ' + objCon);
                if (objCon.Execute_Batch_Assignment__c) {
                    objCon.Execute_Batch_Assignment__c = false;
                    contactsToUpdate.add(objCon);
                }
            }   
            
            if (!contactsToUpdate.isEmpty()) Database.update(contactsToUpdate, false); 
            
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        if (operation == 'REALM_NEWASSIGNMENT') {
            Database.executeBatch(new RealmContactAssignmentBatch('REALM_REASSIGNMENT', this.batchSize), this.batchSize);
        }
    }
}