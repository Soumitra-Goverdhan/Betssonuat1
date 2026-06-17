@isTest
private class Batch_UpdateContactOMSCount_Test {

    

    @isTest
    static void testBatchExecution() {
        
       // List<Contact> contacts = new List<Contact>();
        Contact c1 = new Contact(LastName = 'ContactWithOMS');
        insert c1;

        // Create ConversationSession records
        List<ConversationSession__c> sessions = new List<ConversationSession__c>();

        // === Contact 1: Should have a sum of 15 ===
        // Record 1: Today, OMS, Count 10
        sessions.add(new ConversationSession__c(
            Contact__c = c1.Id,
            Channel__c = 'OMS',
            OMS_Count_In_a_Day__c = 10
        ));
        insert sessions;
        Test.startTest();
        // Execute the batch
        Database.executeBatch(new Batch_UpdateContactOMSCount());
        Test.stopTest();

    }
}