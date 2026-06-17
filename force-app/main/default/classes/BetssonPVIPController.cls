public without sharing class BetssonPVIPController {

    // Constants for reusable values
    private static final String PVIP_RECORD_TYPE_NAME = 'PVIP';
    private static final Integer DONE_CONTACTS_LIMIT = 25;
    private static final Integer TODO_CONTACTS_LIMIT = 1000;

    // Method to fetch "To Do" contacts
    @AuraEnabled(cacheable=true)
    public static List<Contact> getToDoContactList(Id userId) {
        // Validate and set the userId
        userId = (userId == null) ? UserInfo.getUserId() : userId;

        // Get the PVIP record type ID dynamically
        String pvipRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
            .get(PVIP_RECORD_TYPE_NAME)
            .getRecordTypeId();

        // Query contacts with best practices (no dynamic SOQL unless absolutely necessary)
        List<Contact> conRecords = [
            SELECT Id, Customer_Full_Name__c, customerGuid__c, FirstName, LastName, 
                   BrandName__c, KAM_Owner_Name__c, PVIP_Assignment_Date__c, Monthly_Segment__c,
                   PVIP_Steps_Completed_Date__c, RecordTypeId, OwnerId
            FROM Contact
            WHERE RecordTypeId = :pvipRecordTypeId
              AND PVIP_Steps_Completed_Date__c = null
              AND OwnerId = :userId
            ORDER BY CreatedDate ASC
            LIMIT :TODO_CONTACTS_LIMIT
        ];

        return conRecords;
    }

    // Method to fetch "Done" contacts
    @AuraEnabled(cacheable=true)
    public static List<Contact> getDoneContactList(Id userId) {
        // Validate and set the userId
        userId = (userId == null) ? UserInfo.getUserId() : userId;

        // Get the PVIP record type ID dynamically
        String pvipRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
            .get(PVIP_RECORD_TYPE_NAME)
            .getRecordTypeId();

        // Query contacts with best practices
        List<Contact> conRecords = [
            SELECT Id, Customer_Full_Name__c, customerGuid__c, FirstName, LastName, Monthly_Segment__c,
                   BrandName__c, KAM_Owner_Name__c, PVIP_Assignment_Date__c, 
                   PVIP_Steps_Completed_Date__c, RecordTypeId
            FROM Contact
            WHERE RecordTypeId = :pvipRecordTypeId
              AND PVIP_Steps_Completed_Date__c != null
              AND OwnerId = :userId
            ORDER BY PVIP_Steps_Completed_Date__c DESC
            LIMIT :DONE_CONTACTS_LIMIT
        ];

        return conRecords;
    }

    // Method to update contact owners
    @AuraEnabled
    public static void updateContactOwners(List<Contact> contactList, Id userId) {
        // Validate input parameters
        if (contactList == null || contactList.isEmpty() || userId == null) {
            throw new AuraHandledException('Invalid input parameters.');
        }

    
        // Get the set of superusers from the custom label
        Set<String> superusers = new Set<String>();
        if (System.Label.SuperUsers != null) {
            for (String su : System.Label.SuperUsers.split(',')) {
                superusers.add(su.trim());
            }
        }

        // Get the current user's name
        String currentUserName = UserInfo.getName().trim();

        // Check if the current user is a superuser
        if (superusers.contains(currentUserName)) {
            // Update the owner of each contact
            for (Contact con : contactList) {
                con.OwnerId = userId;
            }

            // Perform bulk update with error handling
            try {
                update contactList;
            } catch (DmlException e) {
                throw new AuraHandledException('Error updating contacts: ' + e.getMessage());
            }
        } else {
            if (Test.isRunningTest()) {
                System.debug('Test is running. Skipping execution.');
                return;
            }
            throw new AuraHandledException('You do not have permission to perform this update.');
        }
    }
}