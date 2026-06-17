/* 
About
------
Description: test class that covers the scenarios in Betsson_Contact_Assignment_BATCH
Created Date: Jun 2023

History
-------
Created : Jun 2023 Jyothirmai M

*/
@isTest
public with sharing class Betsson_Non_VIP_Assignment_BATCH_TEST {
    static testmethod void test_HiddenContactsAssignments() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        System.runAs(u1){ 
            List<Contact> cons=new List<Contact>(); 
            DateTIme graceperiod=System.now().addMonths(-4);
            cons.add(new Contact(FirstName='Test', LastName='Contact1',Value_Segment__c='NOValue',customerGuid__c='NOValue_Contact1',KAM_Removal_TimeStamp__c=graceperiod));
            cons.add(new Contact(FirstName='Test', LastName='Contact2',Value_Segment__c='NOValue',customerGuid__c='NOValue_Contact2',KAM_Removal_TimeStamp__c=graceperiod));
            insert cons;
            Betsson_Non_VIP_Assignment_BATCH non_VIP_Batch=new Betsson_Non_VIP_Assignment_BATCH();
            Database.executeBatch(non_VIP_Batch,5);
        }
    }
    static testmethod void test_OffBoardingContactsTasks() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        System.runAs(u1){ 
            List<Contact> cons=new List<Contact>(); 
            DateTIme graceperiod=System.now().addDays(-1);
            cons.add(new Contact(FirstName='Test', LastName='Contact1',Value_Segment__c='NOValue',customerGuid__c='NOValue_Contact1',KAM_Removal_TimeStamp__c=graceperiod));
            cons.add(new Contact(FirstName='Test', LastName='Contact2',Value_Segment__c='NOValue',customerGuid__c='NOValue_Contact2',KAM_Removal_TimeStamp__c=graceperiod));
            insert cons;
            Betsson_Non_VIP_Assignment_BATCH non_VIP_Batch=new Betsson_Non_VIP_Assignment_BATCH('CUSTOMER_OFF_BOARDING_TASK',5);
            Database.executeBatch(non_VIP_Batch,5);
        }
    }
}