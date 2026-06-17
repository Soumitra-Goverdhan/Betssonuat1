@isTest
public with sharing class ProcessContacts_Batch_TEST {
  @isTest
    public static void test_VIP_ContactBatchAssignment(){        
        Test.startTest();
        ProcessContacts_Batch.oneTimeJob();
        Test.stopTest();
    }
}